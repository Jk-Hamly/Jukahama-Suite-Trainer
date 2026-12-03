# Jukahama Suite - Trainer

**Every skill a trainer teaches, in one searchable, sortable list.**

Trainer replaces Blizzard's class and profession trainer window with a larger window that shows
everything the trainer offers, what each skill needs, and what it costs.

*Requires [Jukahama Suite - Core](https://www.curseforge.com/wow/addons/jukahama-suite-core).*

## Features

- **List view** with **Skill**, **Requires** and **Cost** columns. Click a header to sort; sort by
  required skill level to see exactly what you can learn next.
- **Grid view** for a compact tile layout. Switch with one button.
- **Search box:** type "boots" and see only the boots recipes.
- **Filter menu:**
  - *Show* Not learned, Unavailable and Learned skills, in any combination.
  - *Category*: narrow a profession trainer to one kind of recipe, such as Mail Boots,
    One-Handed Axes or Weapon Stones.
- **Learned skills** are greyed out and marked *Learned*, so the ones you still need stand out.
- **Learn button** and your **profession skill bar** (for example *Blacksmithing 150/225*) in the
  bottom bar, beside your money.
- **Resizable** with the corner grip.

## Works with

Class trainers and every profession trainer. The window docks where Blizzard's trainer window would
appear and can be dragged anywhere until it closes.

## Removing it

Remove the folder and Blizzard's trainer window comes back unchanged.

## Source code

This addon is open source on GitHub: [Jk-Hamly/Jukahama-Suite-Trainer](https://github.com/Jk-Hamly/Jukahama-Suite-Trainer), one of the Jukahama Suite's repositories (one per addon). Its code is under the MIT License, so you are free to use, change and share it; the game data and art it ships keep their own licences (see its LICENSE.txt).

## Credits

The suite's data and art come from these sources, with thanks. Their licences travel with the
data that uses them.

- **Blizzard Entertainment**: World of Warcraft: Forever's art, interface templates and client
  data, which every window and the map's images are made from. World of Warcraft is a trademark of
  Blizzard Entertainment, Inc.; this suite is not affiliated with or endorsed by Blizzard.
- **MapGen**: the world and dungeon map images and zone data, rendered from the game client's
  files.
- **AI-generated art**: the Alliance and Horde wax seals on the work order page, made for the
  suite (not covered by the code's MIT License).
- **[forever-db](https://github.com/foreverfraddons/forever-db)** (GPL-3.0): WoW Forever's
  townsfolk, vendors and their stock, mailboxes, dungeon entrances, and the boats and zeppelins
  with their routes.
- **Data from [ForeverDB.net](https://foreverdb.net)** (GPL-3.0): the Warband Journal's dungeon
  and raid bosses and what each drops, with drop chances from players' kills in WoW Forever
  (Classic's from cMaNGOS classic-db where Forever has none).
- **[cMaNGOS classic-db](https://github.com/cmangos/classic-db)** (GPL-3.0): what each NPC does,
  vendors' stock, dungeons' levels, where instance entrances lead and where bosses stand.
- **WoW Forever and WoW Classic client tables** (from [wago.tools](https://wago.tools);
  Blizzard Entertainment's game data): where each instance portal stands, so every door of an
  instance has its own entrance, every recipe a work order can ask for, with its materials, and
  the flight masters the map finds the player from inside instances.
- **[Dungeon Journal](https://www.curseforge.com/wow/addons/dungeonjournal)** by Exehn: the idea of
  finding the player inside instances from the game's navigation distances to flight masters.
  The map's way of doing it is written anew, with none of its code.

Through forever-db:

- [QuestieDB (WoW Forever)](https://github.com/Questie/QuestieDB) (GPL-3.0)
- [VMaNGOS world database](https://github.com/vmangos/core) (GPL-2.0-or-later)
- [pfQuest database](https://github.com/shagu/pfQuest) (MIT)
- [AllTheThings (WoW Forever database)](https://github.com/ATTWoWAddon/AllTheThings) (MIT)
- WoW Forever client tables ([wago.tools](https://wago.tools), via AllTheThings): Blizzard
  Entertainment's game data
- [LegacyForever](https://github.com/cjber/legacy-forever) (GPL-3.0-or-later)
- [Shortest Path Forever](https://github.com/cjber/shortest-path-forever) (GPL-3.0-or-later)
- [Drop Tables](https://github.com/valcheffnet/DropTables) (CC BY-SA 4.0), with Blackthornes
  Farmer (MIT), EG Link (CC BY 4.0) and Everloot (CC BY-SA 4.0) data
- WoW Forever client terrain ([wago.tools](https://wago.tools)), zone borders after OpenMap's
  method (MIT)
