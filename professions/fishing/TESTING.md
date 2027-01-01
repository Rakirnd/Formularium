# Fishing: to test in game

Tests that concern the whole addon are in [the main list](../../TESTING.md), with how to prepare.
Tick a box when it works. If something is wrong, write a line under it or take a screenshot.
"Open" means: click the recipe under Unlearned, with a character that has not learned it.
The addon also shows coordinates after a zone, which are left out here.

- [ ] **FI1. The list.** Open Fishing with a character that lacks some of its recipes.
      Expect: under Unlearned, whichever of these it lacks: Fish Bowl, Fishing Hut, Fishing Rack.
- [ ] **FI2. Trainer.** Open Fish Bowl.
      Expect: "Trainer: Lumak, Orgrimmar, 90 copper, requires Fishing 20" (Horde only), the pin leads there.
- [ ] **FI3. Drop.** Open Fishing Rack.
      Expect: "Drop: Gelihast, Blackfathom Deeps", the pin leads to the entrance.
