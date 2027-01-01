# Design

## Context

See `proposal.md` for the reason. Today `tools/list-incomplete.py` already works through one profession at a time and then joins the result, so splitting its output is simple. `CHANGELOG.md` is read by version by the release workflow (lines that start with `## `) and by `tools/package.py`. CurseForge gets the same text by hand.

## Goals / Non-Goals

**Goals:** everything about one profession is found from its folder. Every fact is written in one place only.

**Non-Goals:** a folder for data, scripts that work on one profession only (they take about a second for all), and a version number per profession.

## Decisions

**A folder `professions/<slug>/` at the top of the project.** The slugs are those of `data/professions.tsv`. Alternatives: files in `data/`, which would mix hand-written tests with tables; or moving data into the folders too, which would change every script and the addon's own layout for no gain. The overview links to the data instead.

**The main changelog is the source, and the profession's changelog is written from it.** A release needs one text for all professions, for GitHub and CurseForge. Writing both by hand would let them drift apart. Within a version, `### <Profession>` headings mark what belongs where, with the names of `data/professions.tsv`, and `### All professions` comes first. A change that concerns several professions, but not all, is written under each. The script stops at a heading that it does not know, so that a typing mistake cannot lose an entry. Versions without such headings, like 1.0.0, count as "All professions". The profession's file holds its own entries and links to the main one for the rest.

**Tests are written by hand, in one file per profession.** Their number starts with a short code of the profession, for example `EN1` for Enchanting, followed by the old number where there was one: "EN1 (was F1)". Commit messages use the old ones. Open boxes are counted for the overview. A test that uses a profession only as an example, such as the zone drop of Savory Deviate Delight, goes to that profession, because its data is what can break. Every profession gets at least one test of its list and one of each kind of source that it has, with real recipes.

**Specs are named `profession-<slug>`, side by side with the others.** They sort together, and the project has no nested specs so far. They hold only what differs: specializations, how ranks are learned, recipes with a decision of the user. They name no totals, because those change with every data update. The overview has them.

**Shared specs keep their examples.** A scenario that uses Engineering to explain a rule for all stays. Only the rule about enchanting targets moves, because it exists for one profession.

**Moved decisions.** From `CLAUDE.md` to the specs: Goblin Rocket Boots and Goblin Mining Helmet, Inlaid Mithril Cylinder Plans, Basic Campfire, the books and quests of ranks, the two Faction Banners, and the recipes that are obtainable according to the user. How we know a fact stays in the data, in its origin.

**The script gets a new name,** `write-professions.py`, because it writes more than incomplete records.

## Risks / Trade-offs

- [More files: 49 in `professions/` and 13 specs] → All have the same structure, and the overview links to them.
- [Links from outside to `data/INCOMPLETE.md` break] → The lists have been public for one day. The README and the contributing guide get new links.
- [Tests or entries get lost in the move] → The number of tests, and of ticked ones, is compared before and after. So are the entries of the two old lists.
- [A decision is changed by mistake while it is moved] → The user reviews the specs in this proposal. Nothing in `data/` is changed by the move.

## Migration Plan

One commit. The old files are removed in the same commit in which the new ones appear. Undoing the commit restores everything.
