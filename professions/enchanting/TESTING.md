# Enchanting: to test in game

Tests that concern the whole addon are in [the main list](../../TESTING.md), with how to prepare.
Tick a box when it works. If something is wrong, write a line under it or take a screenshot.
"Open" means: click the recipe under Unlearned, with a character that has not learned it.
The addon also shows coordinates after a zone, which are left out here.

- [ ] **EN1 (was F1). Unlearned.** Open an unlearned enchant.
      Expect: no "Optional Target: Select Item to Enchant". Source is right below the materials.
- [ ] **EN2 (was F2). After a refresh.** Keep it open and get or move an item in your bags, or wait a few seconds.
      Expect: the part does not come back.
- [ ] **EN3 (was F3). Learned.** Open a learned enchant, then an unlearned one, then the learned one again.
      Expect: the learned one still has "Optional Target", and you can choose an item and enchant it, without an error.
- [ ] **EN4 (was F4). Ahn'Qiraj.** Search for "shadow power" in Enchanting.
      Expect: Enchant Gloves - Shadow Power is not found.
- [ ] **EN5 (was F5). Healing Power.** Open Enchant Weapon - Healing Power.
      Expect: "Drop: Hyjal Summit" and "Drop: The Barrow Deeps", each with a pin at the entrance.
- [x] **EN6 (was F6). Kania's goods.** Visit Kania in Silithus (52.0, 39.7).
      Result: all five recipes in question are for sale, so they stay visible.
- [x] **EN7 (was F8). Lokhtos's goods.** Visit Lokhtos Darkbargainer in Blackrock Depths.
      Result (2027-01-01): he does not seem to be in the game yet, so what only he sells is hidden until Molten Core opens.
- [ ] **EN8 (was F7). Hidden.** Search for "brilliant wizard oil".
      Expect: nothing under Unlearned.
- [ ] **EN9 (was E9). Open raids.** Open Enchant Weapon - Spell Power.
      Expect: "Drop: Hyjal Summit" and "Drop: The Barrow Deeps". The pins go to the entrances, in Mount Hyjal and Winterspring.
- [ ] **EN10 (was F9). Reputation.** Open Enchant Cloak - Greater Fire Resistance.
      Expect: under "Requires:", "Cenarion Circle - Friendly".
- [ ] **EN11. The list.** Open Enchanting with a character that lacks some of its recipes.
      Expect: Unlearned at the bottom of the list, sorted into categories. A learned recipe is not in it.
- [ ] **EN12. Learned automatically.** Look for Enchant Bracer - Minor Deflect.
      Expect: it is not under Unlearned, because it comes with the profession. If it is there, its source says "Learned automatically".
- [ ] **EN13. Trainer.** Open Enchant Chest - Superior Stamina.
      Expect: "Trainer: 48 silver, requires Enchanting 220", the pin leads to the nearest trainer who teaches it.
- [ ] **EN14. Vendor.** Open Enchant Weapon - Agility.
      Expect: "Vendor: Meilosh", and 3 gold after the name of the recipe item, and "Timbermaw Hold - Honored" under "Requires:", the pin leads there.
- [ ] **EN15. Quest.** Open Enchant Shield - Critical Strike.
      Expect: "Quest: Dust to Dust", the pin leads there.
- [ ] **EN16. Object.** Open Enchant Bracer - Lesser Spirit.
      Expect: "Found in: Solid Chest", the pin leads there.
- [ ] **EN17. Many creatures.** Open Enchant Cloak - Lesser Shadow Resistance.
      Expect: "Dropped by various creatures: mostly level 25 to 30", without a pin.
- [ ] **EN18. Legendary questline.** Open Wisplight Lantern.
      Expect: "Quest: Letter of Recommendation: Enchanting, requires the legendary questline", without a pin.
- [ ] **EN19. Hidden until Molten Core opens.** Search for "mighty spirit".
      Expect: Enchant Weapon - Mighty Spirit is not found.
- [x] **EN20. Crusader.** (Tested by the user on 2027-01-02, no errors.) Open Enchant Weapon - Crusader.
      Expect: "Drop: Scarlet Spellbinder, Western Plaguelands" with a pin, and no Scarlet Archmage.
- [x] **EN21. Major Stamina.** (Tested by the user on 2027-01-02, no errors.) Open Enchant Chest - Major Stamina.
      Expect: "Drop: Blackrock Sorcerer, Burning Steppes" with a pin, and no vendor.
- [x] **EN22. Greater Stats.** (Tested by the user on 2027-01-02, no errors.) Open Enchant Chest - Greater Stats.
      Expect: "Drop: Various endgame dungeons", without a pin.
