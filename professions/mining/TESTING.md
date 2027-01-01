# Mining: to test in game

Tests that concern the whole addon are in [the main list](../../TESTING.md), with how to prepare.
Tick a box when it works. If something is wrong, write a line under it or take a screenshot.
"Open" means: click the recipe under Unlearned, with a character that has not learned it.
The addon also shows coordinates after a zone, which are left out here.

- [ ] **MI1. The list.** Open Mining with a character that lacks some of its recipes.
      Expect: Unlearned at the bottom of the list, sorted into categories. A learned recipe is not in it.
- [ ] **MI2. Learned automatically.** Look for Smelt Copper.
      Expect: it is not under Unlearned, because it comes with the profession. If it is there, its source says "Learned automatically".
- [ ] **MI3. Trainer.** Open Smelt Mithril.
      Expect: "Trainer: 50 silver, requires Mining 175", the pin leads to the nearest trainer who teaches it.
- [ ] **MI4. Drop.** Open Rock Garden.
      Expect: "Drop: Relic Guardian, Excavation Site: Wetlands", the pin leads to the entrance.
- [x] **MI5. Quest in a dungeon.** (Tested by the user on 2027-01-01, no errors.) Open Smelt Dark Iron and click its pin.
      Expect: "Quest: The Spectral Chalice, Blackrock Depths, requires Mining 230", the pin leads to the entrance.
