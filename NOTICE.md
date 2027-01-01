# Notice

Formularium, Copyright (C) 2026 Yearberry

This program is free software: you can redistribute it and/or modify it under the terms of the GNU General Public License as published by the Free Software Foundation, either version 3 of the License, or (at your option) any later version. It comes without any warranty. The full text is in `LICENSE`.

The license covers this project's own code and data. World of Warcraft, its names and its game content belong to Blizzard Entertainment, Inc. This project is not affiliated with or endorsed by Blizzard Entertainment.

## Data from others

### Game tables

Recipes, reagents, skill levels and names come from the game's own tables, read through [wago.tools](https://wago.tools).

### Danpiel's Forever Data

Some recipe sources (trainers, vendors, drops, chests and quests) come from [Danpiel's Forever Data](https://github.com/Danpiel/foreverdata), made by [LibForeverProfessions](https://github.com/Danpiel/LibForeverProfessions). In the data files, their origin says "Danpiel's Forever Data". Changed here: only some sources were taken, after review by this project's author, with factions, zone names and requirements added, and drop chances left out.

Its authors ask for this credit:

> Data: Danpiel's LibForeverLoot, LibForeverFactions, LibForeverProfessions and LibForeverQuests (MIT), built from World of Warcraft: Forever's game data (names and game content (c) Blizzard Entertainment), EG Link data by Efficient Games (https://efficient.games, CC BY 4.0, changed: combined, filtered, rounded) and AllTheThings (MIT).

- **EG Link** output for WoW Forever, by [Efficient Games](https://efficient.games): [source](https://github.com/JIVESCORP/eg-link-output-wowf), licensed under [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/).
- **AllTheThings**: [source](https://github.com/ATTWoWAddon/AllTheThings), MIT license.
- **Chain Reaction**, a guild whose players recorded what they saw in game: [website](https://cr.danpiel.net), MIT license.
- Dungeon drops may also build on **AtlasLoot Forever** by Sliccer, which Danpiel's project credits for facts about which creature drops what.

### Dungeon Journal

Which of the two raids drop 28 recipes was checked in [Dungeon Journal](https://www.curseforge.com/wow/addons/dungeonjournal) 4.0.3 by Exehn, as shown in the game. In the data files, their origin says "Dungeon Journal". None of its files or texts were copied. It names its own sources in its `SOURCES.txt`.

### Wowhead

The costs and reputations of the recipes that Gorhak, Molkar and Dala Fairmaw sell were looked up by hand on [Wowhead](https://www.wowhead.com). In the data files, their origin says "Wowhead".

### ForeverDB

Recipe sources, prices and places that were missing, the entrances of WoW Forever's new dungeons and a few others, the list of trainers and which recipes they teach, the ranks of the professions and who teaches them, some of the recipes that need a specialization, the quests and places of the specializations, the levels of creatures that drop a recipe, and the factions of many vendors come from [ForeverDB](https://github.com/foreverfraddons/forever-db), licensed under the GNU General Public License, version 3. In the data files, their origin says "ForeverDB". Changed here: only what we lacked was taken, many creatures that drop the same recipe were combined into one entry, one place was chosen for each creature, levels were reduced to the range of the middle half, and drop chances were only used to choose which creatures to name.

ForeverDB itself is built from the work of many others, who deserve the credit for it:

- [QuestieDB](https://github.com/Questie/QuestieDB) by the Questie team, GPL version 3.
- [VMaNGOS](https://github.com/vmangos/core), GPL version 2 or later, and [cMaNGOS classic-db](https://github.com/cmangos/classic-db), GPL version 3.
- [AllTheThings](https://github.com/ATTWoWAddon/AllTheThings), MIT license, Copyright (c) 2026 AllTheThings WoW Addon.
- [pfQuest](https://github.com/shagu/pfQuest), MIT license, Copyright (c) 2017-2021 Eric Mauser (Shagu).
- [LegacyForever](https://github.com/cjber/legacy-forever) and [Shortest Path Forever](https://github.com/cjber/shortest-path-forever) by cjber, GPL version 3 or later.
- Drop Tables contributors, https://github.com/valcheffnet/DropTables, data under [CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0/), changed by ForeverDB and here. It includes counts from Blackthornes Farmer (MIT license, Copyright (c) 2026 Blackthornes), data from [Efficient Games](https://efficient.games) (CC BY 4.0) and data from [Everloot](https://everloot.app) (CC BY-SA 4.0).
- [Kovarel](https://kovarel.com/wow-forever/factions), whose reputation reference ForeverDB uses with permission.
- [OpenMap](https://github.com/openmap-world/openmap) contributors, whose way of reading the terrain ForeverDB follows for its zone borders.
- The WoW Forever players who recorded what they saw in game.

The MIT license, under which Danpiel's data, AllTheThings, pfQuest and Blackthornes Farmer are shared:

    Copyright (c) 2026 Danpiel
    Copyright (c) 2026 AllTheThings WoW Addon
    Copyright (c) 2017-2021 Eric Mauser (Shagu)
    Copyright (c) 2026 Blackthornes

    Permission is hereby granted, free of charge, to any person obtaining a copy
    of this software and associated documentation files (the "Software"), to deal
    in the Software without restriction, including without limitation the rights
    to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
    copies of the Software, and to permit persons to whom the Software is
    furnished to do so, subject to the following conditions:

    The above copyright notice and this permission notice shall be included in all
    copies or substantial portions of the Software.

    THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
    IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
    FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
    AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
    LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
    OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
    SOFTWARE.
