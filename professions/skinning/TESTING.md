# Skinning: to test in game

Tests that concern the whole addon are in [the main list](../../TESTING.md), with how to prepare.
Tick a box when it works. If something is wrong, write a line under it or take a screenshot.
"Open" means: click the recipe under Unlearned, with a character that has not learned it.
The addon also shows coordinates after a zone, which are left out here.

- [ ] **SK1. The list.** Open Skinning with a character that lacks some of its recipes.
      Expect: under Unlearned, whichever of these it lacks: Camp Chair, Field Guide, Trapper's Workbench.
      It is not known yet whether the game shows a list for Skinning: write down if it does not.
- [ ] **SK2. Trainer.** Open Camp Chair.
      Expect: "Trainer: Killian Hagey, Undercity, 1 silver, requires Skinning 20" (Horde only), the pin leads there.
- [ ] **SK3. Drop.** Open Field Guide.
      Expect: "Drop: Lady Anacondra, Wailing Caverns", the pin leads to the entrance.
