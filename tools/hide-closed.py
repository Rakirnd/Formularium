#!/usr/bin/env python3
"""Hides recipes that depend on a raid which is not open yet, and brings them back when it opens.

Usage:
  hide-closed.py             Shows what would change
  hide-closed.py --record    Writes it to data/review.tsv

Which raids are closed is in data/instances.tsv. A recipe is hidden (the user's decision) if
  - it can only be obtained there, or from a vendor who waits for that raid (VENDORS), or
  - the user said that it waits for that raid (RECIPES), or
  - it needs a material that can only be obtained there, also if that is made from such a material.
Where things come from is read from ForeverDB. In doubt a recipe stays visible. It always stays if
  - it drops in an open raid, whatever materials it needs, or
  - its "include" line in data/review.tsv has a reason that starts with "Obtainable".

Only lines of data/review.tsv whose reason starts with "Closed raid:" are changed or removed. A recipe
that has another decision keeps it, unless it is "include": then that is noted in the reason, and comes
back with the recipe. Run generate-lua.sh and write-professions.py afterwards.
"""
import argparse
import collections
import datetime
import importlib.util
import sys
from pathlib import Path

spec = importlib.util.spec_from_file_location("fill_gaps", Path(__file__).resolve().parent / "fill-gaps.py")
gaps = importlib.util.module_from_spec(spec)
spec.loader.exec_module(gaps)
DATA, read_tsv, values = gaps.ROOT / "data", gaps.read_tsv, gaps.values
gaps.TABLES |= {"idrop", "skin"}

FIELDS = ["profession", "recipe_id", "decision", "reason", "date"]
KEEP = "Obtainable"
MARK, BEFORE = "Closed raid: ", "; before: include, "
# Vendors outside a raid who only sell once it opens, by map ID of the raid
VENDORS = {
    "14921": 309,  # Rin'wosho the Trader: Zul'Gurub, according to the user, 2027-01-01
    "12944": 409,  # Lokhtos Darkbargainer: Molten Core. The user did not find him in the game on 2027-01-01
}
# Single recipes that wait for a raid, by map ID of the raid
RECIPES = {
    ("leatherworking", "19093"): 469,  # Onyxia Scale Cloak: Blackwing Lair, according to the user, 2027-01-01
}
RAID_BOSS = 3  # rank in ForeverDB
NEW = 200000  # creatures and objects with a higher ID are new in Forever


class Places:
    def __init__(self, db, closed):
        self.db, self.closed, self.known = db, closed, {}

    def of(self, key):
        """The closed raid of "c<creature>" or "o<object>", "" if it is elsewhere, None if unknown"""
        if key not in self.known:
            maps = {spawn.get(1) for spawn in values(self.db.get("spw", key))}
            raid = (maps | {VENDORS.get(key[1:]) if key[0] == "c" else None}) & set(self.closed)
            if raid and key[0] == "c" and (key[1:] in VENDORS or (self.db.get("npc", key[1:]) or {}).get(5) == RAID_BOSS):
                # Some also stand elsewhere for an event, such as General Rajaxx in Silithus
                self.known[key] = self.closed[min(raid)]
            elif self.db.get("spm", key) or maps - set(self.closed) or self.db.place(key):
                self.known[key] = ""
            elif maps:
                self.known[key] = self.closed[min(maps)]
            else:
                # Without a place: if new in Forever, it may well be in an open one
                self.known[key] = "" if int(key[1:]) >= NEW else None
        return self.known[key]

    def raids(self, item):
        """The closed raids that an item comes from, or an empty set if it may come from elsewhere"""
        db, found = self.db, set()
        for table, kind in (("drop", "c"), ("skin", "c"), ("odrop", "o")):
            found |= {self.of(f"{kind}{source}") for source in values(db.get(table, item))[::2]}
        found |= {self.of(f"c{npc}") for npc in values(db.get("vend", item))}
        if any(not db.get("qgone", quest) for quest in values(db.get("rew", item))) or db.get("idrop", item):
            return set()
        return set() if "" in found else found - {None}


def drops_in_open_raid(places, recipe):
    """Whether a creature of an open raid drops it. One that is new and without a place may be in one."""
    db = places.db
    for item in ids(recipe["teach_items"]):
        for npc in values(db.get("drop", item))[::2]:
            place = db.place(f"c{npc}").get("zone")
            if place in db.raids or not place and npc >= NEW:
                return True
    return False


def ids(text):
    return [part.split(":")[0] for part in text.split(",") if part]


def find(places, recipes):
    """Recipes to hide, by profession and ID: the raids"""
    makers, materials, hidden = collections.defaultdict(list), {}, {}
    for key, raid in RECIPES.items():
        if key in recipes and raid in places.closed:
            hidden[key] = {places.closed[raid]}
    for key, recipe in recipes.items():
        if recipe["output_id"]:
            makers[recipe["output_id"]].append(key)
        items = ids(recipe["teach_items"])
        taught = [places.raids(item) for item in items]
        other = any(row["type"] in ("trainer", "quest", "automatic", "other") for row in recipe["sources"])
        if taught and all(taught) and not other and not (places.db.get("recipe", key[1]) or {}).get("t"):
            hidden[key] = hidden.get(key, set()).union(*taught)
        for item in ids(recipe["reagents"]):
            materials.setdefault(item, places.raids(item))
    crafted = {item for item in materials if item in makers}
    blocked = {item: raids for item, raids in materials.items() if raids and item not in crafted}
    size = -1
    while size != len(hidden) + len(blocked):
        size = len(hidden) + len(blocked)
        for key, recipe in recipes.items():
            for item in ids(recipe["reagents"]):
                if item in blocked:
                    hidden[key] = hidden.get(key, set()) | blocked[item]
        for item in crafted - set(blocked):
            # Nobody can make it, and it is not known to come from anywhere else
            sources = [places.db.get(table, item) for table in ("drop", "skin", "odrop", "vend", "rew", "idrop")]
            if all(maker in hidden for maker in makers[item]) and (materials[item] or not any(sources)):
                blocked[item] = set().union(*(hidden[maker] for maker in makers[item]))
    return {key: raids for key, raids in hidden.items() if not drops_in_open_raid(places, recipes[key])}


def main():
    parser = argparse.ArgumentParser(description="Hides recipes that depend on a closed raid.")
    parser.add_argument("--record", action="store_true")
    args = parser.parse_args()
    sys.stdout.reconfigure(encoding="utf-8")
    closed = {}
    for row in read_tsv(DATA / "instances.tsv"):
        if row["status"] == "closed":
            if not row["map_id"]:
                gaps.stop(f"{row['instance']} has no map_id in data/instances.tsv")
            closed[int(row["map_id"])] = row["instance"]
    old = read_tsv(DATA / "review.tsv")
    review, ours = {}, {}
    for row in old:
        key = row["profession"], row["recipe_id"]
        if row["reason"].startswith(MARK):
            ours[key] = row
            _, before, reason = row["reason"].partition(BEFORE)
            if before:
                review[key] = {**row, "decision": "include", "reason": reason}
        else:
            review[key] = row
    recipes = {}
    for profession in read_tsv(DATA / "professions.tsv"):
        slug = profession["slug"]
        sources = collections.defaultdict(list)
        for row in read_tsv(DATA / "sources" / f"{slug}.tsv"):
            sources[row["recipe_id"]].append(row)
        for row in read_tsv(DATA / "recipes" / f"{slug}.tsv"):
            key = slug, row["recipe_id"]
            if key in review and review[key]["decision"] == "include" and review[key]["reason"].startswith(KEEP):
                continue
            if (review[key]["decision"] if key in review else "" if row["flag"] else "include") == "include":
                recipes[key] = {**row, "sources": sources[row["recipe_id"]]}
    hidden = find(Places(gaps.ForeverDB(), closed), recipes) if closed else {}
    today = datetime.date.today().isoformat()
    for key, raids in hidden.items():
        reason = MARK + ", ".join(sorted(raids)) + (BEFORE + review[key]["reason"] if key in review else "")
        row = {"profession": key[0], "recipe_id": key[1], "decision": "exclude", "reason": reason, "date": today}
        review[key] = ours[key] if key in ours and ours[key]["reason"] == reason else row
    for key in sorted(set(hidden) - set(ours), key=lambda key: (key[0], int(key[1]))):
        print(f"hide     {key[0]} {key[1]} {recipes[key]['name']}: {', '.join(sorted(hidden[key]))}")
    for key in sorted(set(ours) - set(hidden)):
        print(f"show     {key[0]} {key[1]}: {ours[key]['reason']}")
    print(f"{len(hidden)} recipes depend on {len(closed)} closed raids")
    if not args.record:
        print("Nothing was changed. Use --record to write it.")
        return
    rows = sorted(review.values(), key=lambda row: (row["profession"], int(row["recipe_id"])))
    part, target = gaps.write(DATA / "review.tsv", FIELDS, rows)
    part.replace(target)
    print("Recorded.")


if __name__ == "__main__":
    main()
