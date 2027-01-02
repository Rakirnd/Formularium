# Formularium 1.6.0: still to test in game

This list holds the tests that concern the whole addon. Those of one profession are in its folder: see [the overview](professions/README.md).
Sections A to C are from 0.5.0, D from 0.6.0, E from 0.7.0 and F from 1.1.0, G is for 1.4.0, H for 1.5.0 and I for 1.6.0. The tests for 1.2.0 and 1.3.0 are in the folders of the professions. Gaps in the numbers are tests that moved to a profession, where the old number is given.

Tick a box when it works. If something is wrong, write a line under it or take a screenshot.
The zone of a named source is in the tooltip of its pin (since 1.4.0; without coordinates since 1.5.0), and a price that is the same at all vendors is next to the recipe item. Ticked tests still show the old text.
Before you start: restart the game once, then `/console scriptErrors 1`.

"Rank" means a row in the Skills group at the top of Unlearned, such as "Artisan Alchemy".
It is only there if the character still lacks that rank.

## Open problem: "blocked an action"

On 2027-01-01 the user clicked a Waylaid Crate, and the game said that Formularium was blocked from an action. After `/reload` it did not come back. The cause is not known. The released 1.2.0 has the same code, so it probably has the problem too. Blizzard's code works with the addon's rows in the profession window, which is the main suspect, but no path from there to the bags was found.

- [ ] **P1. Catch it.** When there is time to reproduce it:
      1. Type `/console taintLog 2`, then `/reload`.
      2. Open a profession, click some unlearned recipes and a pin, and close the window.
      3. Click a Waylaid Crate.
      4. If the message appears, take a screenshot and choose Ignore (Disable turns the addon off). Then type `/reload`, which saves the log.
      5. Write down which profession and crate it was. Claude reads `Logs\taint.log`.
      6. Type `/console taintLog 0`, because logging can slow the game down.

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

The game's own CPU measurement always gives 0 for this addon. CPU is timed in another way: see "Measurements" in `CLAUDE.md`.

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
- [x] **D9. Memory.** (Replaced by H7.) The memory line from C, with the window open and 90 seconds after closing.
- [x] **D10. CPU.** (Replaced by H7.) The CPU line from C, at the same two moments.

## E. Drops and closed raids (0.7.0)

`/reload` is enough if the game was started after the update. Use characters that have not learned the recipe.
Ticked: confirmed by the user on 2027-01-01.

- [x] **E6. In combat.** Click a pin. Expect: only the red "not in combat" message.
- [ ] **E8. Not hidden.** After a search for a hidden recipe, search for another unlearned recipe of the same profession. Expect: it is found as before.

Memory and CPU, with the two lines from C:

- [ ] **E10.** Fill in the table.

| When | Memory (KB) | CPU (ms) |
|---|---|---|
| Window open, on a recipe | | |
| 90 seconds after closing | | |

## F. Ranks and recipe items (1.1.0)

`/reload` is enough.

- [ ] **F10. Level of a rank.** Click a missing rank in the Skills group that needs a level.
      Expect: "level 20" or similar, not "mostly level 20".
- [x] **F11. Binds when picked up (until 1.3.0, now G11).** Open unlearned recipes that bind and others that do not. (The user saw no errors on 2027-01-01.)
      Expect: "Binds when picked up" below the recipe item exactly where the item's own tooltip says so, for example
      at a vendor. Greater Arcane Elixir (Alchemy) has no such line.

## G. Shorter sources, and the section "Requires:" (1.4.0)

- [x] **G1. One quartermaster (1.4.0, now H1).** (Seen in the user's screenshot of 2027-01-02, Horde.) Open Enchant Bracer - Healing Power (Enchanting) with a Horde character.
      Expect: one vendor, Argent Quartermaster Hasana, with the price and without a place. Below it "Requires:" and "Argent Dawn - Revered", inside the window. With an Alliance character, the vendor is Argent Quartermaster Lightspark.
- [x] **G2. Place in the tooltip.** (Tested by the user on 2027-01-02, no errors.) Hover over the pin of that vendor.
      Expect: "Show on map", "Tirisfal Glades" and "83.2, 68.2". A click still opens the map there.
- [x] **G3. Several requirements.** (Tested by the user on 2027-01-02, with Iron Morningstar and Hard Gold Gauntlet.) Open Enchant Bracer - Lesser Healing Power (Enchanting), and one of the centaur recipes with more reagents, such as Hard Gold Gauntlet (Blacksmithing).
      Expect: under "Requires:" two lines, one for Gorhak and one for Molkar. Nothing overlaps or leaves the window.
- [x] **G4. Dungeon.** (Tested by the user on 2027-01-02.) Open a recipe that a boss in a dungeon drops, such as Goblin Rocket Boots (Engineering), and hover over its pin.
      Expect: "Show on map", and below it the dungeon and the zone of its entrance on one line, such as "Gnomeregan, Dun Morogh".
- [ ] **G5. Sources without a name.** Open Cloak of Earth and Sky (Tailoring).
      Expect: still "Drop: Hyjal Summit" and "Drop: The Barrow Deeps".
- [ ] **G6. No requirement.** After a recipe with "Requires:", click Enchant Chest - Major Stamina (Enchanting), and a rank in the Skills group if you have one.
      Expect: no "Requires:" section.
- [ ] **G7. Price next to the recipe item.** Open Elixir of Nature Power (Alchemy).
      Expect: "Recipe: Elixir of Nature Power (285), 180" and an icon, and the vendor without a price.
- [x] **G8. Name of the currency.** (Tested by the user on 2027-01-02, with Justice Leggings.) Hover over that price, and over the one of Justice Leggings (Blacksmithing).
      Expect: a tooltip with "Merchant's Favor" and with "Malleable Essence of Nature", each in the color of its rarity. It goes away with the mouse.
- [x] **G9. Different prices.** (Tested by the user on 2027-01-02, no errors.) Open Greater Frenzy Potion (Alchemy), and hover over both prices.
      Expect: Gorhak 15 and Molkar 60, each with an icon but without the name, no price after the recipe item, and the tooltip "Carved Centaur Totem" at both.
- [x] **G10. Price in gold.** (Tested by the user on 2027-01-02, with an alchemy recipe.) Open Enchant Bracer - Healing Power (Enchanting), and a recipe of a trainer.
      Expect: 6 gold after the formula. The trainer's price stays at the trainer.
- [x] **G11. Can be sold.** (The user said on 2027-01-02 that it looks great.) Restart the game once, because the icons are new files. Open Greater Arcane Elixir (Alchemy), and hover over the icon before the recipe item.
      Expect: a golden gavel, and "Can be bought and sold on the auction house".
- [x] **G12. Cannot be sold.** (The user said on 2027-01-02 that it looks great.) Open Greater Frenzy Potion (Alchemy) and Enchant Bracer - Healing Power (Enchanting), and hover over the icon.
      Expect: a gray gavel with a red slash, and "Cannot be sold on the auction house". The line "Binds when picked up" is gone.
- [ ] **G13. The icons are right.** Compare some recipes with the item's own tooltip, for example in the auction house.
      Expect: the gray gavel exactly where the tooltip says "Binds when picked up".
- [x] **G14. Price on the second row.** (The user said on 2027-01-02 that it looks great.) Open Enchant Bracer - Greater Spellpower (Enchanting), and Iron Morningstar (Blacksmithing).
      Expect: the icon of the price is about as high as the number before it, and does not touch the name above it. At Iron Morningstar, everything still fits in the window.

## H. Several vendors (1.5.0)

- [x] **H1. Two vendors (before H2 put them together).** (Tested by the user on 2027-01-02, with Enchant Bracer - Healing Power.) Open Enchant Bracer - Healing Power (Enchanting) or Powerful Anti-Venom (First Aid).
      Expect: "Vendor: Quartermaster Miranda Breechlock", and the vendor of your faction: Argent Quartermaster Hasana (Horde) or Lightspark (Alliance). Each pin leads to its vendor. The price is shown once, after the recipe item. Everything, with "Requires:", fits in the window.
- [x] **H2. One line for several vendors.** (Tested by the user on 2027-01-02.) Open Enchant Bracer - Healing Power (Enchanting) and hover over the pin.
      Expect: only "Vendor". The tooltip says "Show on map" in gold, then the nearest vendor in white, such as "Argent Quartermaster Hasana, Tirisfal Glades", then the other one in gray. Each of them is on one line.
- [x] **H3. Nearest.** (Tested by the user on 2027-01-02.) Click that pin in Eastern Plaguelands or Western Plaguelands, and again near the vendor of your faction.
      Expect: the pin leads to the vendor who is closer each time.
- [x] **H4. Different prices.** (Tested by the user on 2027-01-02.) Open Greater Frenzy Potion (Alchemy).
      Expect: Gorhak and Molkar as two lines, each with its price.
- [x] **H5. One vendor.** (Tested by the user on 2027-01-02.) Open Hot Smoked Bass (Cooking).
      Expect: "Vendor: Kelsey Yance", as before.
- [x] **H6. Trainers.** (Tested by the user on 2027-01-02.) Hover over the pin of a recipe that trainers teach, and click it.
      Expect: the nearest trainer in white with the zone on one line, the others in gray, and the pin leads to the first.
- [x] **H7. Memory and CPU.** (Tested by the user on 2027-01-02. The readings are in `CLAUDE.md`, under "Measurements".) Open and close the window 10 times, twice, with a large profession, and wait 90 seconds each time.
      Expect: memory does not grow. Opening, searching and clicking cause no noticeable hitch.
- [x] **H8. Same first line.** (Tested by the user on 2027-01-02.) Hover over the pins of Hot Smoked Bass (one vendor), Savory Deviate Delight (a zone) and a boss in a dungeon.
      Expect: the first line of each is "Show on map" in gold, also for trainers and several vendors. No tooltip shows coordinates.
- [x] **H9. Teachers of a specialization.** (Tested by the user on 2027-01-02.) Open The Big One (Engineering) and hover over the pin, then click it.
      Expect: one line, "Trainer". The tooltip names Nixx Sprocketspring, Tanaris and Vazario Linkgrease, The Barrens, nearest first, and the pin leads to the first.

## I. Links to items and currencies (1.6.0)

- [x] **I1. Tooltip of the recipe item.** (Tested by the user on 2027-01-02.) Hover over the name of a recipe item, such as the plans of a Blacksmithing recipe.
      Expect: the game's own tooltip of that item. The gavel before it still has its own short text.
- [x] **I2. Link it.** (Tested by the user on 2027-01-02.) Press Enter to open the chat, then Shift-click the name.
      Expect: the link is in the message. Nothing is sent by itself.
- [x] **I3. Link a currency.** (Tested by the user on 2027-01-02.) The same with a price in a currency, such as Merchant's Favor, and with one in items.
      Expect: the full tooltip on hover, and the link of the currency or item in the message, without the amount.
- [x] **I4. Without a chat.** (Tested by the user on 2027-01-02.) Click the name without Shift, then with Shift while no chat is open.
      Expect: nothing happens, and no error. With the auction house open, its search is filled in instead.
- [x] **I5. Long names.** (Tested by the user on 2027-01-02.) Look at a recipe whose item name takes two lines.
      Expect: hovering and Shift-click work on both lines.
