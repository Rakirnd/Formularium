# Cooking: to test in game

Tests that concern the whole addon are in [the main list](../../TESTING.md), with how to prepare.
Tick a box when it works. If something is wrong, write a line under it or take a screenshot.
"Open" means: click the recipe under Unlearned, with a character that has not learned it.
The addon also shows coordinates after a zone, which are left out here.

- [x] **CO1 (was E1). Zone drop.** Open Savory Deviate Delight (Cooking) and click its pin.
      Expect: "Zone Drop: The Barrens". The map of The Barrens opens, and a pin set earlier stays where it was.
- [x] **CO2 (was E5). Quest.** Open Smoked Desert Dumplings (Cooking) and click its pin.
      Expect: the quest Sharing the Knowledge, and a pin at Calandrath in Silithus.
- [ ] **CO3. The list.** Open Cooking with a character that lacks some of its recipes.
      Expect: Unlearned at the bottom of the list, sorted into categories. A learned recipe is not in it.
- [ ] **CO4. Learned automatically.** Look for Roasted Boar Meat.
      Expect: it is not under Unlearned, because it comes with the profession. If it is there, its source says "Learned automatically".
- [ ] **CO5. Trainer.** Open Dry Pork Ribs.
      Expect: "Trainer: 1 silver 50 copper, requires Cooking 80", the pin leads to the nearest trainer who teaches it.
- [ ] **CO6. Vendor.** Open Hot Smoked Bass.
      Expect: "Vendor: Kelsey Yance", and 1 gold 60 silver after the name of the recipe item, the pin leads there.
- [ ] **CO7. Drop.** Open Peace Tea.
      Expect: "Drop: Frostmane Seer", the pin leads there.
- [x] **CO8. Object.** (Tested by the user on 2027-01-02.) Open Plated Armorfish.
      Expect: "Found in: Wagon at Ariden's Camp", the pin leads there, in Deadwind Pass.
- [ ] **CO9. Many creatures.** Open Prehistoric Pulled Raptor.
      Expect: "Dropped by various creatures: mostly level 59 to 61", without a pin.
- [ ] **CO10. Source not known.** Open Spinefin Halibut.
      Expect: the recipe and its materials as usual, and the source is shown as unknown.
- [x] **CO11. Event.** (No errors, the user, 2027-01-01.) Open Egg Nog with a Horde character.
      Expect: "Vendor: Penney Copperpinch, Orgrimmar, 2 silver 40 copper, requires Feast of Winter Veil" among the sources, with a pin.
- [x] **CO12. Thistle Tea.** (Tested by the user on 2027-01-02.) Open Thistle Tea.
      Expect: one recipe item, with the gray gavel. "Requires:" and "Rogue" below the sources.
- [x] **CO13. Dragonbreath Chili.** (Tested by the user on 2027-01-02.) Open Dragonbreath Chili.
      Expect: only "Drop: Searing Hatchling", without vendors and without a price.
