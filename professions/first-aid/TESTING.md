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
      Expect: "Vendor: Quartermaster Miranda Breechlock", and above or below her "Argent Quartermaster Hasana" with a Horde character, or "Argent Quartermaster Lightspark" with an Alliance character. Each pin leads to its vendor. 10 gold after the name of the recipe item. Under "Requires:", "Argent Dawn - Honored".
- [ ] **FA5. Quest.** Open Powerful Poultice.
      Expect: "Quest: Transmuted Tincture", the pin leads there.
- [ ] **FA6. Drop.** Open Potent Anti-Venom.
      Expect: "Drop: Lost One Muckdweller", the pin leads there.
- [ ] **FA7. Many creatures.** Open Strong Anti-Venom.
      Expect: "Dropped by various creatures: mostly level 25 to 29", without a pin.
