# Tailoring: to test in game

Tests that concern the whole addon are in [the main list](../../TESTING.md), with how to prepare.
Tick a box when it works. If something is wrong, write a line under it or take a screenshot.
"Open" means: click the recipe under Unlearned, with a character that has not learned it.
The addon also shows coordinates after a zone, which are left out here.

- [ ] **TA1 (was F9). Reputation.** Open Cenarion Herb Bag.
      Expect: at the end of the source, "requires Cenarion Circle - Friendly".
- [ ] **TA2. The list.** Open Tailoring with a character that lacks some of its recipes.
      Expect: Unlearned at the bottom of the list, sorted into categories. A learned recipe is not in it.
- [ ] **TA3. Learned automatically.** Look for Linen Cloak.
      Expect: it is not under Unlearned, because it comes with the profession. If it is there, its source says "Learned automatically".
- [ ] **TA4. Trainer.** Open Green Linen Shirt.
      Expect: "Trainer: 2 silver, requires Tailoring 40", the pin leads to the nearest trainer who teaches it.
- [ ] **TA5. Vendor.** Open Felcloth Pants.
      Expect: "Vendor: Lorelae Wintersong, Moonglade, 1 gold 60 silver", the pin leads there.
- [ ] **TA6. Quest.** Open Green Holiday Shirt.
      Expect: "Quest: A Ticking Present, Ironforge, requires Feast of Winter Veil", the pin leads there.
- [ ] **TA7. Drop.** Open Ghostweave Belt.
      Expect: "Drop: Lingering Highborne, Azshara", the pin leads there.
- [ ] **TA8. Object.** Open Stylish Green Shirt.
      Expect: "Found in: Large Battered Chest, Wailing Caverns", the pin leads to the entrance.
- [ ] **TA9. Many creatures.** Open Frostweave Tunic.
      Expect: "Dropped by various creatures: mostly level 52 to 59", without a pin.
- [ ] **TA10. Source not known.** Open Mooncloth Boots.
      Expect: the recipe and its materials as usual, and the source is shown as unknown.
- [ ] **TA11. Event.** Open Green Winter Clothes with a Horde character.
      Expect: "Vendor: Penney Copperpinch, Orgrimmar, 50 silver, requires Feast of Winter Veil" among the sources, with a pin.
- [ ] **TA12. Lunar Festival.** Search for "festival".
      Expect: neither Festival Dress nor Festival Suit under Unlearned.
- [ ] **TA13. Legendary questline.** Open Shroud of Stars.
      Expect: "Quest: Letter of Recommendation: Tailoring, requires the legendary questline", without a pin.
- [ ] **TA14. Quest in a dungeon.** Open Gordok Ogre Suit and click its pin.
      Expect: "Quest: The Gordok Ogre Suit, Dire Maul (North)", the pin leads to the entrance.
- [ ] **TA15. Found on the ground.** Open Felcloth Bag.
      Expect: "Found in: Jandice Barov's room, Scholomance". If you visit the room, check that the pattern is there.
- [ ] **TA16. Hidden.** Search for "green woolen", then for "boots of darkness".
      Expect: neither recipe under Unlearned.
- [ ] **TA17. Merchant's Favor.** Open Golden Sandals with a Horde character.
      Expect: "Vendor: Jim'bek, The Barrens, 90 Merchant's Favor", with the icon of the currency and a pin. With an Alliance character, the cost is the same at Mivin Shadowweave in Redridge Mountains.
- [x] **TA18. Raid drop.** (Tested by the user on 2027-01-01, no errors.) Open Cloak of Earth and Sky.
      Expect: "Drop: Hyjal Summit" and "Drop: The Barrow Deeps", each with a pin at the entrance.
