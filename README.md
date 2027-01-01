<div align="center">

**English** · [Español](README.es.md) · [Русский](README.ru.md)

`Project Zomboid B42.23+` · `CC0` · [Changelog](CHANGELOG.md)

</div>

# LX Companion Command Split-Screen + Gamepad

[Companion Command](https://steamcommunity.com/sharedfiles/filedetails/?id=3782736756) in split-screen: every player on the same PC leads their own squad of survivors, each with a controller.

<p align="center"><img src=".github/img/pantalla.en.png" alt="The squad window of player 1 and the order wheel of player 2" width="100%"></p>

<table>
  <tr>
    <td width="33%" valign="top">Your own squad, orders, contracts and window, inside your half of the screen.</td>
    <td width="33%" valign="top">Order wheel: recruit, stay, follow, guard. Two presses away.</td>
    <td width="33%" valign="top">Recruits keep obeying after you travel, and come back with their guns.</td>
  </tr>
</table>

> [!NOTE]
> **Early version (0.1.0).** Tested outside the game so far, with its real Lua engine, the real code of Companion Command and two simulated controllers, at 1280x720 and 1920x1080. It is built for up to four local players, but only two were tested. Online servers were not tested.

## What it does

- **One squad each.** In the original, everything belongs to player 1. Here each player recruits, chooses, gives orders, takes contracts and spends skill points on their own.
- **A window that fits.** The original one is 960x650 and mouse only. This one has the same eight tabs, opens inside each player's part of the screen and works entirely with a controller or with the mouse.
- **Order wheel.** Inside the emote wheel of the game, with the name of the recruit you are talking to.
- **Nicknames with a controller.** The on-screen keyboard of the game, narrowed to fit half the screen.
- **Shared base and market money.** They belong to the save, so they survive a death. You can turn sharing off.
- **Trading on the same couch.** Items go from hand to hand.
- **Recruits that keep listening.** After you travelled away and back they stayed deaf to orders. They also lost their guns if they were in melee mode, and their loot filter.
- **"Stay" means stay.** They defend their spot, return to it, and no longer run across the map because of a zombie upstairs.
- **Contracts you can finish or drop.** Accepted ones no longer vanish, items in your backpack count, and escorts end properly.
- **Seats for players first.** A recruit does not take the last seat while another player stands next to the car.
- **Light.** With six recruits and 250 zombies nearby, the mod goes from about 2250 engine calls per frame to about 63.
- **None of Companion Command is redistributed.** Its files are read from your installed copy, patched in memory and run from there. If an update changes a snippet, that patch is skipped and you are told on screen.

The full list of fixes is in the [changelog](CHANGELOG.md) (in Spanish).

## With a controller

| Where | What to do |
|---|---|
| Playing | Hold D-pad down (emote wheel), choose **Companion Command** with the right stick and release. |
| In the wheel | Right stick and <kbd>A</kbd>. <kbd>B</kbd> goes back. |
| In the window | D-pad to move and to change values, <kbd>A</kbd> to choose, <kbd>B</kbd> to go back, <kbd>LB</kbd> and <kbd>RB</kbd> for tabs. |
| <kbd>X</kbd> and <kbd>Y</kbd> | They change with each row. The bottom line says what they do. |

With a keyboard: <kbd>F9</kbd> opens the wheel, or hold <kbd>Q</kbd>. With the mouse: the CC button.

## Install

**Needs:** [Companion Command](https://steamcommunity.com/sharedfiles/filedetails/?id=3782736756), [PZPlus](https://steamcommunity.com/sharedfiles/filedetails/?id=3789686109), [Bandits 2](https://steamcommunity.com/sharedfiles/filedetails/?id=3268487204) and [LX Bandits Split-Screen Fix](https://steamcommunity.com/sharedfiles/filedetails/?id=3831311369), which gives each player their own identity in Bandits.

1. Subscribe to the originals on Steam.
2. [Download this one](https://github.com/litoxperaloca/LX_SPLITSCREEN_GAMEPAD_CompanionCommand/archive/refs/heads/main.zip). It is not on Steam yet.
3. In **Mods**, in the main menu, enable all of them and leave this one last. Existing saves keep their own list: change it there too.

<details>
<summary><b>Install by hand</b></summary>

1. Download [the ZIP](https://github.com/litoxperaloca/LX_SPLITSCREEN_GAMEPAD_CompanionCommand/archive/refs/heads/main.zip) and unzip it.
2. Rename the folder `LX_SPLITSCREEN_GAMEPAD_CompanionCommand-main` to `LX_SPLITSCREEN_GAMEPAD_CompanionCommand` and copy it to your mods folder:
   - Windows: `C:\Users\<you>\Zomboid\mods\`
   - Linux: `~/Zomboid/mods/`
   - macOS: `~/Library/Application Support/Zomboid/mods/`
3. You should end up with `...\Zomboid\mods\LX_SPLITSCREEN_GAMEPAD_CompanionCommand\42\mod.info`.

</details>

## Options

In **Options > Mods > LX Companion Command**: share base and money, leave seats for players, CC button, original window when playing alone with the mouse, diagnostic log, and the key of the wheel. Squad size and the rest are still in the sandbox page of Companion Command.

## Found a bug?

[Tell me here](https://github.com/litoxperaloca/LX_SPLITSCREEN_GAMEPAD_CompanionCommand/issues) and attach the end of your `console.txt`.

More LX mods for two players: [github.com/litoxperaloca](https://github.com/litoxperaloca?tab=repositories). If they made your co-op work, you can [buy me a coffee](https://ko-fi.com/T2O829VMQJ).

### License

**CC0 1.0 Universal**, public domain. See [`LICENSE`](LICENSE).

<details>
<summary><b>How it is made</b></summary>

- `42/media/lua/**/CC_*.lua`: text patches over the original files, written by `_claude_work/scripts/gen_companioncommand_split.py`. Do not edit by hand.
- `LXCC_Core.lua` loads the patches and knows for which player the code is running (`LXCC.as`). `LXCC_Rhythm.lua` is the only clock.
- `LXCC_Players.lua`: squads, and what survives a reload. `LXCC_Threat.lua`, `LXCC_Loot.lua`, `LXCC_Squad.lua`, `LXCC_Home.lua` (base, market, trading), `LXCC_Jobs.lua` (contracts, veterans, panic, map), `LXCC_Net.lua`.
- `LXCC_Window.lua` draws the window, `LXCC_Pages.lua` says what goes in it, `LXCC_Wheel.lua`, `LXCC_Talk.lua`, `LXCC_Hud.lua`, `LXCC_Options.lua`.
- `LXCC_Patch.lua`, `LXCC_Notice.lua` and `Translate/*/UI.json` are generated too (texts come from `textos.json`).

From `_claude_work`:

    python scripts/gen_companioncommand_split.py
    bash scripts/test_companioncommand_split.sh

The second one also runs the original without patches and checks that each bug shows up there.

</details>

<p align="center"><sub>Mods by <a href="https://github.com/litoxperaloca">litoxperaloca</a>, not affiliated with The Indie Stone. Project Zomboid is theirs and each original mod belongs to its author.</sub></p>
