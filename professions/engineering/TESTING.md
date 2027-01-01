# Engineering: to test in game

Tests that concern the whole addon are in [the main list](../../TESTING.md), with how to prepare.
Tick a box when it works. If something is wrong, write a line under it or take a screenshot.
"Open" means: click the recipe under Unlearned, with a character that has not learned it.
The addon also shows coordinates after a zone, which are left out here.

- [ ] **EG1 (was D8). With a specialization.** Use a character that has one.
      Expect: the others are gone from the groups, Skills, the count and the search.
- [ ] **EG2. The list.** Open Engineering with a character that lacks some of its recipes.
      Expect: Unlearned at the bottom of the list, sorted into categories. A learned recipe is not in it.
- [ ] **EG3. Learned automatically.** Look for Rough Blasting Powder.
      Expect: it is not under Unlearned, because it comes with the profession. If it is there, its source says "Learned automatically".
- [ ] **EG4. Trainer.** Open Hi-Explosive Bomb.
      Expect: "Trainer: 24 silver, requires Engineering 235", the pin leads to the nearest trainer who teaches it.
- [ ] **EG5. Vendor.** Open Mithril Mechanical Dragonling.
      Expect: "Vendor: Ruppo Zipcoil, The Hinterlands, 40 silver", the pin leads there.
- [ ] **EG6. Quest.** Open Flash Bomb.
      Expect: "Quest: Flash Bomb Recipe, Badlands", the pin leads there.
- [ ] **EG7. Drop.** Open Hyper-Radiant Flame Reflector.
      Expect: "Drop: Solakar Flamewreath, Upper Blackrock Spire", the pin leads to the entrance.
- [ ] **EG8. Object.** Open Major Recombobulator.
      Expect: "Found in: Gordok Tribute, Dire Maul (North)", the pin leads to the entrance.
- [ ] **EG9. Many creatures.** Open Parachute Cloak.
      Expect: "Dropped by various creatures: mostly level 41 to 44", without a pin.
- [ ] **EG10. Source not known.** Open Goblin Mortar.
      Expect: the recipe and its materials as usual, and the source is shown as unknown.
- [ ] **EG11. Hidden gadgets.** Search for "goblin radio".
      Expect: nothing under Unlearned.
- [ ] **EG12. Field Repair Bot 74A.** Open it and click its pin.
      Expect: "Found in: Schematic: Field Repair Bot 74A, Blackrock Depths", the pin leads to the entrance.
- [ ] **EG13. Transporters.** Open Ultrasafe Transporter - Gadgetzan, then Dimensional Ripper - Everlook.
      Expect: "Trainer: Jhordy Lapforge, Tanaris" with a pin, then "Trainer: Zap Farflayer, Winterspring" without one.
- [x] **EG14. Lunar Festival.** (No errors, the user, 2027-01-01.) Search for "rocket cluster".
      Expect: nothing under Unlearned.
- [ ] **EG15. Reward of the Yeti quest.** Look at "A Yeti of Your Own" from Umi Rumplesnicker in Everlook.
      Expect: it teaches Tranquil Mechanical Yeti.
- [ ] **EG16. Legendary questline.** Open Moongazer's Lens.
      Expect: "Quest: Letter of Recommendation: Engineering, requires the legendary questline", without a pin.
- [ ] **EG17. Hidden.** Search for "army knife", then for "loot-a-rang".
      Expect: nothing under Unlearned.
