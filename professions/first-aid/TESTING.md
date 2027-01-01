# First Aid: to test in game

Tests that concern the whole addon are in [the main list](../../TESTING.md), with how to prepare.
Tick a box when it works. If something is wrong, write a line under it or take a screenshot.
"Open" means: click the recipe under Unlearned, with a character that has not learned it.
The addon also shows coordinates after a zone, which are left out here.

- [ ] **FA1. The list.** Open First Aid with a character that lacks some of its recipes.
      Expect: Unlearned at the bottom of the list, sorted into categories. A learned recipe is not in it.
- [ ] **FA2. Learned automatically.** Look for Linen Bandage.
      Expect: it is not under Unlearned, because it comes with the profession. If it is there, its source says "Learned automatically".
- [ ] **FA3. Trainer.** Open Lesser Healing Potion.
      Expect: "Trainer: 1 silver 50 copper, requires First Aid 55", the pin leads to the nearest trainer who teaches it.
- [ ] **FA4. Vendor.** Open Powerful Anti-Venom.
      Expect: "Vendor: Argent Quartermaster Hasana, Tirisfal Glades, 10 gold, requires Argent Dawn - Honored" and "Vendor: Argent Quartermaster Lightspark, Western Plaguelands, 10 gold, requires Argent Dawn - Honored" and "Vendor: Quartermaster Miranda Breechlock, Eastern Plaguelands, 10 gold, requires Argent Dawn - Honored", each pin leads there.
- [ ] **FA5. Quest.** Open Powerful Poultice.
      Expect: "Quest: Transmuted Tincture, Azshara", the pin leads there.
- [ ] **FA6. Drop.** Open Potent Anti-Venom.
      Expect: "Drop: Lost One Muckdweller, Swamp of Sorrows", the pin leads there.
- [ ] **FA7. Many creatures.** Open Strong Anti-Venom.
      Expect: "Dropped by various creatures: mostly level 25 to 29", without a pin.
