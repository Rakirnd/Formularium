# Formularium 1.1.0: still to test in game

Sections A to C are from 0.5.0, D from 0.6.0 and E from 0.7.0. 1.0.0 changes no code: it is 0.7.0, prepared for CurseForge. F is from 1.1.0. Open boxes in the older sections still count.

Tick a box when it works. If something is wrong, write a line under it or take a screenshot.
Before you start: restart the game once, then `/console scriptErrors 1`.

"Rank" means a row in the Skills group at the top of Unlearned, such as "Artisan Alchemy".
It is only there if the character still lacks that rank.

## A. Could not be tested yet

- [ ] **A1. Loot with a rank open.** Click a rank, leave the window open and loot something.
      Expect: the rank stays open and highlighted.
- [x] **A2. Search.** With a rank missing, type "artisan" or "expert" in the search box.
      Expect: the missing rank is found. Clearing the search brings the full list back.
- [ ] **A3. Learn a rank with the window open.** Do this when you next can, at a trainer, with a book or by quest.
      Expect: its row goes away, and no empty view stays behind.

## B. Ticked: confirmed by the user on 2026-12-31. The rest is still open

B6 to B9 are hard to test on purpose: tick them when you happen to be in that place.

Ranks:

- [x] **B1. Open a rank.** Expect: name, maximum skill, requirements and source. The Create button is gone and the rank is highlighted.
- [x] **B2. Craft afterwards (most important).** Click a rank, then a learned recipe, and craft it.
      Expect: the recipe looks normal, Create is back and crafting works, with no error.
- [x] **B3. Switch around.** Go between ranks, unlearned recipes and another profession.
      Expect: never two views on top of each other, and only one highlighted row.
- [x] **B4. Book rank.** Expert in Cooking, First Aid or Fishing, if one is missing.
      Expect: an icon with the book's tooltip, the name, and the source with a pin.
- [x] **B5. No ranks missing.** Open a profession that already has Artisan (maximum skill 300).
      Expect: no Skills group.

Trainer pins (on a rank or a recipe with a "Trainer" source; hover the pin, then click it):

- [ ] **B6. In a city.** Expect: the nearest trainer is first in the tooltip, and the pin goes there.
- [ ] **B7. In the wild, far from B6.** Expect: a different trainer comes first if another one is nearer.
- [ ] **B8. On the other continent.** Expect: trainers on the continent you are on come first.
- [ ] **B9. In a dungeon.** Expect: no error. The order may not be by distance, because the game gives no position there.
- [x] **B10. In combat.** Click a pin. Expect: the red "not in combat" message, no map and no Lua error.

## C. Memory and CPU

First readings, 2026-12-31 14:02: 999, 2877, 2901 and 2901 KB, with CPU 0 every time.
They were made without a forced clean-up, so the memory numbers include garbage and must be read again.

Use this line for memory (it cleans up first; a short freeze is normal):

    /run collectgarbage() UpdateAddOnMemoryUsage() print(GetAddOnMemoryUsage("Formularium"))

And this one for CPU:

    /run print(C_AddOnProfiler.GetAddOnMetric("Formularium", Enum.AddOnProfilerMetric.RecentAverageTime))

| When | Memory (KB) | CPU (ms) |
|---|---|---|
| After `/reload`, window not opened | 290.85 | |
| Window open, on a rank | 1424.92 | |
| 90 seconds after closing | 385.43 | |
| Opened 10 times, no wait | 1794.56 | |
| 90 seconds later | 714.19 | |
| Opened about 15 more times, no wait | 1795.06 | |
| 90 seconds later | 714.19 | |

Done: no growth. CPU was 0 in the first readings above.

## D. Specializations (0.6.0)

Restart the game first: there is a new file. Use a character without a specialization, unless a step says otherwise.

- [x] **D1. Groups.** Open Blacksmithing, Leatherworking or Engineering and scroll to Unlearned.
      Expect: after Skills, one group per specialization with its recipes. They are not in the normal categories too.
      Goblin Rocket Boots and Goblin Mining Helmet stay in their normal category.
- [x] **D2. Skills.** Expect: after the missing ranks, the specializations of the profession. Click a few.
      Expect: name, icon, level (for the Masters: "Requires Weaponsmith"), the source for your faction, and no Create button.
- [x] **D3. Pins.** Click the pin of a specialization. Expect: the map opens with the pin at that place.
- [x] **D4. Switch around.** Go between a specialization, a rank and a recipe. Expect: never two views at once, one highlighted row.
- [x] **D5. Collapse.** Collapse a specialization group, then close and reopen the window. Expect: it stays collapsed.
- [x] **D6. Search.** Type "smith" in Blacksmithing or "tribal" in Leatherworking. Expect: the specializations are found.
- [x] **D7. Other profession.** Open Alchemy or Cooking. Expect: everything as before.
- [ ] **D8. With a specialization** (another character, or later).
      Expect: the others are gone from the groups, Skills, the count and the search. A Weaponsmith still sees the three Masters.
- [ ] **D9. Memory.** The memory line from C, with the window open and 90 seconds after closing.
- [ ] **D10. CPU.** The CPU line from C, at the same two moments.

## E. Drops and closed raids (0.7.0)

`/reload` is enough if the game was started after the update. Use characters that have not learned the recipe.
Ticked: confirmed by the user on 2027-01-01.

Drops:

- [x] **E1. Zone drop.** Open Savory Deviate Delight (Cooking) and click its pin.
      Expect: "Zone Drop: The Barrens". The map of The Barrens opens, and a pin set earlier stays where it was.
- [x] **E2. Many creatures.** Open Mithril Plate Shoulders (Blacksmithing).
      Expect: "Dropped by various creatures: mostly level 45 to 56", without a pin.
- [x] **E3. Best dropper.** Open Green Iron Shoulders (Blacksmithing).
      Expect: Dark Iron Agent, Gnomeregan first, with a pin at the entrance. Below it "mostly level 30 to 37".
- [x] **E4. No raid boss.** Open Radiant Belt (Blacksmithing).
      Expect: "mostly level 50 to 58", without Onyxia and without a pin.
- [x] **E5. Quest.** Open Smoked Desert Dumplings (Cooking) and click its pin.
      Expect: the quest Sharing the Knowledge, and a pin at Calandrath in Silithus.
- [x] **E6. In combat.** Click a pin. Expect: only the red "not in combat" message.

Closed raids:

- [ ] **E7. Hidden.** Search for "corehound" in Leatherworking, or "dark iron reaver" in Blacksmithing.
      Expect: nothing under Unlearned.
- [ ] **E8. Not hidden.** Search for another unlearned recipe of the same profession. Expect: it is found as before.
- [ ] **E9. Open raids.** Open Elemental Sharpening Stone (Blacksmithing) or Enchant Weapon - Spell Power (Enchanting).
      Expect: "Drop: Hyjal Summit" and "Drop: The Barrow Deeps". The pins go to the entrances, in Mount Hyjal and Winterspring.

Memory and CPU, with the two lines from C:

- [ ] **E10.** Fill in the table.

| When | Memory (KB) | CPU (ms) |
|---|---|---|
| Window open, on a recipe | | |
| 90 seconds after closing | | |

## F. Enchanting (1.1.0)

`/reload` is enough.

- [ ] **F1. Unlearned.** Open an unlearned enchant.
      Expect: no "Optional Target: Select Item to Enchant". Source is right below the materials.
- [ ] **F2. After a refresh.** Keep it open and get or move an item in your bags, or wait a few seconds.
      Expect: the part does not come back.
- [ ] **F3. Learned.** Open a learned enchant, then an unlearned one, then the learned one again.
      Expect: the learned one still has "Optional Target", and you can choose an item and enchant it, without an error.
- [ ] **F4. Ahn'Qiraj.** Search for "shadow power" in Enchanting.
      Expect: Enchant Gloves - Shadow Power is not found.
- [ ] **F5. Healing Power.** Open Enchant Weapon - Healing Power.
      Expect: "Drop: Hyjal Summit" and "Drop: The Barrow Deeps", each with a pin at the entrance.
- [x] **F6. Kania's goods.** Visit Kania in Silithus (52.0, 39.7).
      Result: all five recipes in question are for sale, so they stay visible.
- [ ] **F7. Rin'wosho.** Search for "mageblood" in Alchemy, or "brilliant wizard oil" in Enchanting.
      Expect: nothing under Unlearned.
- [ ] **F8. Lokhtos's goods.** Visit Lokhtos Darkbargainer in Blackrock Depths. Write down which of these are for sale,
      also if they are greyed out or ask for a reputation: Transmute Elemental Fire (Alchemy),
      Enchant Weapon - Strength, - Mighty Spirit and - Mighty Intellect, and the two cloaks from F6.
      What is not for sale will be hidden until Molten Core opens.
- [ ] **F9. Reputation.** Open Enchant Weapon - Strength (Enchanting), Cenarion Herb Bag (Tailoring)
      or Dawnbringer Shoulders (Blacksmithing).
      Expect: at the end of the source, "requires Thorium Brotherhood - Friendly", "requires Cenarion Circle - Friendly"
      or "requires Argent Dawn - Revered".
- [ ] **F10. Level of a rank.** Click a missing rank in the Skills group that needs a level.
      Expect: "level 20" or similar, not "mostly level 20".
- [x] **F11. Binds when picked up.** Open unlearned recipes that bind and others that do not. (The user saw no errors on 2027-01-01.)
      Expect: "Binds when picked up" below the recipe item exactly where the item's own tooltip says so, for example
      at a vendor. Greater Arcane Elixir (Alchemy) has no such line.
