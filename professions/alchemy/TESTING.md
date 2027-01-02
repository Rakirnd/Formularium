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
- [ ] **AL5. Vendor.** Open Transmute: Water to Air.
      Expect: "Vendor: Magnus Frostwake", and 1 gold 50 silver after the name of the recipe item, the pin leads there.
- [ ] **AL6. Quest.** Open Flask of Natural Aggression.
      Expect: "Quest: A Useful Concoction", the pin leads there.
- [ ] **AL7. Drop.** Open Flask of the Titans.
      Expect: "Drop: General Drakkisath", the pin leads to the entrance.
- [ ] **AL8. Object.** Open Draught of Water Walking.
      Expect: "Found in: Fishing Bobber", the pin leads there.
- [ ] **AL9. Zone drop.** Open Elixir of Giant Growth.
      Expect: "Zone Drop: The Barrens", the pin opens the map of the zone.
- [ ] **AL10. Many creatures.** Open Magic Resistance Potion.
      Expect: "Dropped by various creatures: mostly level 40 to 45", without a pin.
- [ ] **AL11. Hidden.** Search for "holy protection", then for "scale of onyxia".
      Expect: neither Greater Holy Protection Potion nor Refined Scale of Onyxia under Unlearned.
- [ ] **AL12. Hidden until Molten Core opens.** Search for "elemental fire".
      Expect: Transmute: Elemental Fire is not found.
- [ ] **AL13. Made by another profession.** Open Goblin Rocket Fuel.
      Expect: "Made with Engineering: Goblin Rocket Fuel Recipe", without a pin.
- [ ] **AL14. Legendary questline.** Open Blessed Moonwell Water.
      Expect: "Quest: Letter of Recommendation: Alchemy, requires the legendary questline", without a pin.
- [x] **AL15. Trainer with a name.** (Tested by the user on 2027-01-01, no problem reported.) Open Discolored Healing Potion and click its pin.
      Expect: "Trainer: Apothecary Renferrel, Silverpine Forest" (Horde) or "Trainer: Odd Child, Westfall" (Alliance), the pin leads there.
- [x] **AL16. Quest per faction.** (Tested by the user on 2027-01-01, no problem reported.) Open Greater Mender's Potion and click its pin.
      Expect: "Quest: Badlands Reagent Run", in Badlands (Horde) or Loch Modan (Alliance), the pin leads there.
- [x] **AL17. Merchant's Favor.** (Tested by the user on 2027-01-01, no errors.) Open Elixir of Lesser Spirit with a Horde character.
      Expect: "Vendor: Apothecary Durelle, The Barrens, 45 Merchant's Favor", with the icon of the currency and a pin. With an Alliance character, the cost is the same at Nina Surefire in Redridge Mountains.
- [x] **AL18. Cost and reputation.** (Tested by the user on 2027-01-02, no errors.) Open Greater Frenzy Potion.
      Expect: "Vendor: Gorhak, Desolace, 15 Carved Centaur Totem, requires Magram Clan Centaur - Honored", and "Vendor: Molkar, Desolace, 60 Carved Centaur Totem, requires Gelkis Clan Centaur - Exalted", each with a pin. Since 1.4.0, the reputations are in a section "Requires:": see G1 and G2 in [the main list](../../TESTING.md).
- [x] **AL19. Cost in beads.** (Tested by the user on 2027-01-02, no errors.) Open Alchemist's Stone.
      Expect: "Vendor: Dala Fairmaw, Mount Hyjal, 10 Deadwood Tribal Beads, requires Barkskin Burrow - Exalted", with a pin.
