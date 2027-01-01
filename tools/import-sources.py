#!/usr/bin/env python3
"""Proposes recipe sources from Danpiel's Forever Data. Saves nothing in data/ by itself.

Usage:
  import-sources.py <profession> [--cross-check] [--commit SHA]
      Compares the dataset with our data and writes the new sources to
      .cache/import/<profession>.tsv, for the user to confirm.
  import-sources.py <profession> --accept-hints
      Says "yes" to every line of that file. Without a faction or a hint for it, the faction
      becomes Both, and the origin says that this is assumed.
  import-sources.py <profession> --record
      Records the lines that say "yes" under "accept", all of them or none. The others are
      kept in data/open/<profession>.tsv, to be solved later.

--cross-check also compares with ForeverDB, and takes hints for the factions of vendors from it.
Its leads are only shown, never written to a file in data/.
"""
import argparse
import collections
import csv
import datetime
import json
import os
import re
import sys
import urllib.request
from pathlib import Path

TOOLS = Path(__file__).resolve().parent
ROOT = Path(os.environ.get("FORMULARIUM_ROOT", TOOLS.parent))
DB2 = Path(os.environ.get("FORMULARIUM_CACHE", ROOT / ".cache/db2"))
CACHE = ROOT / ".cache/import"

# Fixed versions, so that a run can be repeated. Raise them on purpose, after a patch.
DATASET = "Danpiel's Forever Data"
DATASET_COMMIT = "690479ddc59548c9238cdc1c22bdc20671672561"
DATASET_URL = "https://raw.githubusercontent.com/Danpiel/foreverdata/{}/{}"
CHECK_COMMIT = "818581c81bffb63c8b1090e037a2f58b2f5c4250"
CHECK_URL = "https://raw.githubusercontent.com/foreverfraddons/forever-db/{}/ForeverDB/{}"
CHECK_FILES = ["ForeverDB.lua"] + [f"ForeverDB_{i}.lua" for i in range(2, 8)]

REVIEWED = "approved by the user, not checked in game"
IN_BULK = "accepted in bulk, not reviewed one by one or checked in game"
ASSUMED = "faction unknown, assumed Both"

# Vendors here serve one side, whatever a hint says
CAPITALS = {"Stormwind City": "Alliance", "Ironforge": "Alliance", "Darnassus": "Alliance",
            "Orgrimmar": "Horde", "Thunder Bluff": "Horde", "Undercity": "Horde"}

# Same rules as add-source.sh
TYPES = {"trainer", "vendor", "drop", "zone", "world", "object", "quest", "automatic", "other"}
FACTIONS = {"Alliance", "Horde", "Both"}
FACTS = ["recipe_id", "type", "name", "id", "zone", "x", "y", "faction", "price", "requires"]

STANDINGS = ["Hated", "Hostile", "Unfriendly", "Neutral", "Friendly", "Honored", "Revered", "Exalted"]
COLUMNS = ["accept", "recipe_id", "recipe", "type", "name", "id", "zone", "x", "y", "faction",
           "faction_hint", "price", "requires", "origin", "build"]


def stop(message):
    sys.exit(f"ERROR: {message}")


def from_user(origin):
    """Whether a record comes from the user. Those are never changed by a script. Records of a
    dataset that the user approved are not meant."""
    return "user" in origin and not origin.startswith((DATASET, "ForeverDB"))


def differences(ours, theirs):
    """What a dataset says otherwise than our record: a list of texts. Both use our column names."""
    found = [f"{field} {ours[field]} / {theirs[field]}" for field in ("zone", "faction", "price_copper")
             if ours.get(field) and theirs.get(field) and ours[field] != theirs[field]]
    if ours.get("x") and theirs.get("x") and ours.get("zone") == theirs.get("zone"):
        if max(abs(float(ours[axis]) - float(theirs[axis])) for axis in "xy") > 3:
            found.append(f"place {ours['x']}, {ours['y']} / {theirs['x']}, {theirs['y']}")
    return found


def download(url, target):
    """Reuses an earlier download. The version is part of the path."""
    if not target.exists():
        print(f"Downloading {target.name}")
        request = urllib.request.Request(url, headers={"User-Agent": "formularium-tools/0.1"})
        try:
            with urllib.request.urlopen(request, timeout=180) as response:
                content = response.read()
        except OSError as error:
            stop(f"could not download {url}: {error}")
        target.parent.mkdir(parents=True, exist_ok=True)
        part = target.with_name(target.name + ".part")
        part.write_bytes(content)
        part.replace(target)
    return target


def read_tsv(path):
    if not path.exists():
        return []
    with open(path, encoding="utf-8", newline="") as file:
        lines = (line for line in file if not line.startswith("#"))
        return list(csv.DictReader(lines, delimiter="\t", quoting=csv.QUOTE_NONE))


def read_table(build, name):
    path = DB2 / build / f"{name}.csv"
    if not path.exists():
        stop(f"game table {name} is missing. Run fetch-db2.sh {build} first.")
    with open(path, encoding="utf-8", newline="") as file:
        return {row["ID"]: row for row in csv.DictReader(file)}


def reputation(item, factions):
    """What a row of ItemSparse asks for, such as "Argent Dawn - Honored", or nothing"""
    if item.get("MinFactionID", "0") == "0":
        return ""
    return f"{factions[item['MinFactionID']]['Name_lang']} - {STANDINGS[int(item['MinReputation'])]}"


class Dataset:
    def __init__(self, profession, line, commit, build):
        folder = CACHE / commit
        path = download(DATASET_URL.format(commit, "professions.json"), folder / "professions.json")
        with open(path, encoding="utf-8") as file:
            self.data = json.load(file)
        for field in ("build", "professions", "recipe_items", "npcs", "quests", "instances", "vendor_prices",
                      "objects", "recipe_instances"):
            if field not in self.data:
                stop(f"the dataset has no field '{field}'. Its format has changed.")
        if self.data["build"] != build:
            stop(f"the dataset is for build {self.data['build']}, but our recipes are for {build}")
        found = [p for p in self.data["professions"] if p["id"] == line]
        if not found:
            print(f"The dataset has no {profession}. Nothing can be proposed.")
        self.recipes = {str(recipe["spell"]): recipe for recipe in (found[0]["recipes"] if found else [])}
        self.origin = f"{DATASET}, commit {commit[:7]}, {REVIEWED}"
        self.zones = read_table(build, "UiMap")
        self.items = read_table(build, "ItemSparse")
        self.factions = read_table(build, "Faction")

    def place(self, npc):
        if npc.get("instance"):
            return {"zone": self.data["instances"][npc["instance"]]["name"]}
        if not npc.get("place"):
            return {}
        zone, x, y = npc["place"]
        if str(zone) not in self.zones:
            stop(f"map {zone} is not in the game table UiMap")
        return {"zone": self.zones[str(zone)]["Name_lang"], "x": f"{x * 100:.1f}", "y": f"{y * 100:.1f}"}

    def reputation(self, item):
        return reputation(self.items.get(item, {}), self.factions)

    def sources(self, recipe, profession):
        """Every source the dataset has for a recipe."""
        result = []
        if recipe.get("auto"):
            result.append({"type": "automatic", "faction": "Both"})
        if "trainer" in recipe:
            # All trainers of a profession teach the same, on both sides: one source for all
            result.append({"type": "trainer", "faction": "Both", "price": str(recipe["trainer"] or ""),
                           "requires": f"{profession} {recipe['skill']}"})
        item = str(recipe.get("recipe_item", ""))
        for kind, *entry in self.data["recipe_items"].get(item, []):
            key = str(entry[0])
            if kind == "w":
                # More creatures drop it than the dataset lists
                source = {"type": "world"}
            elif kind in ("v", "d", "o"):
                npc = self.data["objects" if kind == "o" else "npcs"].get(key, {})
                source = {"type": {"v": "vendor", "d": "drop", "o": "object"}[kind], "id": key,
                          "name": npc.get("name", ""), **self.place(npc)}
                if kind == "v":
                    source["price"] = str(self.data["vendor_prices"].get(item, ""))
                    source["requires"] = self.reputation(item)
            elif kind == "q":
                quest = self.data["quests"].get(key, {})
                giver = quest.get("giver", "")
                npc = self.data["npcs"].get(giver[1:], {}) if giver.startswith("n") else {}
                source = {"type": "quest", "id": key, "name": quest.get("title", ""), **self.place(npc),
                          "faction_hint": {1: "Alliance", 2: "Horde"}.get(quest.get("side"), "")}
            else:
                print(f"skipped  {recipe['name']}: source kind '{kind}' is not supported yet")
                continue
            result.append(source)
        # Drops of a whole dungeon, unless one of its creatures is already named
        for instance, _ in self.data["recipe_instances"].get(item, []):
            zone = self.data["instances"][instance]["name"]
            if not any(source.get("zone") == zone for source in result):
                result.append({"type": "drop", "zone": zone})
        return result


class CrossCheck:
    """Reads the few ForeverDB tables needed. The files are only searched, never run."""

    def __init__(self, commit=CHECK_COMMIT):
        self.tables = {"npc": {}, "vend": {}, "drop": {}, "rew": {}, "nfac": {}, "quest": {}, "recipe": {}}
        table = None
        for name in CHECK_FILES:
            path = download(CHECK_URL.format(commit, name), CACHE / commit / name)
            with open(path, encoding="utf-8") as file:
                for line in file:
                    start = re.search(r"\bD\.(\w+)\b", line[:80])
                    if start:
                        table = start[1]
                    if table in self.tables:
                        entry = re.match(r"t\[(\d+)\]=(.*)", line)
                        if entry:
                            self.tables[table][entry[1]] = entry[2].strip()

    def numbers(self, table, key):
        return re.findall(r"\d+", self.tables[table].get(key, ""))

    def text(self, table, key):
        found = re.match(r'\{?"((?:[^"\\]|\\.)*)"', self.tables[table].get(key, ""))
        return found[1] if found else ""

    def faction(self, npc):
        return {"A": "Alliance", "H": "Horde", "AH": "Both"}.get(self.text("nfac", npc), "")

    def trainers(self, recipe):
        found = re.search(r"\bt=\{([\d,]+)\}", self.tables["recipe"].get(recipe, ""))
        return {("trainer", npc) for npc in found[1].split(",") if npc} if found else set()

    def sources(self, item):
        vendors = self.numbers("vend", item)
        found = {("vendor", npc) for npc in vendors}
        found |= {("quest", quest) for quest in self.numbers("rew", item)}
        # Pairs of creature and chance. Vendors are repeated here with chance 0.
        found |= {("drop", npc) for npc in self.numbers("drop", item)[::2] if npc not in vendors}
        return found


def propose(args, profession, line):
    catalogue_path = ROOT / "data/recipes" / f"{args.profession}.tsv"
    if not catalogue_path.exists():
        stop(f"no catalogue for '{args.profession}'")
    build = catalogue_path.read_text(encoding="utf-8").split("\n", 1)[0].removeprefix("# build ")
    decisions = {row["recipe_id"]: row["decision"] for row in read_tsv(ROOT / "data/review.tsv")
                 if row["profession"] == args.profession}
    # Doubtful recipes wait for a decision first
    catalogue = [row for row in read_tsv(catalogue_path)
                 if decisions.get(row["recipe_id"], "" if row["flag"] else "include") == "include"]
    recorded = {}
    for row in read_tsv(ROOT / "data/sources" / f"{args.profession}.tsv"):
        recorded.setdefault(row["recipe_id"], []).append(row)

    dataset = Dataset(profession, line, args.commit, build)
    check = CrossCheck() if args.cross_check else None
    rows, missing, count = [], [], 0
    for ours in catalogue:
        key, name = ours["recipe_id"], ours["name"]
        theirs = dataset.recipes.get(key)
        sources = dataset.sources(theirs, profession) if theirs else []
        for source in sources:
            same = [r for r in recorded.get(key, [])
                    if r["type"] == source["type"] and r["name"] == source.get("name", "")
                    and (r["name"] or (r["id"], r["zone"]) == (source.get("id", ""), source.get("zone", "")))]
            if source["type"] in ("drop", "world") and any(
                    r["type"] == "world" or r["type"] == "zone" and source.get("zone", r["zone"]) == r["zone"] for r in recorded.get(key, [])):
                count += 1  # its creatures are not listed one by one
                continue
            label = " ".join(filter(None, [source["type"], source.get("name") or source.get("zone")]))
            if same:
                count += 1
                conflict = [f"{field} {same[0][field]} / {source[field]}" for field in ("zone", "faction")
                            if same[0][field] and source.get(field) and same[0][field] != source[field]]
                if from_user(same[0]["origin"]):
                    conflict = differences(same[0], {**source, "price_copper": source.get("price", "")})
                    if conflict:
                        print(f"ask      {key} {name}: {label}, the user's record / {DATASET}:", "; ".join(conflict))
                        continue
                print(f"{'conflict' if conflict else 'recorded'} {key} {name}: {label}", *conflict)
                continue
            if check and source["type"] == "vendor":
                hint = check.faction(source["id"])
                if hint in ("", "Both"):
                    hint = CAPITALS.get(source.get("zone"), hint)
                source["faction_hint"] = hint
            rows.append({"recipe_id": key, "recipe": name, "origin": dataset.origin, "build": build, **source})
            print(f"new      {key} {name}: {label}")
        if not sources and key not in recorded:
            missing.append(ours)

        if check:
            items = [part.split(":")[0] for part in ours["teach_items"].split(",") if part]
            other = set().union(*(check.sources(item) for item in items)) if items else set()
            mine = {(s["type"], s["id"]) for s in sources if s.get("id")}
            if other and mine and not mine & other:
                print(f"disagree {key} {name}: ForeverDB names none of these sources")
            if not sources and key not in recorded:
                for kind, number in sorted(other | check.trainers(key)):
                    title = check.text("quest" if kind == "quest" else "npc", number)
                    print(f"lead     {key} {name}: {kind} {title or 'unnamed'} ({number}), unconfirmed")

    for ours in missing:
        print(f"nothing  {ours['recipe_id']} {ours['name']}" +
              (f" (taught by {ours['teach_names']})" if ours["teach_names"] else ""))
    summarise(rows)
    target = CACHE / f"{args.profession}.tsv"
    write_tsv(target, rows)
    print(f"{len(rows)} new, {count} already recorded, {len(missing)} recipes without a source. "
          f"Proposal: {target}")


def write_tsv(path, rows):
    path.parent.mkdir(parents=True, exist_ok=True)
    with open(path, "w", encoding="utf-8", newline="") as file:
        writer = csv.DictWriter(file, COLUMNS, delimiter="\t", restval="", lineterminator="\n",
                                quoting=csv.QUOTE_NONE, quotechar=None)
        writer.writeheader()
        writer.writerows(rows)


def summarise(rows):
    """Names each vendor, creature and quest once, by the faction it seems to be for."""
    groups = collections.defaultdict(set)
    for row in rows:
        if row.get("name"):
            faction = row.get("faction") or row.get("faction_hint") or "Unknown faction"
            groups[faction, row["type"]].add(f"{row['name']} ({row.get('zone') or 'no zone'})")
    for (faction, kind), names in sorted(groups.items()):
        print(f"{faction}, {kind}: {', '.join(sorted(names))}")


def accept_hints(args):
    path = CACHE / f"{args.profession}.tsv"
    rows = read_tsv(path)
    for row in rows:
        if row["accept"]:
            continue
        row["accept"] = "yes"
        row["origin"] = row["origin"].replace(REVIEWED, IN_BULK)
        row["faction"] = row["faction"] or row["faction_hint"]
        if not row["faction"]:
            row["faction"] = "Both"
            row["origin"] += f", {ASSUMED}"
            print(f"assumed  {row['recipe_id']} {row['recipe']}: {row['type']} {row['name']}, Both")
    write_tsv(path, rows)
    print(f"{sum(row['accept'] == 'yes' for row in rows)} of {len(rows)} accepted. Nothing is recorded yet.")


def problem(row, known):
    """Says why a line cannot be recorded, or returns nothing."""
    if row["recipe_id"] not in known:
        return "is not in the catalogue"
    if not row["faction"]:
        return "has no faction"
    if row["faction"] not in FACTIONS or row["type"] not in TYPES:
        return f"has an unsupported type or faction: {row['type']}, {row['faction']}"
    if not re.fullmatch(r"\d*", row["id"]) or not re.fullmatch(r"\d*", row["price"]):
        return "has an ID or price that is not a whole number"
    if bool(row["x"]) != bool(row["y"]):
        return "has only half of its coordinates"
    for value in filter(None, (row["x"], row["y"])):
        if not re.fullmatch(r"\d{1,3}(\.\d+)?", value) or float(value) > 100:
            return f"has a coordinate that is not between 0 and 100: {value}"
    if not row["origin"] or not row["build"]:
        return "has no origin or build"
    return ""


def record(args):
    path = CACHE / f"{args.profession}.tsv"
    proposed = read_tsv(path)
    accepted = [row for row in proposed if row["accept"] == "yes"]
    if not accepted:
        stop(f"no line says 'yes' under 'accept' in {path}")
    known = {row["recipe_id"] for row in read_tsv(ROOT / "data/recipes" / f"{args.profession}.tsv")}
    target = ROOT / "data/sources" / f"{args.profession}.tsv"
    header, *lines = target.read_text(encoding="utf-8").splitlines()
    seen = {tuple(line.split("\t")[:len(FACTS)]) for line in lines}
    today = datetime.date.today().isoformat()
    for row in accepted:
        facts = tuple(row[field] for field in FACTS)
        reason = problem(row, known) or ("is already recorded" if facts in seen else "")
        if reason:
            stop(f"{row['recipe']} ({row['type']} {row['name']}) {reason}. Nothing was recorded.")
        seen.add(facts)
        lines.append("\t".join([*facts, row["origin"], row["build"], today]))
    # Same order as add-source.sh: by recipe, then by the rest of the line
    lines.sort(key=lambda line: (int(line.split("\t", 1)[0]), line.split("\t", 1)[1].encode()))
    part = target.with_name(target.name + ".part")
    part.write_text("\n".join([header, *lines]) + "\n", encoding="utf-8", newline="\n")
    part.replace(target)
    open_rows = [row for row in proposed if row["accept"] != "yes"]
    open_path = ROOT / "data/open" / f"{args.profession}.tsv"
    if open_rows:
        write_tsv(open_path, open_rows)
    else:
        open_path.unlink(missing_ok=True)
    print(f"{len(accepted)} recorded, {len(open_rows)} left open")


def main():
    parser = argparse.ArgumentParser(description="Proposes recipe sources from an outside dataset.")
    parser.add_argument("profession")
    parser.add_argument("--commit", default=DATASET_COMMIT)
    parser.add_argument("--cross-check", action="store_true")
    parser.add_argument("--accept-hints", action="store_true")
    parser.add_argument("--record", action="store_true")
    args = parser.parse_args()
    sys.stdout.reconfigure(encoding="utf-8")
    found = [row for row in read_tsv(ROOT / "data/professions.tsv") if row["slug"] == args.profession]
    if not found:
        stop(f"unknown profession '{args.profession}' (see data/professions.tsv)")
    if args.record:
        record(args)
    elif args.accept_hints:
        accept_hints(args)
    else:
        propose(args, found[0]["name"], int(found[0]["skill_line"]))


if __name__ == "__main__":
    main()
