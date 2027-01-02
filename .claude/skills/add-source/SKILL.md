---
name: add-source
description: Record where a recipe can be obtained (trainer, vendor, drop, quest) in Formularium's knowledge base. Use when the user says where a recipe comes from, or gives a screenshot, note or link about a recipe's source.
---

# Add a recipe source

Run everything from the repository root in Git Bash.

1. **Collect the facts from the user.** Needed: the recipe, the type, the faction (who can use it: Alliance, Horde or Both), and where they saw it. Useful: NPC or creature name and ID, zone, coordinates, price, required reputation or skill.
   - Do **not** fetch Wowhead or WoWDB, by any tool: they do not allow it. If the user sends a link, ask them for the facts on the page.
   - Never fill a gap from memory or by guessing. Leave out what is not known.
   - **Always ask for coordinates** if they are missing: the map pin needs them. If the user does not have them, record the source without.
   - Write the zone exactly as the game's map names it (for example "Arathi Highlands"), because the map ID is looked up by that name in `data/maps.tsv`. `generate-lua.sh` stops if a zone with coordinates is not there.
   - If the faction is not known, use Both and add "faction unknown, assumed Both" to the origin. On Wowhead, a green letter under "React" means friendly to that faction.
   - Screenshots may be read from `D:\Games\World of Warcraft\_forever_\Screenshots`.
2. **Find the recipe ID** by name. If several match, ask.
   ```bash
   grep -i "<name>" data/recipes/*.tsv | cut -f1,2
   ```
3. **Record it.** Leave out unknown options. `--build` is the game build the fact was seen in: ask if it may be old.
   ```bash
   bash tools/add-source.sh --profession first-aid --recipe <id> --type <type> --faction <Alliance|Horde|Both> --origin "<where the user saw it>" --build <build> \
       --name "<npc>" --id <npc id> --zone "<zone>" --x <x> --y <y> --price <copper> --requires "<requirement>"
   ```
   - Types: `trainer`, `vendor`, `drop` (a creature, or a dungeon as the zone), `zone` (many creatures, all in one zone: give only the zone), `world` (many creatures in several zones, no name), `object` (such as a chest), `quest`, `automatic` (known without learning it), `other`.
   - If it is only there during an event, give the event as `--requires`, named as in the game, for example "Feast of Winter Veil".
   - A reputation does not go here, but once per recipe into `data/reputations.tsv`. Fill in the vendor only if vendors ask for different ones.
   - Price is in copper: 1 gold = 10000, 1 silver = 100.
   - Never replace a record that came from the user because another source disagrees. Ask them first. The origin of what they tell you must contain "user": the scripts protect it by that word.
   - `--origin` says how we know, for example "Seen in game by the user" or "Wowhead, looked up by the user". No personal or character names.
   - Add one entry per place. A recipe can have several.
4. **If it is rejected,** nothing was saved. Fix the cause, and ask the user if a fact is missing.
5. **Generate and confirm:**
   ```bash
   bash tools/generate-lua.sh <profession>
   python tools/write-professions.py
   ```
   Repeat to the user what was recorded and what was left empty.

To correct an entry, edit its line in `data/sources/<profession>.tsv` (tab-separated), show the user the change, and generate again. Commit only if the user asks.

**Specializations** (such as Goblin Engineer) are in `data/specialization-sources.tsv`, one line per source, edited by hand. Which recipes need one is in `data/specializations.tsv`: put "user" in the origin, and `fill-gaps.py` keeps the line.

**Ranks** (Journeyman, Expert, Artisan) are in `data/ranks.tsv`, one line per source. Edit it by hand, with "user" in the origin: the scripts then keep every line of that rank.

**Trainers** that teach many recipes are not recorded one by one. To correct where one stands, edit the line in `data/trainers.tsv`. To correct who teaches a recipe, edit the NPC IDs in `data/lessons.tsv`, or add a line. Every ID there must be in `data/trainers.tsv`. The origin must contain "user", so that the scripts keep the line. For a recipe that lacks a source, also record a `trainer` source without a name.
