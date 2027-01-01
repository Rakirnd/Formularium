#!/usr/bin/env python3
"""Writes the files of each profession in professions/<profession>/:
  INCOMPLETE.md  everything in the knowledge base that is still to be solved
  HIDDEN.md      every recipe that is hidden from the addon, and why
  CHANGELOG.md   its changes by version, taken from the headings of the main CHANGELOG.md
and the overview of all professions, professions/README.md. TESTING.md is written by hand.

Usage: write-professions.py [--check]     (--check only says whether the files are up to date)
"""
import csv
import os
import re
import sys
from pathlib import Path

ROOT = Path(os.environ.get("FORMULARIUM_ROOT", Path(__file__).resolve().parent.parent))
DATA = ROOT / "data"
PAGES = ROOT / "professions"
FOR_ALL = "All professions"  # heading in the main changelog
WRITTEN = "Written by `tools/write-professions.py`. Do not edit"


def read_tsv(path):
    if not path.exists():
        return []
    with open(path, encoding="utf-8", newline="") as file:
        lines = (line for line in file if not line.startswith("#"))
        return list(csv.DictReader(lines, delimiter="\t", quoting=csv.QUOTE_NONE))


def section(title, note, lines):
    return [f"## {title} ({len(lines)})", "", note, "", *(f"- {line}" for line in lines), ""] if lines else []


def teaching_sides(slug):
    """For each recipe, the factions that its trainers with a known place serve"""
    trainers = {row["id"]: row for row in read_tsv(DATA / "trainers.tsv") if row["profession"] == slug}
    sides = {}
    for row in read_tsv(DATA / "lessons.tsv"):
        if row["profession"] == slug:
            known = [trainers[key] for key in row["trainer_ids"].split(",") if key in trainers]
            sides[row["recipe_id"]] = {trainer["faction"] for trainer in known if trainer["zone"]}
    return sides


def incomplete(slug, name, decisions, reasons):
    """The page of incomplete records, and how many recipes the addon has and lacks a source for"""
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
    other_prices = {(row["recipe_id"], row["vendor_id"]) for row in read_tsv(DATA / "currency-prices.tsv") if row["profession"] == slug}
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
            if kind == "vendor" and not source["price_copper"] and (key, source["id"]) not in other_prices:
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

    lines = [f"# {name}: incomplete records", "",
             f"{WRITTEN}: solve an entry with `/add-source` or `review-recipe.sh`, then run the script again.", "",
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
    return lines, len(recipes), len(missing)


def hidden(slug, name, review):
    """The page of recipes that the addon leaves out, by reason, and how many there are"""
    names = {row["recipe_id"]: row["name"] for row in read_tsv(DATA / "recipes" / f"{slug}.tsv")}
    reasons = {}
    for row in review:
        if row["profession"] == slug and row["decision"] == "exclude":
            recipe = names.get(row["recipe_id"], "no longer in the game files") or "unnamed"
            reasons.setdefault(row["reason"], []).append(f"- {recipe} ({row['recipe_id']}), {row['date']}")
    total = sum(map(len, reasons.values()))
    count = "No recipe is" if not total else "1 recipe is" if total == 1 else f"{total} recipes are"
    lines = [f"# {name}: hidden recipes", "",
             f"{WRITTEN}: hide or show a recipe with `review-recipe.sh`, then run the script again.", "",
             f"{count} in the game files, but not in the addon.", ""]
    for reason, recipes in sorted(reasons.items()):
        lines += [f"## {reason} ({len(recipes)})", "", *sorted(recipes), ""]
    return lines, total


def read_changelog(names):
    """The versions of the main changelog: the title, and the lines under each heading"""
    path, versions = ROOT / "CHANGELOG.md", []
    for number, line in enumerate(path.read_text(encoding="utf-8").splitlines() if path.exists() else [], 1):
        if line.startswith("## "):
            versions.append((line[3:], {}))
            heading = FOR_ALL
        elif line.startswith("### "):
            heading = line[4:].strip()
            if heading != FOR_ALL and heading not in names:
                sys.exit(f"ERROR: CHANGELOG.md line {number}: '{heading}' is not a profession. Nothing was changed.")
        elif versions:
            versions[-1][1].setdefault(heading, []).append(line)
    return versions


def changelog(name, versions):
    lines = [f"# {name}: changes", "",
             f"{WRITTEN}: write a change under \"### {name}\" in [the main changelog](../../CHANGELOG.md), then run the "
             "script again. Changes that concern all professions are only there.", ""]
    own = [(title, "\n".join(parts[name]).strip()) for title, parts in versions if name in parts]
    for title, text in own:
        lines += [f"## {title}", "", text, ""]
    return lines if own else lines + ["No changes of its own yet.", ""]


def overview(rows):
    lines = ["# Professions", "",
             f"{WRITTEN}, except for the tests, which are written by hand.", "",
             "Everything about one profession is linked here. Tests that concern the whole addon are in "
             "[TESTING.md](../TESTING.md), and rules for all professions in [the shared specs](../openspec/specs).", "",
             "| Profession | Recipes | Without a source | Hidden | Open tests | Changes | Rules | Data |",
             "|---|---|---|---|---|---|---|---|"]
    for slug, name, lua, recipes, missing, left_out, tests in rows:
        lines.append(f"| **{name}** | {recipes} | [{missing}]({slug}/INCOMPLETE.md) | [{left_out}]({slug}/HIDDEN.md) "
                     f"| [{tests}]({slug}/TESTING.md) | [changes]({slug}/CHANGELOG.md) "
                     f"| [spec](../openspec/specs/profession-{slug}/spec.md) "
                     f"| [recipes](../data/recipes/{slug}.tsv), [sources](../data/sources/{slug}.tsv), "
                     f"[in the addon](../Formularium/Data/{lua}.lua) |")
    return lines


def main():
    review = read_tsv(DATA / "review.tsv")
    decisions = {(row["profession"], row["recipe_id"]): row["decision"] for row in review}
    reasons = {(row["profession"], row["recipe_id"]): row["reason"] for row in review}
    professions = read_tsv(DATA / "professions.tsv")
    versions = read_changelog({row["name"] for row in professions})
    pages, rows = {}, []
    for row in professions:
        slug, name = row["slug"], row["name"]
        pages[f"{slug}/INCOMPLETE.md"], recipes, missing = incomplete(slug, name, decisions, reasons)
        pages[f"{slug}/HIDDEN.md"], left_out = hidden(slug, name, review)
        pages[f"{slug}/CHANGELOG.md"] = changelog(name, versions)
        tests = PAGES / slug / "TESTING.md"
        open_tests = len(re.findall(r"^- \[ \]", tests.read_text(encoding="utf-8"), re.M)) if tests.exists() else 0
        rows.append((slug, name, row["lua_name"], recipes, missing, left_out, open_tests))
    pages["README.md"] = overview(rows)
    written = 0
    for page, lines in pages.items():
        text = "\n".join(lines).rstrip() + "\n"
        target = PAGES / page
        if target.exists() and target.read_text(encoding="utf-8") == text:
            continue
        if "--check" in sys.argv[1:]:
            sys.exit(f"ERROR: professions/{page} is out of date. Run tools/write-professions.py.")
        target.parent.mkdir(parents=True, exist_ok=True)
        target.write_text(text, encoding="utf-8", newline="\n")
        written += 1
    if "--check" not in sys.argv[1:]:
        print(f"professions/: {written} of {len(pages)} files written, the others are up to date")


if __name__ == "__main__":
    main()
