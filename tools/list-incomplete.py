#!/usr/bin/env python3
"""Writes data/INCOMPLETE.md: everything in the knowledge base that is still to be solved,
and data/HIDDEN.md: every recipe that is hidden from the addon, and why.

Usage: list-incomplete.py [--check]     (--check only says whether the files are up to date)
"""
import csv
import os
import sys
from pathlib import Path

ROOT = Path(os.environ.get("FORMULARIUM_ROOT", Path(__file__).resolve().parent.parent))
DATA = ROOT / "data"


def read_tsv(path):
    if not path.exists():
        return []
    with open(path, encoding="utf-8", newline="") as file:
        lines = (line for line in file if not line.startswith("#"))
        return list(csv.DictReader(lines, delimiter="\t", quoting=csv.QUOTE_NONE))


def section(title, note, lines):
    return [f"### {title} ({len(lines)})", "", note, "", *(f"- {line}" for line in lines), ""] if lines else []


def teaching_sides(slug):
    """For each recipe, the factions that its trainers with a known place serve"""
    trainers = {row["id"]: row for row in read_tsv(DATA / "trainers.tsv") if row["profession"] == slug}
    sides = {}
    for row in read_tsv(DATA / "lessons.tsv"):
        if row["profession"] == slug:
            known = [trainers[key] for key in row["trainer_ids"].split(",") if key in trainers]
            sides[row["recipe_id"]] = {trainer["faction"] for trainer in known if trainer["zone"]}
    return sides


def profession(slug, name, decisions, reasons):
    taught = teaching_sides(slug)
    recipes, undecided, doubtful = {}, [], []
    for row in read_tsv(DATA / "recipes" / f"{slug}.tsv"):
        decision = decisions.get((slug, row["recipe_id"]), "" if row["flag"] else "include")
        if decision == "include":
            recipes[row["recipe_id"]] = row
            # A reason that starts with "Exists" means that someone knows it from the game
            if row["flag"] and not reasons.get((slug, row["recipe_id"]), "").startswith("Exists"):
                doubtful.append(row)
        elif not decision:
            undecided.append(f"{row['name'] or 'unnamed'} ({row['recipe_id']}): {row['flag']}")

    by_recipe = {key: [] for key in recipes}
    for source in read_tsv(DATA / "sources" / f"{slug}.tsv"):
        if source["recipe_id"] in by_recipe:
            by_recipe[source["recipe_id"]].append(source)
    waiting = [row for row in read_tsv(DATA / "open" / f"{slug}.tsv") if row["recipe_id"] in recipes]

    missing, assumed, one_side, details, unchecked, total = [], [], [], [], 0, 0
    for key, recipe in recipes.items():
        label = f"{recipe['name']} ({key})"
        sources = by_recipe[key]
        sides = {source["faction"] for source in sources}
        if not sources:
            missing.append(label + (f", taught by {recipe['teach_names'].strip('; ')}" if recipe["teach_names"] else ""))
        elif len(sides) == 1 and "Both" not in sides:
            one_side.append(f"{label}: {sides.pop()} only")
        gaps = {}
        for source in sources:
            total += 1
            unchecked += "not reviewed" in source["origin"] or "not checked" in source["origin"]
            kind = source["type"]
            if "assumed Both" in source["origin"]:
                assumed.append(f"{label}: {kind} {source['name'] or source['zone']}".rstrip())
            lacks = []
            if kind in ("vendor", "quest", "object") and not source["name"]:
                lacks.append("name")
            if kind == "vendor" and not source["price_copper"]:
                lacks.append("price")
            if kind == "trainer" and not source["name"]:
                serves = taught.get(key)
                if not serves:
                    lacks.append("trainer names and places")
                elif len(serves) == 1 and source["faction"] == "Both" and "Both" not in serves:
                    one_side.append(f"{label}: trainers known for {serves.pop()} only")
            elif kind not in ("automatic", "world", "other") and not source["zone"]:
                lacks.append("zone and coordinates")
            elif kind in ("vendor", "quest") and not source["x"]:
                lacks.append("coordinates")
            if lacks:
                gaps.setdefault(", ".join(lacks), []).append(source["name"] or (f"{kind} {source['id']}" if source["id"] else kind))
        if gaps:
            details.append(f"{label}: " + "; ".join(
                lack if names == ["trainer"] else f"{lack} ({', '.join(names)})" for lack, names in gaps.items()))

    # A recorded source makes it likely that the recipe exists
    doubtful = [f"{row['name'] or 'unnamed'} ({row['recipe_id']}): {row['flag']}"
                + (", but has a source" if by_recipe[row["recipe_id"]] else "") for row in doubtful]

    lines = [f"## {name}", "",
             f"{len(recipes)} recipes in the addon, {len(recipes) - len(missing)} with a source. "
             f"{unchecked} of {total} sources have not been checked in game.", ""]
    lines += section("Undecided recipes", "Not in the addon until someone confirms that they exist in the game.", undecided)
    lines += section("Not confirmed to exist", "In the addon, but the game files suggest that they may be unused.", doubtful)
    known = {row["max_skill"] for row in read_tsv(DATA / "ranks.tsv") if row["profession"] == slug}
    lines += section("Ranks without a source", "The addon does not list them.",
                     [f"{title} ({skill})" for title, skill in (("Journeyman", "150"), ("Expert", "225"), ("Artisan", "300"))
                      if skill not in known])
    lines += section("Specializations without a source", "The addon says that the source is unknown.",
                     [f"{row['label']} ({row['spell_id']})" for row in read_tsv(DATA / "specialization-sources.tsv")
                      if row["profession"] == slug and not row["type"]])
    lines += section("No source", "The addon says that the source is unknown.", missing)
    lines += section("Faction assumed", "In the addon for both factions, because the real one is not known.", assumed)
    lines += section("Source not accepted yet", "Found in a dataset, but not in the addon.",
                     [f"{row['recipe']} ({row['recipe_id']}): {row['type']} {row['name']}, {row['zone'] or 'no zone'}" for row in waiting])
    lines += section("Source for one faction only", "May be right, or the other faction's source is missing.", one_side)
    lines += section("Missing details", "In the addon, but something about the source is not known.", details)
    return lines


def hidden(review):
    """The recipes that the addon leaves out, by profession and reason"""
    total = sum(row["decision"] == "exclude" for row in review)
    lines = ["# Hidden recipes", "",
             "Written by `tools/list-incomplete.py`. Do not edit: hide or show a recipe with `review-recipe.sh`, "
             "then run the script again.", "",
             f"{total} recipes are in the game files, but not in the addon.", ""]
    for profession in read_tsv(DATA / "professions.tsv"):
        slug = profession["slug"]
        names = {row["recipe_id"]: row["name"] for row in read_tsv(DATA / "recipes" / f"{slug}.tsv")}
        reasons = {}
        for row in review:
            if row["profession"] == slug and row["decision"] == "exclude":
                name = names.get(row["recipe_id"], "no longer in the game files") or "unnamed"
                reasons.setdefault(row["reason"], []).append(f"- {name} ({row['recipe_id']}), {row['date']}")
        if reasons:
            lines += [f"## {profession['name']}", ""]
            for reason, recipes in sorted(reasons.items()):
                lines += [f"### {reason} ({len(recipes)})", "", *sorted(recipes), ""]
    return lines


def main():
    review = read_tsv(DATA / "review.tsv")
    decisions = {(row["profession"], row["recipe_id"]): row["decision"] for row in review}
    reasons = {(row["profession"], row["recipe_id"]): row["reason"] for row in review}
    lines = ["# Incomplete records", "",
             "Written by `tools/list-incomplete.py`. Do not edit: solve an entry with `/add-source` or "
             "`review-recipe.sh`, then run the script again.", ""]
    for row in read_tsv(DATA / "professions.tsv"):
        lines += profession(row["slug"], row["name"], decisions, reasons)
    for name, content in (("INCOMPLETE.md", lines), ("HIDDEN.md", hidden(review))):
        text = "\n".join(content).rstrip() + "\n"
        target = DATA / name
        if "--check" in sys.argv[1:]:
            if not target.exists() or target.read_text(encoding="utf-8") != text:
                sys.exit(f"ERROR: data/{name} is out of date. Run tools/list-incomplete.py.")
            continue
        with open(target, "w", encoding="utf-8", newline="\n") as file:
            file.write(text)
        print(f"Wrote {target}")


if __name__ == "__main__":
    main()
