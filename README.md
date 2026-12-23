![](media/banner-52dee990a1.png)
![](media/badges-en-48dc8e16ab.png)

Tools for people who make MISERY mods: see what you look at and which widgets are on screen, run Lua on the game thread, jump around the map safely and reload your local mods without restarting.

> **Still in active development.** These mods are new, so bugs can slip through. If something breaks, a comment saying what happened (with your UE4SS.log, see the [troubleshooting guide](https://github.com/SkillerDankOP/misery-mod-hub/blob/main/docs/troubleshooting.md)) helps most. Replies can take a little while, thanks for your patience.

## Features
- **Inspector panel**: Ctrl+F7 shows a panel at the top left. It names the object under the crosshair with its class, full path, component, position and distance, and the player's own position and heading.
- **Widgets on screen**: switch the panel to Widgets on screen to list every user widget in the viewport with its visibility, and the widget tree of the selected one. Bind Next widget to step through them.
- **Write the details to a file**: one click writes every property of the looked-at object or selected widget, with values, and its class chain to MiseryMods.MiseryDevTools.result.txt.
- **Lua console**: Ctrl+F8 opens the inventory with a console dialog. Code runs on the game thread with the same globals as a Hub mod; say(...) prints, the last value is shown, and a runaway loop stops after 50 million instructions. Run console.lua runs a longer file you keep in the saved games folder.
- **Safe teleport**: Teleport where I look and Teleport back. A teleport checks there is ground below, looks through foliage, and refuses spots within 15 m of anomalies, radiation and damage zones.
- **Mod log and reload**: the panel can show the newest Mod log lines with warnings and errors coloured; buttons open UE4SS.log and reload every local mod.
- **Command file**: tools and scripts can write a line such as "lua return Hub.player()", "teleport 1200 3400", "inspect BP_Cabinet1_C", "widgets", "log 40" or "reload" to MiseryMods.MiseryDevTools.command.txt; the answer goes to MiseryMods.MiseryDevTools.result.txt.

## Requirements
- [MISERY Mod Hub](https://steamcommunity.com/sharedfiles/filedetails/?id=3847015797) 1.14.0 or newer: subscribe and run its installer once. Settings are under Settings, then Mods.

## Notes
- The console runs any Lua you give it inside the game. Run only code you understand; it can change your save.
- Teleports move your character only. In co-op only the host should teleport, and teleports are untested there.
- Reload reruns local mods from ue4ss\Mods\MiseryModHub\mods. Workshop mods and the Hub itself still need a restart.
- The panel starts off. While it is off, the mod only checks its command file twice a second.
- Making a mod? Start with the [modding guide](https://github.com/SkillerDankOP/misery-mod-hub/blob/main/docs/modding.md).

## More Hub mods
- [Storage Overhaul: Sort, Deposit, Base Overview](https://steamcommunity.com/sharedfiles/filedetails/?id=3847015855)
- [UI Scale and Fonts](https://steamcommunity.com/sharedfiles/filedetails/?id=3847015899)
- [Placement Grid](https://steamcommunity.com/sharedfiles/filedetails/?id=3847015938)
- [Survival Info: Base Board, Alerts, Crops, Fuel](https://steamcommunity.com/sharedfiles/filedetails/?id=3847287835)
- [Map and Compass: Large Map, Mini-map, Markers](https://steamcommunity.com/sharedfiles/filedetails/?id=3847362725)
- [Chronicle: Run Journal and Survival Stats](https://steamcommunity.com/sharedfiles/filedetails/?id=3847981590)
- [Quick Use Wheel: Food, Drinks and Meds on a Key](https://steamcommunity.com/sharedfiles/filedetails/?id=3853765178)
- [Survival Tuning: Needs Drain, Stack Size and Weapon Sway Sliders](https://steamcommunity.com/sharedfiles/filedetails/?id=3853765196)
- [Zone Director: Distress Signals, Hunting Packs, Storm Fronts and Guarded Stashes](https://steamcommunity.com/sharedfiles/filedetails/?id=3853765212)
- [Ambience: Horror Sounds for Night, Storms, Bunkers and Emissions](https://steamcommunity.com/sharedfiles/filedetails/?id=3861469394)

## Source and issues
[github.com/SkillerDankOP/misery-dev-tools](https://github.com/SkillerDankOP/misery-dev-tools)

## Steam Workshop
[Dev Tools: Inspector, Lua Console and Teleport for Modders](https://steamcommunity.com/sharedfiles/filedetails/?id=3853765158)
