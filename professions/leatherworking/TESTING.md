# Leatherworking: to test in game

Tests that concern the whole addon are in [the main list](../../TESTING.md), with how to prepare.
Tick a box when it works. If something is wrong, write a line under it or take a screenshot.
"Open" means: click the recipe under Unlearned, with a character that has not learned it.
The addon also shows coordinates after a zone, which are left out here.

- [ ] **LW1 (was D8). With a specialization.** Use a character that has one.
      Expect: the others are gone from the groups, Skills, the count and the search.
- [ ] **LW2 (was E7). Hidden.** Search for "corehound".
      Expect: nothing under Unlearned.
- [ ] **LW3. The list.** Open Leatherworking with a character that lacks some of its recipes.
      Expect: Unlearned at the bottom of the list, sorted into categories. A learned recipe is not in it.
- [ ] **LW4. Learned automatically.** Look for Handstitched Leather Vest.
      Expect: it is not under Unlearned, because it comes with the profession. If it is there, its source says "Learned automatically".
- [ ] **LW5. Trainer.** Open Heavy Armor Kit.
      Expect: "Trainer: 7 silver 50 copper, requires Leatherworking 125", the pin leads to the nearest trainer who teaches it.
- [ ] **LW6. Vendor.** Open Grimstitch Pants.
      Expect: "Vendor: Aisarra Nightmeadow, Mount Hyjal", the pin leads there.
- [ ] **LW7. Quest.** Open Moonglow Vest.
      Expect: "Quest: Moonglow Vest, Darnassus" (Alliance only), the pin leads there.
- [ ] **LW8. Drop.** Open Nightscape Cloak.
      Expect: "Drop: Bristleback Nomad, Shen'dralas", the pin leads there.
- [ ] **LW9. Object.** Open Dark Leather Shoulders.
      Expect: "Found in: Large Iron Bound Chest, Shadowfang Keep" and "Found in: Large Solid Chest, Scarlet Monastery", each pin leads to the entrance.
- [ ] **LW10. Many creatures.** Open Mender's Mail Boots.
      Expect: "Dropped by various creatures: mostly level 40 to 45", without a pin.
- [ ] **LW11. Hidden.** Search for "onyxia scale breastplate".
      Expect: nothing under Unlearned.
- [ ] **LW12. Event.** Open Winter Boots with a Horde character.
      Expect: "Vendor: Penney Copperpinch, Orgrimmar, 50 silver, requires Feast of Winter Veil" among the sources, with a pin.
- [ ] **LW13. Legendary questline.** Open Drums of Glory.
      Expect: "Quest: Letter of Recommendation: Leatherworking, requires the legendary questline", without a pin.
- [ ] **LW14. Quest in a dungeon.** Open Gordok Ogre Suit and click its pin.
      Expect: "Quest: The Gordok Ogre Suit, Dire Maul (North)", the pin leads to the entrance.
- [ ] **LW15. Hidden until Blackwing Lair opens.** Search for "onyxia scale cloak".
      Expect: nothing under Unlearned.
