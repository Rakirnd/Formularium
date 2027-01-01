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
- [ ] **EN7 (was F8). Lokhtos's goods.** Visit Lokhtos Darkbargainer in Blackrock Depths. Write down which of these are for sale,
      also if they are greyed out or ask for a reputation: Transmute Elemental Fire (Alchemy),
      Enchant Weapon - Strength, - Mighty Spirit and - Mighty Intellect, and the two cloaks (Greater Fire Resistance and Greater Nature Resistance).
      What is not for sale will be hidden until Molten Core opens.
- [ ] **EN8 (was F7). Hidden.** Search for "brilliant wizard oil".
      Expect: nothing under Unlearned.
- [ ] **EN9 (was E9). Open raids.** Open Enchant Weapon - Spell Power.
      Expect: "Drop: Hyjal Summit" and "Drop: The Barrow Deeps". The pins go to the entrances, in Mount Hyjal and Winterspring.
- [ ] **EN10 (was F9). Reputation.** Open Enchant Weapon - Strength.
      Expect: at the end of the source, "requires Thorium Brotherhood - Friendly".
- [ ] **EN11. The list.** Open Enchanting with a character that lacks some of its recipes.
      Expect: Unlearned at the bottom of the list, sorted into categories. A learned recipe is not in it.
- [ ] **EN12. Learned automatically.** Look for Enchant Bracer - Minor Deflect.
      Expect: it is not under Unlearned, because it comes with the profession. If it is there, its source says "Learned automatically".
- [ ] **EN13. Trainer.** Open Enchant Chest - Superior Stamina.
      Expect: "Trainer: 48 silver, requires Enchanting 220", the pin leads to the nearest trainer who teaches it.
- [ ] **EN14. Vendor.** Open Enchant Weapon - Mighty Spirit.
      Expect: "Vendor: Lokhtos Darkbargainer, Blackrock Depths, 8 gold, requires Thorium Brotherhood - Honored", the pin leads to the entrance.
- [ ] **EN15. Quest.** Open Enchant Shield - Critical Strike.
      Expect: "Quest: Dust to Dust, Mount Hyjal", the pin leads there.
- [ ] **EN16. Object.** Open Enchant Bracer - Lesser Spirit.
      Expect: "Found in: Solid Chest, Redridge Mountains", the pin leads there.
- [ ] **EN17. Many creatures.** Open Enchant Cloak - Lesser Shadow Resistance.
      Expect: "Dropped by various creatures: mostly level 25 to 30", without a pin.
- [ ] **EN18. Source not known.** Open Wisplight Lantern.
      Expect: the recipe and its materials as usual, and the source is shown as unknown.
