# Alchemy: to test in game

Tests that concern the whole addon are in [the main list](../../TESTING.md), with how to prepare.
Tick a box when it works. If something is wrong, write a line under it or take a screenshot.
"Open" means: click the recipe under Unlearned, with a character that has not learned it.
The addon also shows coordinates after a zone, which are left out here.

- [ ] **AL1 (was F7). Hidden.** Search for "mageblood".
      Expect: nothing under Unlearned.
- [ ] **AL2. The list.** Open Alchemy with a character that lacks some of its recipes.
      Expect: Unlearned at the bottom of the list, sorted into categories. A learned recipe is not in it.
- [ ] **AL3. Learned automatically.** Look for Elixir of Minor Force.
      Expect: it is not under Unlearned, because it comes with the profession. If it is there, its source says "Learned automatically".
- [ ] **AL4. Trainer.** Open Elixir of Minor Strength.
      Expect: "Trainer: 50 copper, requires Alchemy 15", the pin leads to the nearest trainer who teaches it.
- [ ] **AL5. Vendor.** Open Transmute: Elemental Fire.
      Expect: "Vendor: Lokhtos Darkbargainer, Blackrock Depths, 12 gold, requires Thorium Brotherhood - Friendly", the pin leads to the entrance.
- [ ] **AL6. Quest.** Open Flask of Natural Aggression.
      Expect: "Quest: A Useful Concoction, Mount Hyjal", the pin leads there.
- [ ] **AL7. Drop.** Open Flask of the Titans.
      Expect: "Drop: General Drakkisath, Upper Blackrock Spire", the pin leads to the entrance.
- [ ] **AL8. Object.** Open Draught of Water Walking.
      Expect: "Found in: Fishing Bobber, Stranglethorn Vale", the pin leads there.
- [ ] **AL9. Zone drop.** Open Elixir of Giant Growth.
      Expect: "Zone Drop: The Barrens", the pin opens the map of the zone.
- [ ] **AL10. Many creatures.** Open Magic Resistance Potion.
      Expect: "Dropped by various creatures: mostly level 40 to 45", without a pin.
- [ ] **AL11. Source not known.** Open Goblin Rocket Fuel.
      Expect: the recipe and its materials as usual, and the source is shown as unknown.
