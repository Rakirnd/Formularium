# Blacksmithing: to test in game

Tests that concern the whole addon are in [the main list](../../TESTING.md), with how to prepare.
Tick a box when it works. If something is wrong, write a line under it or take a screenshot.
"Open" means: click the recipe under Unlearned, with a character that has not learned it.
The addon also shows coordinates after a zone, which are left out here.

- [x] **BS1 (was E2). Many creatures.** Open Mithril Plate Shoulders (Blacksmithing).
      Expect: "Dropped by various creatures: mostly level 45 to 56", without a pin.
- [x] **BS2 (was E3). Best dropper.** Open Green Iron Shoulders (Blacksmithing).
      Expect: Dark Iron Agent, Gnomeregan first, with a pin at the entrance. Below it "mostly level 30 to 37".
- [x] **BS3 (was E4). No raid boss.** Open Radiant Belt (Blacksmithing).
      Expect: "mostly level 50 to 58", without Onyxia and without a pin.
- [ ] **BS4 (was D8). With a specialization.** Use a character that has one.
      Expect: the others are gone from the groups, Skills, the count and the search. A Weaponsmith still sees the three Masters.
- [ ] **BS5 (was E7). Hidden.** Search for "dark iron reaver".
      Expect: nothing under Unlearned.
- [ ] **BS6 (was E9). Open raids.** Open Elemental Sharpening Stone.
      Expect: "Drop: Hyjal Summit" and "Drop: The Barrow Deeps". The pins go to the entrances, in Mount Hyjal and Winterspring.
- [ ] **BS7 (was F9). Reputation.** Open Dawnbringer Shoulders.
      Expect: under "Requires:", "Argent Dawn - Revered".
- [ ] **BS8. The list.** Open Blacksmithing with a character that lacks some of its recipes.
      Expect: Unlearned at the bottom of the list, sorted into categories. A learned recipe is not in it.
- [ ] **BS9. Learned automatically.** Look for Rough Copper Vest.
      Expect: it is not under Unlearned, because it comes with the profession. If it is there, its source says "Learned automatically".
- [ ] **BS10. Trainer.** Open Heavy Mithril Breastplate.
      Expect: "Trainer: 1 gold 50 silver, requires Blacksmithing 205", the pin leads to the nearest trainer who teaches it.
- [ ] **BS11. Vendor.** Open Goregasher Stompers.
      Expect: "Vendor: Vargus", and 7 gold 50 silver after the name of the recipe item, and "Cenarion Circle - Honored" under "Requires:", the pin leads there.
- [ ] **BS12. Quest.** Open Barbaric Iron Shoulders.
      Expect: "Quest: On Iron Pauldrons" (Horde only), the pin leads there.
- [ ] **BS13. Source not known.** Open Champion's Legplates.
      Expect: the recipe and its materials as usual, and the source is shown as unknown.
- [ ] **BS14. Made by another profession.** Open Inlaid Mithril Cylinder.
      Expect: "Made with Engineering: Inlaid Mithril Cylinder Plans", without a pin.
- [ ] **BS15. Object.** Open Darkrune Helm.
      Expect: "Found in: Decoded True Believer Clippings", without a pin.
- [x] **BS16. Legendary questline.** (Tested by the user on 2027-01-01, no problem reported.) Open Dark Iron Brazier.
      Expect: "Quest: Letter of Recommendation: Blacksmithing, requires the legendary questline", without a pin.
- [x] **BS17. Galvan.** (Tested by the user on 2027-01-01, no problem reported.) Open Ornate Mithril Helm and click its pin.
      Expect: "Quest: The Mithril Order, Stranglethorn Vale", the pin leads there.
- [ ] **BS18. Hidden old recipes.** Search for "bleakwood".
      Expect: nothing under Unlearned.
- [x] **BS19. Price in items.** (Tested by the user on 2027-01-01, no errors.) Open Justice Leggings.
      Expect: "Vendor: Aisarra Nightmeadow, Mount Hyjal, 8 Malleable Essence of Nature", with the icon of the item and a pin.
