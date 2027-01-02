#!/usr/bin/env python3
"""Fills gaps in the knowledge base from ForeverDB. Never replaces a fact that is already there.

Usage:
  fill-gaps.py             Shows what would be added, and compares ForeverDB with what we have
  fill-gaps.py --record    Adds it to data/: sources of recipes that have none, missing details of
                           sources (price, place), dungeon entrances, the places of trainers and
                           which recipes and ranks they teach, and which recipes need a specialization

Records that come from the user are never changed. Where ForeverDB says otherwise, a line that
starts with "ask" shows both, for the user to decide.

Everything added says "ForeverDB" in its origin, and that nobody has checked it in game.
The user approved this on 2026-12-31. Run generate-lua.sh and write-professions.py afterwards.
"""
import argparse
import collections
import csv
import datetime
import importlib.util
import os
import re
import sys
from pathlib import Path

TOOLS = Path(__file__).resolve().parent
spec = importlib.util.spec_from_file_location("import_sources", TOOLS / "import-sources.py")
sources_tool = importlib.util.module_from_spec(spec)
spec.loader.exec_module(sources_tool)
ROOT, CACHE, read_tsv, stop = sources_tool.ROOT, sources_tool.CACHE, sources_tool.read_tsv, sources_tool.stop

COMMIT = sources_tool.CHECK_COMMIT
ORIGIN = f"ForeverDB, commit {COMMIT[:7]}, {sources_tool.IN_BULK}"
ASSUMED = sources_tool.ASSUMED
UNDERGROUND = {0: ("1455", "1458")}  # by continent: Ironforge, Undercity
# Dungeons that our other sources name differently, by instance map ID
RENAMED = {34: "Stormwind Stockades", 36: "Deadmines", 109: "Sunken Temple", 3065: "Hall of Thanes"}
MANY = 5  # with more creatures than this, a drop is recorded as "widespread"
LEVEL_FIELDS = ["profession", "recipe_id", "min_level", "max_level", "origin", "build", "date"]
BEST = 1000  # per 10000: creatures of a widespread drop with at least this rate are named
BEST_DROPS = 2  # if the item was recorded from them at least this often: 1 of 2 is luck, not 50%
IN_ONE_ZONE = 0.9  # or as a zone drop, if at least this share of them is in one zone
# Who is only there during an event, by title in ForeverDB. The events are named as in the game's HolidayNames table
EVENT_TITLES = {"Smokywood Pastures": "Feast of Winter Veil", "Coin of Ancestry Collector": "Lunar Festival",
                "Darkmoon Faire Ticket Redemption": "Darkmoon Faire"}
EVENT_QUESTS = {"8769": "Feast of Winter Veil"}  # A Ticking Present: no giver is known, but it is at the stand in Ironforge
TABLES = {"npc", "obj", "item", "quest", "qg", "qflag", "qgone", "vend", "vp", "drop", "seen", "odrop", "rew", "iprice",
          "nfac", "spm", "spw", "zbord", "umaa", "inst", "recipe", "trainer",
          "prank", "ptrn", "tspell"}
SOURCE_FIELDS = ["recipe_id", "type", "name", "id", "zone", "x", "y", "faction", "price_copper", "requires",
                 "origin", "build", "date"]
TRAINER_FIELDS = ["profession", "id", "name", "zone", "x", "y", "faction", "origin", "build", "date"]
REPUTATION_FIELDS = ["profession", "recipe_id", "vendor_id", "vendor", "reputation", "origin", "build", "date"]
LESSON_FIELDS = ["profession", "recipe_id", "trainer_ids", "origin", "build", "date"]
PROFESSIONS = [row["skill_line"] for row in read_tsv(ROOT / "data/professions.tsv")]
RANK_FIELDS = ["profession", "max_skill", "spell_id", "type", "name", "id", "zone", "x", "y", "faction",
               "price_copper", "skill", "level", "item_id", "origin", "build", "date"]
SPECIALIZATION_FIELDS = ["profession", "recipe_id", "spell_id", "origin", "build", "date"]
# Ranks that no trainer teaches, by skill line and step: the spell, and the book or the quests
BOOKS = {129: (19903, 16084), 185: (19886, 16072), 356: (19889, 16083)}  # Expert
QUESTS = {129: (10847, (6622, 6624)), 185: (18261, (6610,)), 356: (18249, (6607,))}  # Artisan
QUEST_ORIGIN = f"Confirmed by the user (this quest teaches Artisan); place from ForeverDB, commit {COMMIT[:7]}, not checked"
TOKEN = re.compile(r'\s*(?:"((?:[^"\\]|\\.)*)"|(-?\d+(?:\.\d+)?(?:e-?\d+)?)|(\w+)|(.))')


def parse(text):
    """Reads one Lua value, made of tables, texts, numbers, booleans and nil. Runs nothing."""
    tokens = [match.groups() for match in TOKEN.finditer(text)]
    at = 0

    def value():
        nonlocal at
        string, number, word, sign = tokens[at]
        at += 1
        if string is not None:
            return re.sub(r"\\(.)", r"\1", string)
        if number is not None:
            return float(number) if "." in number or "e" in number else int(number)
        if word is not None:
            return {"true": True, "false": False}.get(word)
        if sign != "{":
            raise ValueError(f"unexpected {sign!r} in {text[:80]!r}")
        table, position = {}, 0
        while tokens[at][3] != "}":
            if tokens[at][3] == "[":
                at += 1
                key = value()
                at += 2  # ] and =
            elif tokens[at][2] and tokens[at + 1][3] == "=":
                key = tokens[at][2]
                at += 2
            else:
                position += 1
                key = position
            table[key] = value()
            if tokens[at][3] == ",":
                at += 1
        at += 1
        return table

    return value()


def values(table):
    """The list part of a table"""
    return [table[i] for i in range(1, len(table) + 1) if i in table] if isinstance(table, dict) else []


class ForeverDB:
    def __init__(self):
        self.raw, self.parsed = {name: {} for name in TABLES}, {}
        self.rates = None  # worked out when first needed
        table = None
        for name in sources_tool.CHECK_FILES:
            path = sources_tool.download(sources_tool.CHECK_URL.format(COMMIT, name), CACHE / COMMIT / name)
            with open(path, encoding="utf-8") as file:
                for line in file:
                    start = re.search(r"\bD\.(\w+)\b", line[:80])
                    if start:
                        table = start[1]
                    if table in self.raw:
                        entry = re.match(r't\["?(\w+)"?\]=(.*)', line)
                        if entry:
                            self.raw[table][entry[1]] = entry[2]
        self.zones = {row["map_id"]: row["zone"] for row in read_tsv(ROOT / "data/maps.tsv")}
        # Zones by their real borders: the maps overlap, so a rectangle is not enough
        self.borders = collections.defaultdict(list)
        for key in self.raw["zbord"]:
            border = self.get("zbord", key)
            if str(border.get("ui")) in self.zones:
                self.borders[border["c"]].append((str(border["ui"]), border))
        # Placement of each zone's map in the world: left, right, top, bottom
        self.regions = {}
        for key in self.raw["umaa"]:
            row = self.get("umaa", key)
            self.regions[str(row[1])] = row[12], row[9], row[11], row[8]
        self.instances = {int(key): self.get("inst", key) for key in self.raw["inst"]}
        for key, name in RENAMED.items():
            if key in self.instances:
                self.instances[key]["n"] = name
        self.bosses = {npc: instance["n"] for instance in self.instances.values()
                       for boss in values(instance.get("b")) for npc in values(boss.get("n"))}
        self.raids = {instance["n"] for instance in self.instances.values() if instance.get("raid")}

    def get(self, table, key):
        key = str(key)
        if (table, key) not in self.parsed:
            text = self.raw[table].get(key)
            self.parsed[table, key] = parse(text) if text else None
        return self.parsed[table, key]

    def is_raid_boss(self, npc):
        """A boss in a raid, or a world boss (rank 3, and not in a dungeon)"""
        if npc in self.bosses:
            return self.bosses[npc] in self.raids
        return (self.get("npc", npc) or {}).get(5) == 3

    def same_rate(self, npc, rate):
        """How many items have exactly this drop rate from the creature, without a sample"""
        if self.rates is None:
            self.rates = collections.Counter()
            for item, text in self.raw["drop"].items():
                flat = [int(number) for number in re.findall(r"\d+", text)]
                for creature, chance in zip(flat[::2], flat[1::2]):
                    if chance >= BEST and int(item) not in (self.get("seen", f"c{creature}") or {}):
                        self.rates[creature, chance] += 1
        return self.rates[npc, rate]

    def name(self, table, key):
        return (self.get(table, key) or {}).get(1) or ""

    def place(self, key):
        """Dungeon, or zone and coordinates, of "c<creature>" or "o<object>"."""
        spots = self.get("spm", key) or {}
        points = {str(zone): list(zip(values(flat)[::2], values(flat)[1::2])) for zone, flat in spots.items()
                  if str(zone) in self.zones}
        spawns = values(self.get("spw", key))
        for spawn in spawns:
            if spawn[1] in self.instances:
                return {"zone": self.instances[spawn[1]]["n"]}
        if key[0] == "c" and int(key[1:]) in self.bosses:
            return {"zone": self.bosses[int(key[1:])]}
        for spawn in spawns:
            flat = values(spawn)
            for x, y in zip(flat[1::2], flat[2::2]):
                found = self.locate(flat[0], x, y)
                if found:
                    points.setdefault(found[0], []).append(found[1:])
        if not points:
            return {}
        zone = max(points, key=lambda z: (len(points[z]), z))
        # The recorded spot that is closest to all the others
        x, y = min(points[zone], key=lambda p: sum(abs(p[0] - q[0]) + abs(p[1] - q[1]) for q in points[zone]))
        return {"zone": self.zones[zone], "x": f"{x / 10:.1f}", "y": f"{y / 10:.1f}"}

    def locate(self, continent, x, y):
        # These cities lie under another zone, and have no borders of their own
        for zone in UNDERGROUND.get(continent, ()):
            if zone in self.regions:
                spot = self.to_map(zone, x, y)
                if 0 <= min(spot) and max(spot) <= 1000:
                    return (zone, *spot)
        for zone, border in self.borders[continent]:
            inside = False
            for polygon in values(border.get("w")):
                flat = values(polygon)
                corners = list(zip(flat[::2], flat[1::2]))
                for (ax, ay), (bx, by) in zip(corners, corners[1:] + corners[:1]):
                    if (ay > y) != (by > y) and x < (bx - ax) * (y - ay) / (by - ay) + ax:
                        inside = not inside
            if inside:
                return (zone, *self.to_map(zone, x, y))
        return None

    def to_map(self, zone, x, y):
        left, right, top, bottom = self.regions[zone]
        return (left - y) / (left - right) * 1000, (top - x) / (top - bottom) * 1000

    def side(self, npc):
        return {"A": "Alliance", "H": "Horde", "AH": "Both"}.get(self.get("nfac", npc), "")

    def price(self, item, npc):
        """The normal price. Prices seen by players can hold a discount for reputation, and 0 means
        that the vendor wants something else than money."""
        seen = (self.get("vp", npc) or {}).get(item)
        listed = self.get("iprice", item) or {}
        return str(listed[1]) if listed.get(1) and not (seen and seen[1] == 0) else ""


def droppers(db, recipe):
    """The creatures that drop the items which teach the recipe, by ID"""
    found = {}
    for item in [int(part.split(":")[0]) for part in recipe["teach_items"].split(",") if part]:
        vendors = values(db.get("vend", item))
        found.update((npc, None) for npc in values(db.get("drop", item))[::2]
                     if npc not in vendors and db.name("npc", npc))
    return list(found)


def drop_levels(db, recipe):
    """The middle half of the levels of those creatures (from the 25th to the 75th percentile), and how
    many levels are known. None if that is less than half of them: the range would say too little."""
    creatures = droppers(db, recipe)
    levels = []
    for npc in creatures:
        entry = db.get("npc", npc)
        low, high, rank = entry.get(3), entry.get(4), entry.get(5)
        # An elite of level 1 is a placeholder in the data
        if low and high and not (high == 1 and rank):
            levels.append((low, high))
    if not levels or 2 * len(levels) < len(creatures):
        return None
    cut = (len(levels) - 1) // 4  # as many are left out at both ends
    return sorted(low for low, _ in levels)[cut], sorted(high for _, high in levels)[-1 - cut], len(levels), len(creatures)


def best_droppers(db, recipe):
    """The creatures worth naming next to a widespread drop, best first: ID and why.
    Never a raid boss: other creatures are easier to reach."""
    found = {}
    for item in [int(part.split(":")[0]) for part in recipe["teach_items"].split(",") if part]:
        flat = values(db.get("drop", item))
        vendors = values(db.get("vend", item))
        for npc, rate in zip(flat[::2], flat[1::2]):
            if rate < BEST or npc in vendors or not db.name("npc", npc) or db.is_raid_boss(npc):
                continue
            sample = (db.get("seen", f"c{npc}") or {}).get(item)
            if sample:
                if sample[1] < BEST_DROPS:
                    continue
                why = f"{sample[1]} drops from {sample[2]} corpses"
            elif db.same_rate(npc, rate) > 1:
                continue  # the rate of a whole group of items, not of this one
            else:
                why = f"rate {rate / 100:g}%, sample unknown"
            if rate > found.get(npc, (0,))[0]:
                found[npc] = rate, why
    return [(npc, why) for npc, (_, why) in sorted(found.items(), key=lambda entry: (-entry[1][0], entry[0]))]


def assume(faction, origin=ORIGIN):
    return (faction, origin) if faction else ("Both", f"{origin}, {ASSUMED}")


def find_sources(db, recipe):
    """Every source ForeverDB has for a recipe, as rows without date"""
    key, found = recipe["recipe_id"], []

    def add(kind, faction, **facts):
        faction, origin = assume(faction)
        found.append({"recipe_id": key, "type": kind, "faction": faction, "origin": origin, **facts})

    def add_drops(kind, prefix, table, keys):
        named = [(k, db.name(table, k)) for k in keys]
        named = [(k, name) for k, name in named if name]
        if len(named) <= MANY:
            for k, name in named:
                add(kind, "", id=str(k), name=name, **db.place(f"{prefix}{k}"))
            return
        zones = collections.Counter(db.place(f"{prefix}{k}").get("zone", "") for k, _ in named)
        zone, number = zones.most_common(1)[0]
        dungeons = {instance["n"] for instance in db.instances.values()}
        if len(zones) == 1 and zone in dungeons:
            add("drop", "", zone=zone)
        elif kind == "drop" and zone in db.zones.values() and number >= IN_ONE_ZONE * len(named):
            add("zone", "Both", zone=zone)
        else:
            add("world", "Both")

    for item in [int(part.split(":")[0]) for part in recipe["teach_items"].split(",") if part]:
        vendors = values(db.get("vend", item))
        for npc in vendors:
            if db.name("npc", npc):
                place = db.place(f"c{npc}")
                side = db.side(npc)
                if side in ("", "Both"):
                    side = sources_tool.CAPITALS.get(place.get("zone"), side)
                add("vendor", side, id=str(npc), name=db.name("npc", npc), price=db.price(item, npc), **place)
        for quest in values(db.get("rew", item)):
            title = db.name("quest", quest)
            if not title or db.get("qgone", quest):
                continue
            flags = db.get("qflag", quest) or ""
            givers = [giver for giver in values(db.get("qg", quest))]
            side = "Alliance" if "A" in flags else "Horde" if "H" in flags else ""
            sides = {db.side(giver[1:]) for giver in givers if giver[0] == "c"}
            side = side or (sides.pop() if len(sides) == 1 else "")
            add("quest", side, id=str(quest), name=title, **(db.place(givers[0]) if givers else {}))
        add_drops("drop", "c", "npc", [n for n in values(db.get("drop", item))[::2] if n not in vendors])
        add_drops("object", "o", "obj", values(db.get("odrop", item))[::2])

    trainers = values((db.get("recipe", key) or {}).get("t"))
    trainers = [npc for npc in trainers if db.name("npc", npc)]
    lessons = [(npc, (db.get("trainer", npc) or {}).get("s", {}).get(int(key))) for npc in trainers]
    if trainers:
        lesson = next((entry for _, entry in lessons if entry), {})
        facts = {"price": str(lesson.get(1) or ""),
                 "requires": f"{recipe['profession_name']} {lesson[3]}" if lesson.get(3) else ""}
        if len(trainers) <= 2:
            for npc in trainers:
                add("trainer", db.side(npc), id=str(npc), name=db.name("npc", npc), **facts, **db.place(f"c{npc}"))
        else:
            add("trainer", "Both", **facts)
    # The same creature or quest can be listed under two teaching items
    unique = {}
    for row in found:
        unique.setdefault((row["type"], row.get("id", ""), row.get("zone", "")), row)
    return list(unique.values())


def required_reputation(db, row, items):
    """What the game files ask of who uses the item that this source gives. Nothing if that is not clear:
    a recipe can be taught by several items."""
    if row["type"] == "vendor" and row["id"]:
        items = [item for item in items if int(row["id"]) in values(db.get("vend", item))]
    elif row["type"] == "drop" and row["id"]:
        items = [item for item in items if int(row["id"]) in values(db.get("drop", item))[::2]]
    elif row["type"] in ("world", "zone"):
        items = [item for item in items if db.get("drop", item)]
    else:
        return ""
    needs = {db.reputations.get(str(item), "") for item in items}
    return needs.pop() if len(needs) == 1 else ""


def missing_reputations(db, rows, items):
    """The reputation for all sources of a recipe, or else by vendor: a list of vendor ID, vendor, reputation"""
    needs = [(row, required_reputation(db, {"id": "", **row}, items)) for row in rows]
    found = {need for _, need in needs if need}
    if len(found) == 1 and all(need for _, need in needs):
        return [("", "", found.pop())]
    return [(row["id"], row["name"], need) for row, need in needs if need and row["type"] == "vendor" and row["id"]]


def required_event(db, row):
    """The event during which a vendor or quest is there, by the title of the vendor or quest giver"""
    if row["type"] == "quest":
        if row["id"] in EVENT_QUESTS:
            return EVENT_QUESTS[row["id"]]
        people = [str(key)[1:] for key in values(db.get("qg", row["id"])) if str(key).startswith("c")]
    else:
        people = [row["id"]] if row["type"] == "vendor" and row["id"] else []
    events = {EVENT_TITLES.get((db.get("npc", person) or {}).get(2), "") for person in people}
    return events.pop() if len(events) == 1 else ""


def complete(db, row, items, build, other_price=False):
    """Adds the price, place and event that a recorded source lacks. Returns what was added.
    With other_price, the vendor is known to take a currency or items, so no price in money is added."""
    added = []
    if row["type"] == "vendor" and row["id"] and not row["price_copper"] and not other_price:
        selling = [item for item in items if int(row["id"]) in values(db.get("vend", item))] or items[:1]
        price = db.price(selling[0], row["id"]) if selling else ""
        if price:
            row["price_copper"] = price
            added.append("price")
    if row["id"] and not row["zone"] and row["type"] in ("vendor", "drop", "object", "quest"):
        givers = values(db.get("qg", row["id"])) if row["type"] == "quest" else []
        key = (givers[0] if givers else "") if row["type"] == "quest" else ("o" if row["type"] == "object" else "c") + row["id"]
        place = db.place(key) if key else {}
        if place:
            row.update(place)
            added.append("place")
    if row["id"] and not row["name"] and row["type"] == "vendor" and db.name("npc", row["id"]):
        row["name"] = db.name("npc", row["id"])
        added.append("name")
    if added:
        row["origin"] += f"; {' and '.join(added)} from ForeverDB, commit {COMMIT[:7]}"
    event = required_event(db, row)
    if event and event not in row["requires"]:
        row["requires"] = ", ".join(filter(None, [event, row["requires"]]))
        row["origin"] += "; event worked out from who offers it, named as in the game files"
        added.append("event")
    return added


def ask(label, conflict):
    if conflict:
        print(f"ask      {label}, the user's record / ForeverDB:", "; ".join(conflict))


def check_user_source(db, row, items, name):
    """Shows where ForeverDB disagrees with a source that comes from the user"""
    if row["type"] not in ("vendor", "trainer", "drop", "object"):
        return
    if not row["id"] and row["name"]:
        # Without an ID, look for the name among all creatures or objects
        table = "obj" if row["type"] == "object" else "npc"
        start = '{"' + row["name"].replace('"', '\\"') + '"'
        same = [key for key, text in db.raw[table].items() if text.startswith(start)]
        row = {**row, "id": same[0] if len(same) == 1 else ""}
    if not row["id"]:
        return
    kind = "o" if row["type"] == "object" else "c"
    theirs = db.place(kind + row["id"])
    if kind == "c" and row["type"] != "drop":
        theirs["faction"] = db.side(row["id"])
    if row["type"] == "vendor":
        prices = [db.price(item, row["id"]) for item in items if int(row["id"]) in values(db.get("vend", item))]
        theirs["price_copper"] = prices[0] if prices else ""
    ask(f"{row['recipe_id']} {name}: {row['type']} {row['name']}", sources_tool.differences(row, theirs))


def compare(db, rows):
    """How often ForeverDB agrees with the facts that we have from elsewhere"""
    result = collections.Counter()
    for row in rows:
        if "ForeverDB" in row["origin"] or not row["id"] or row["type"] not in ("vendor", "drop"):
            continue
        theirs = db.place(f"c{row['id']}")
        if row["x"] and theirs.get("x"):
            near = abs(float(row["x"]) - float(theirs["x"])) + abs(float(row["y"]) - float(theirs["y"])) < 6
            same = row["zone"] == theirs["zone"]
            result["same place" if same and near else "same zone, elsewhere" if same else "other zone"] += 1
            if not same:
                print(f"differs  {row['type']} {row['name']}: {row['zone']} / {theirs['zone']}")
        if row["zone"] and theirs and not row["x"]:
            result["dungeon: " + ("same" if theirs["zone"].split(" (")[0] in row["zone"] or row["zone"] in theirs["zone"] else "other name")] += 1
    return result


def entrances(db, build, today):
    """Entrances of all dungeons. The places where one walks in replace the game's own points, which
    are the portals inside a mountain or city."""
    path = ROOT / "data/entrances.tsv"
    rows = {row["dungeon"]: row for row in read_tsv(path)}
    zone_ids = {row["map_id"]: row["zone"] for row in read_tsv(ROOT / "data/maps.tsv")}
    count = 0
    for key, instance in sorted(db.instances.items()):
        spot = values(instance.get("x"))
        spot = spot[3:] if key in SECOND else spot
        if not spot:
            continue
        # With several, one of them. Our names can have a wing: "Scarlet Monastery - Library"
        zone, x, y = zone_ids.get(str(spot[0])), spot[1] / 10, spot[2] / 10
        if not zone:
            continue
        names = {instance["n"]} | OUR_NAMES.get(key, set())
        for name in names:
            if name in rows and sources_tool.from_user(rows[name]["origin"]):
                ask(f"entrance of {name}", sources_tool.differences(
                    rows[name], {"zone": zone, "x": f"{x:.1f}", "y": f"{y:.1f}"}))
                continue
            if name in rows and (key not in WALK_IN or "ForeverDB" in rows[name]["origin"]):
                continue
            rows[name] = {"dungeon": name, "zone": zone, "x": f"{x:.1f}", "y": f"{y:.1f}", "origin": ORIGIN,
                          "build": build, "date": today}
            print(f"entrance {name}: {zone} {x:.1f}, {y:.1f}")
            count += 1
    return path, [rows[name] for name in sorted(rows)], count


# Parts of a dungeon that our other sources name on their own, by instance map ID
OUR_NAMES = {229: {"Lower Blackrock Spire", "Upper Blackrock Spire"},
             429: {"Dire Maul (East)", "Dire Maul (North)", "Dire Maul (West)"}}
# Take the second entrance: Burning Steppes, not Searing Gorge; Winterspring, not Mount Hyjal
SECOND = {229, 230, 3052}
# The game's point is inside: Blackrock Mountain, Gnomeregan, Dire Maul
WALK_IN = {90, 229, 230, 429}


def trainers(db, profession, line, build, today):
    """Every trainer of a profession, with place and faction"""
    recipes = {npc for key in db.raw["recipe"] if f"s={line}," in db.raw["recipe"][key]
               for npc in values(db.get("recipe", key).get("t"))}
    recipes |= {npc for step in (db.get("prank", line) or {}).values() for npc in values(step)}
    rows = []
    for npc in sorted(recipes):
        if db.name("npc", npc):
            place = db.place(f"c{npc}")
            side = db.side(npc)
            if side in ("", "Both"):
                side = sources_tool.CAPITALS.get(place.get("zone"), side)
            faction, origin = assume(side)
            rows.append({"profession": profession, "id": str(npc), "name": db.name("npc", npc), **place,
                         "faction": faction, "origin": origin, "build": build, "date": today})
    return rows


def lessons(db, profession, recipes, build, today):
    """Which trainers teach each recipe, by ID"""
    rows = []
    for key in recipes:
        ids = sorted(npc for npc in values((db.get("recipe", key) or {}).get("t")) if db.name("npc", npc))
        if ids:
            rows.append({"profession": profession, "recipe_id": key, "trainer_ids": ",".join(map(str, ids)),
                         "origin": ORIGIN, "build": build, "date": today})
    return rows


def ranks(db, profession, line, build, today):
    """How to learn Journeyman, Expert and Artisan: one row per source, and who teaches each rank"""
    rows, taught = [], []
    common = {"profession": profession, "build": build, "date": today}
    spells = {(entry.get("skill"), entry.get("step")): key for key in db.raw["tspell"]
              for entry in [db.get("tspell", key)] if entry}

    def add(step, spell, kind, skill, level, faction="Both", origin=ORIGIN, **facts):
        rows.append({**common, "max_skill": str(75 * step), "spell_id": str(spell), "type": kind, "faction": faction,
                     "skill": str(skill or ""), "level": str(level or ""), "origin": origin, **facts})

    for step in (2, 3, 4):
        teachers = [npc for npc in values((db.get("prank", line) or {}).get(step)) if db.name("npc", npc)]
        spell = spells.get((int(line), step))
        if teachers and spell:
            # What most of them ask for
            offers = [tuple(values(offer)) for npc in teachers
                      for offer in [(db.get("ptrn", npc) or {}).get(step)] if offer]
            price, skill, level = collections.Counter(offers).most_common(1)[0][0] if offers else ("", "", "")
            # A rank costs the same in every profession. 10% less is a player's discount for reputation.
            normal = max((offer[1] for skill_line in PROFESSIONS for npc in values((db.get("prank", skill_line) or {}).get(step))
                          for offer in [(db.get("ptrn", npc) or {}).get(step)] if offer), default=0)
            if price and price * 10 == normal * 9:
                price = normal
            add(step, spell, "trainer", skill, level, price_copper=str(price or ""))
            taught.append({**common, "recipe_id": spell, "trainer_ids": ",".join(map(str, sorted(teachers))), "origin": ORIGIN})
        elif step == 3 and int(line) in BOOKS:
            spell, book = BOOKS[int(line)]
            facts = db.get("item", book) or {}
            for npc in values(db.get("vend", book)):
                if db.name("npc", npc):
                    faction, origin = assume(db.side(npc))
                    add(step, spell, "vendor", facts.get(11), facts.get(3), faction, origin, id=str(npc), item_id=str(book),
                        name=db.name("npc", npc), price_copper=db.price(book, npc), **db.place(f"c{npc}"))
        elif step == 4 and int(line) in QUESTS:
            spell, quests = QUESTS[int(line)]
            for quest in quests:
                facts, giver = db.get("quest", quest), values(db.get("qg", quest))
                if facts and giver:
                    side = {"A": "Alliance", "H": "Horde"}.get((db.get("qflag", quest) or "")[-1:], "Both")
                    add(step, spell, "quest", 225, facts.get(3), side, QUEST_ORIGIN, id=str(quest), name=facts[1],
                        **db.place(giver[0]))
    return rows, taught


def read_abilities(build):
    """For every item with a name: the spell that a character must know to use it, or 0"""
    path = Path(os.environ.get("FORMULARIUM_CACHE", ROOT / ".cache/db2")) / build / "ItemSparse.csv"
    if not path.exists():
        stop(f"{path} is missing. Run fetch-db2.sh {build} first. Nothing was changed.")
    with open(path, encoding="utf-8", newline="") as file:
        return {row["ID"]: row["RequiredAbility"] for row in csv.DictReader(file)}


def read_reputations(build):
    """The reputation that items ask for, by item ID"""
    factions = sources_tool.read_table(build, "Faction")
    found = {item: sources_tool.reputation(row, factions) for item, row in sources_tool.read_table(build, "ItemSparse").items()}
    return {item: text for item, text in found.items() if text}


def specializations(db, profession, recipes, sources, abilities, known, build, today):
    """Which recipes need a specialization. In doubt, none: a recipe that can be learned must not be hidden."""
    rows = []
    for key, recipe in recipes.items():
        items = [part.split(":")[0] for part in recipe["teach_items"].split(",") if part]
        by_item = {abilities[item] for item in items if item in abilities}
        own = [row for row in sources if row["recipe_id"] == key]
        trainers = {str(npc) for npc in values((db.get("recipe", key) or {}).get("t"))}
        trainers |= {row["id"] for row in own if row["type"] == "trainer" and row["id"]}
        by_trainer = {str((db.get("trainer", npc) or {}).get("need", 0)) for npc in trainers}
        by_product = {abilities.get(recipe["output_id"], "0")}
        origin = f"game files, build {build}: needed by the item that teaches it"
        needs = by_item
        if not by_item - {"0"}:
            if by_product != {"0"}:
                needs, origin = by_product | by_item, f"game files, build {build}: needed to use what it makes"
            elif by_trainer - {"0"}:
                needs, origin = set(by_trainer), f"{ORIGIN}: needed by every trainer who teaches it"
                if "0" in by_item and any(row["type"] != "trainer" for row in own):
                    needs.add("0")
        if needs - {"0"}:
            if len(needs) == 1 and needs <= known:
                rows.append({"profession": profession, "recipe_id": key, "spell_id": needs.pop(),
                             "origin": origin, "build": build, "date": today})
            else:
                print(f"doubt    {key} {recipe['name']}: not assigned to a specialization, "
                      f"needs {' or '.join(sorted(needs, key=int))} (0 = none)")
    return rows


def keep_user_ranks(path, rows):
    """A rank with a record of the user keeps all its rows. Otherwise the new ones, with their old date if
    nothing changed."""
    def by_rank(entries):
        result = collections.defaultdict(list)
        for row in entries:
            result[row["profession"], row["max_skill"]].append(row)
        return result

    def facts(row):
        return tuple(row.get(field, "") for field in RANK_FIELDS if field not in ("origin", "date", "build"))

    old, new = by_rank(read_tsv(path)), by_rank(rows)
    for rank, kept in old.items():
        if any(sources_tool.from_user(row["origin"]) for row in kept):
            mine, theirs = {facts(row) for row in kept}, {facts(row) for row in new.get(rank, [])}
            if theirs and mine != theirs:
                ask(f"{rank[0]} up to {rank[1]}", [f"{sum(row not in theirs for row in mine)} own / "
                                                   f"{sum(row not in mine for row in theirs)} other sources"])
            new[rank] = kept
        else:
            dates = {(facts(row), row["origin"], row["build"]): row["date"] for row in kept}
            for row in new.get(rank, []):
                row["date"] = dates.get((facts(row), row["origin"], row["build"]), row["date"])
    order = {slug: i for i, slug in enumerate(dict.fromkeys(rank[0] for rank in [*new]))}
    return [row for rank in sorted(new, key=lambda rank: (order[rank[0]], int(rank[1]))) for row in new[rank]]


def keep_user_rows(path, key, rows, label):
    """The new rows, with those of the user in place of ours. Rows that did not change keep their date."""
    old = {(row["profession"], row[key]): row for row in read_tsv(path)}
    result = {(row["profession"], row[key]): row for row in rows}
    for place, row in old.items():
        new = result.get(place)
        if sources_tool.from_user(row["origin"]):
            if new:
                conflict = sources_tool.differences(row, new)
                mine, theirs = row.get("trainer_ids", ""), new.get("trainer_ids", "")
                if set(mine.split(",")) != set(theirs.split(",")):
                    conflict.append(f"trainers {mine} / {theirs}")
                if row.get("min_level") and (row["min_level"], row["max_level"]) != (new["min_level"], new["max_level"]):
                    conflict.append(f"levels {row['min_level']} to {row['max_level']} / {new['min_level']} to {new['max_level']}")
                if row.get("spell_id", "") != new.get("spell_id", ""):
                    conflict.append(f"specialization {row['spell_id']} / {new['spell_id']}")
                ask(f"{label} {row.get('name') or row[key]}", conflict)
            result[place] = row
        elif new and all(new.get(field, "") == value for field, value in row.items() if field != "date"):
            new["date"] = row["date"]
    order = {slug: i for i, slug in enumerate(dict.fromkeys(slug for slug, _ in result))}
    return [result[place] for place in sorted(result, key=lambda place: (order[place[0]], int(place[1])))]


def write(path, fields, rows):
    lines = ["\t".join(fields)]
    for row in rows:
        cells = [str(row.get(field, "")) for field in fields]
        if any(re.search(r"[\t\r\n]", cell) for cell in cells):
            stop(f"a tab or line break in {cells}. Nothing was changed.")
        lines.append("\t".join(cells))
    part = path.with_name(path.name + ".part")
    part.write_text("\n".join(lines) + "\n", encoding="utf-8", newline="\n")
    return part, path


def main():
    parser = argparse.ArgumentParser(description="Fills gaps in the knowledge base from ForeverDB.")
    parser.add_argument("--record", action="store_true")
    args = parser.parse_args()
    sys.stdout.reconfigure(encoding="utf-8")
    db = ForeverDB()
    db.reputations = {}
    today = datetime.date.today().isoformat()
    review = {(row["profession"], row["recipe_id"]): row["decision"] for row in read_tsv(ROOT / "data/review.tsv")}
    known_spells = collections.defaultdict(set)
    for row in read_tsv(ROOT / "data/specialization-sources.tsv"):
        known_spells[row["profession"]].add(row["spell_id"])
    writes, everyone, taught, steps, special, before, build, abilities = [], [], [], [], [], [], "", {}
    levels = []
    other_prices = {(row["profession"], row["recipe_id"], row["vendor_id"]) for row in read_tsv(ROOT / "data/other-prices.tsv")}
    standings = read_tsv(ROOT / "data/reputations.tsv")  # recorded ones are never changed
    with_standing = {(row["profession"], row["recipe_id"]) for row in standings}
    for profession in read_tsv(ROOT / "data/professions.tsv"):
        slug = profession["slug"]
        catalogue = ROOT / "data/recipes" / f"{slug}.tsv"
        path = ROOT / "data/sources" / f"{slug}.tsv"
        if not catalogue.exists():
            continue
        build = catalogue.read_text(encoding="utf-8").split("\n", 1)[0].removeprefix("# build ")
        db.reputations = db.reputations or read_reputations(build)
        recipes = {row["recipe_id"]: {**row, "profession_name": profession["name"]} for row in read_tsv(catalogue)}
        rows = read_tsv(path)
        before += [dict(row) for row in rows]
        known, count = {row["recipe_id"] for row in rows}, collections.Counter()
        for row in rows:
            items = [int(part.split(":")[0]) for part in recipes[row["recipe_id"]]["teach_items"].split(",") if part]
            if sources_tool.from_user(row["origin"]):
                check_user_source(db, row, items, recipes[row["recipe_id"]]["name"])
            else:
                count.update(complete(db, row, items, build, (slug, row["recipe_id"], row["id"]) in other_prices))
        new = []
        for key, recipe in recipes.items():
            decision = review.get((slug, key), "" if recipe["flag"] else "include")
            if decision != "include" or key in known:
                continue
            found = find_sources(db, recipe)
            for row in found:
                row["requires"] = ", ".join(filter(None, [required_event(db, {"id": "", **row}), row.get("requires", "")]))
            count["recipes with a new source"] += bool(found)
            count["recipes still without"] += not found
            new += [{**row, "price_copper": row.get("price", ""), "build": build, "date": today} for row in found]
        widespread = [row["recipe_id"] for row in rows + new if row["type"] == "world"]
        named = {(row["recipe_id"], row["id"]) for row in rows + new if row.get("id")}
        for key in dict.fromkeys(widespread):
            for npc, why in best_droppers(db, recipes[key]):
                if (key, str(npc)) not in named:
                    faction, origin = assume("", f"ForeverDB, commit {COMMIT[:7]}, {why}, not checked in game")
                    new.append({"recipe_id": key, "type": "drop", "name": db.name("npc", npc), "id": str(npc), "faction": faction,
                                "origin": origin, "build": build, "date": today, **db.place(f"c{npc}")})
                    count["best droppers"] += 1
        rows += new
        rows.sort(key=lambda row: (int(row["recipe_id"]),
                                   "\t".join(row.get(field, "") for field in SOURCE_FIELDS[1:]).encode()))
        print(f"{slug}: {len(new)} new sources, " + ", ".join(f"{n} {what}" for what, n in sorted(count.items())))
        writes.append((path, SOURCE_FIELDS, rows))
        by_recipe = collections.defaultdict(list)
        for row in rows:
            by_recipe[row["recipe_id"]].append(row)
        for key, own in by_recipe.items():
            if (slug, key) not in with_standing:
                items = [int(part.split(":")[0]) for part in recipes[key]["teach_items"].split(",") if part]
                for vendor, title, need in missing_reputations(db, own, items):
                    print(f"{slug}: {key} {recipes[key]['name']} needs {need}" + (f" at {title}" if title else ""))
                    standings.append({"profession": slug, "recipe_id": key, "vendor_id": vendor, "vendor": title, "reputation": need,
                                      "origin": f"game files, build {build}", "build": build, "date": today})
        for key in dict.fromkeys(row["recipe_id"] for row in rows if row["type"] == "world"):
            found = drop_levels(db, recipes[key])
            if found:
                levels.append({"profession": slug, "recipe_id": key, "min_level": str(found[0]), "max_level": str(found[1]),
                               "origin": f"ForeverDB, commit {COMMIT[:7]}, middle half, levels of {found[2]} of the {found[3]} creatures it lists",
                               "build": build, "date": today})
        everyone += trainers(db, slug, profession["skill_line"], build, today)
        taught += lessons(db, slug, recipes, build, today)
        rank_rows, rank_lessons = ranks(db, slug, profession["skill_line"], build, today)
        steps += rank_rows
        taught += rank_lessons
        if known_spells[slug]:
            abilities = abilities or read_abilities(build)
            included = {key: recipe for key, recipe in recipes.items()
                        if review.get((slug, key), "" if recipe["flag"] else "include") == "include"}
            special += specializations(db, slug, included, rows, abilities, known_spells[slug], build, today)
    print("compared", dict(compare(db, before)))
    trainers_path, lessons_path = ROOT / "data/trainers.tsv", ROOT / "data/lessons.tsv"
    everyone = keep_user_rows(trainers_path, "id", everyone, "trainer")
    taught = keep_user_rows(lessons_path, "recipe_id", taught, "who teaches recipe")
    levels_path = ROOT / "data/drop-levels.tsv"
    levels = keep_user_rows(levels_path, "recipe_id", levels, "levels of the creatures that drop recipe")
    ranks_path = ROOT / "data/ranks.tsv"
    steps = keep_user_ranks(ranks_path, steps)
    special_path = ROOT / "data/specializations.tsv"
    special = keep_user_rows(special_path, "recipe_id", special, "specialization of recipe")
    path, rows, count = entrances(db, build, today)
    writes += [(path, ["dungeon", "zone", "x", "y", "origin", "build", "date"], rows),
               (trainers_path, TRAINER_FIELDS, everyone), (lessons_path, LESSON_FIELDS, taught),
               (levels_path, LEVEL_FIELDS, levels), (ROOT / "data/reputations.tsv", REPUTATION_FIELDS, standings),
               (ranks_path, RANK_FIELDS, steps), (special_path, SPECIALIZATION_FIELDS, special)]
    print(f"{count} entrances, {len(everyone)} trainers, {sum(bool(row.get('zone')) for row in everyone)} with a place, "
          f"{len(taught)} recipes and ranks that they teach, {len(steps)} sources of ranks, "
          f"{len(special)} recipes that need a specialization, "
          f"{len(levels)} widespread drops with levels")
    if not args.record:
        print("Nothing was changed. Use --record to add this.")
        return
    # First write everything beside its target, so that an error changes nothing
    for part, target in [write(*entry) for entry in writes]:
        part.replace(target)
    print("Recorded.")


if __name__ == "__main__":
    main()
