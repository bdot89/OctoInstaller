<p align="center">
<a href="https://buymeacoffee.com/bdot89"><img src="https://img.shields.io/badge/Buy%20me%20a%20coffee-support%20our%20projects-FFDD00?style=for-the-badge&amp;logo=buymeacoffee&amp;logoColor=black&amp;labelColor=FFDD00" alt="Buy me a coffee: support our projects" height="42"></a><br>
<b>Free, and staying free.</b> If it makes your game better, a coffee keeps the updates coming ❤️
</p>

<p align="center"><img src="docs/banner.png" alt="Octo Installer" width="100%"></p>

<p align="center">
  <a href="https://github.com/bdot89/OctoInstaller/releases/latest"><img src="https://img.shields.io/github/v/release/bdot89/OctoInstaller?label=download&style=for-the-badge&color=50dc78" alt="Download"></a>
  <img src="https://img.shields.io/badge/WoW-1.12.1%20%C2%B7%20OctoWoW-9a6bff?style=for-the-badge" alt="WoW 1.12.1 OctoWoW">
  <img src="https://img.shields.io/badge/Windows%20%C2%B7%20Linux%20%C2%B7%20Mac-33b3ff?style=for-the-badge" alt="Windows, Linux and Mac">
  <img src="https://img.shields.io/badge/price-free-33ffcc?style=for-the-badge" alt="Free">
</p>

# 🐙 Octo Installer

**Every addon and client DLL for OctoWoW, in one window.** Paste a link, tick a box, press Install. It keeps them up to date and tells you when there's something new. No launcher needed.

- 🔗 **Paste any addon's GitHub link** and it installs (Codeberg and octowow.st/git links work too)
- ✅ **Ours are listed already**: UpsiUI (formerly pfUI Octo), WhoDidIt, OctoBG, DmorphOcto and BigWigs. Just tick them
- 📬 **Postie by Apollyx** (optional): the complete mailbox, straight from its [official release page](https://gitlab.com/apollyx/postie-releases) and checked by its SHA-256. [Postie's own page](https://octowow.st/git/vibraloop/Postie-1.12). UpsiUI's own mailbox steps aside for it
- 🔔 **Update alerts**: it looks every time you open it, and can pop up when Windows starts. **Update all** in one click
- 📁 **Always the right folder name**: found by the addon's `.toc`, never `Addon-main`
- 🛟 **Your old copy is kept** in `DLL-backups`, so there's always a way back
- 🧹 **Remove** any addon from the list, with or without deleting it
- 🔌 **Client DLLs**: SuperWoW, nampower, ClassicAPI, UnitXP and more, each one checked by its SHA-256
- 🖼️ **HD packs**: sharper graphics for the whole game, with or without DMorph
- 🎮 **Fresh install?** It also sets up VanillaFixes and a **Play OctoWoW** desktop shortcut

## ⚡ How easy

1. ⬇️ **Download** `OctoInstaller-v….zip` from [the latest release](https://github.com/bdot89/OctoInstaller/releases/latest) (not "Source code") and unzip it anywhere
2. 🖱️ Double-click **`Octo Installer.bat`**. It finds your game folder by itself
3. ✅ **Addons** tab: tick what you want, or paste a link, and press **Install**
4. 🔌 **DLLs** tab: close the game, press **Install / update**
5. 🎮 Play. `/reload` in game loads a new addon

## 📸 Screenshots

<p align="center">
  <img src="images/addons.png" alt="The Addons tab: ours listed, an update ready, others up to date" width="49%">
  <img src="images/dlls.png" alt="The DLLs tab after Check for updates" width="49%">
</p>

## 📦 Addons tab

- **Ours are always in the list.** Tick the ones you want and press **Install / update ticked**. Not installed ones say so in blue.
- **Any other addon:** paste its page link and press **Install addon** (or Enter). It follows the repository's main branch, or the branch in a `/tree/<branch>` link.
- **Updates:** ready ones show in gold, the tab says how many, and **Update all** does them all. Tick *Tell me when an addon update is ready* for a pop-up when Windows starts (only when there is one).
- **Coming from OctoLauncher?** Addons the launcher put in (they have a `.git` folder) show "In OctoLauncher". Tick one to take it over: the launcher's copy goes to `DLL-backups\AddOns` and this keeps it up to date from then on. Remove it from the launcher's Addons list too, or the launcher may put its copy back.
- **Remove:** *Yes* deletes it (a copy goes to `DLL-backups\AddOns`, the newest 3 are kept), *No* only takes it off the list. *Show ours again* brings ours back.
- Right-click a row: update, open its page, open its folder, remove. Double-click: its page.
- What it follows is kept in `OctoInstaller-addons.json` in the game folder.

## 🔌 DLLs tab

It puts in the client DLLs you don't have yet, and brings the ones you have up to the **newest version**, straight from their authors' release pages, each file checked by its SHA-256 (see [Newest releases](#newest-releases)). Run it again any time to update.
**On Linux?** See [Linux](#linux-wine-proton-lutris): one terminal line with tick boxes, for the DLLs and the DMorph models. **On a Mac?** See [Mac](#mac-crossover-whisky-wine).

## 🧩 DMorph packs tab (3.0.0)

DmorphOcto's models from later expansions (races, armour, weapons, glows, mounts, creatures), in packs you pick.

- **Standard** (about 5 GB) is ticked for you: the core, all 23 races, weapons, glows and extras, and the armour pieces. **Later armour** (one pack per race) and **Creatures** are extra. A bold group row ticks or unticks the whole group.
- **Install** also puts in the newest **DmorphOcto addon**, or updates yours (3.5.4). The old copy goes to `DLL-backups\AddOns`. If OctoLauncher put DmorphOcto in, the launcher keeps updating it and Install leaves it alone.
- Press **Install**: the packs download from our Cloudflare storage, each file is checked against its SHA-256, and a broken download carries on where it stopped. Unticking a pack you have asks whether to delete it.
- **Also delete my old DMorph patches** removes the old `patch-?.mpq` files from before the packs (only ours: they hold `DmorphPort.txt`; the server's and pfUI's patches are never touched).
- **Remove all DMorph packs** takes every DMorph pack and old patch out of `Data` (it asks first). Your addons stay.
- The packs are named `Data\patch-Z-octo-<pack>.mpq`, so they use **no patch letter**. The game loads such names only with DmorphHelper's archive switch, so Install also puts in DmorphHelper and the file `DmorphHelper_Archives.txt` next to WoW.exe.
- What is in is kept in `DMorph-packs.json` in the game folder.
- **Pack updates (3.1.0):** when a pack you have gets a newer version, only that pack downloads again. The tab names them ("DMorph pack updates ready: ...") and ticks them; press **Install**. The installer's startup check (the Windows shortcut from **Set up Windows**) puts them in by itself while the game is closed. If the game is open it names them in its pop-up, and DMorph says which packs are due when you log in.

## 🖼️ HD packs tab (3.9.0)

Sharper graphics for the whole game: the world, characters, creatures, spells, sounds and the interface. With or without DMorph's packs.

- Everything is ticked for you (about 10 GB). Untick what you don't want, close the game and press **Install**.
- In the game, `/hd` switches them on and off.
- **You have HD Switch 1.2.7?** Press **Install**. What you have is taken over, not downloaded again; what it no longer needs goes to `HD-backups`.
- **Updates** work as for DMorph's packs: only what changed downloads, and the startup check puts it in while the game is closed.
- **Remove all HD packs** takes them out. DMorph's packs stay, and the other way round.

Thanks to Project Reforged by Stormhand81 and contributors, and to OctoWoW HD Switch by Mustafa Yaman. Repairs by Upsilon.

## Fresh install: the whole setup, step by step

New OctoWoW install, or the DLLs or addons don't work? Do these in order.

1. **Install the game with OctoLauncher** and let it finish downloading.
2. In OctoLauncher's **Settings / Mods**, make sure **vanillaFixes** is **on**. VanillaFixes is what loads the DLLs: with it off, none of them load. Leave **vanillaHelpers**, **nampower**, **unitXp** and **dxvk** on too.
3. **Close the game and the launcher's game window** completely.
4. Run this tool (see *How to use* below) and press **Install / update**. On a fresh install it also:
   - makes `dlls.txt` if there isn't one yet,
   - puts in **VanillaFixes** (`VanillaFixes.exe` + `VfPatcher.dll`, nothing else) if it is missing,
   - puts in **SuperWoW**, which the launcher doesn't install.
5. If the tool says a file is **missing** afterwards, your antivirus removed it: see *SuperWoW and Windows Defender* below, or use OctoLauncher's **Restore blocked files**, then press Install / update again.
6. **Add UpsiUI:** tick it in this tool's **Addons** tab and press Install. Or in the launcher: OctoLauncher > **Addons** > **Add custom git addon** > paste
   **`https://github.com/bdot89/UpsiUI`** > **Install**. The launcher then keeps it up to date. Already have it as **pfUI**? Leave it: **Check for updates** in the launcher brings the new version, and this tool then gives the folder its new name, settings included (close the game and OctoLauncher first).
7. Start the game **from OctoLauncher**, or with the **Play OctoWoW** shortcut the tool puts on your desktop. The first time after new DLLs went in, VanillaFixes may ask you to confirm the DLL list: say yes.

## Starting the game (old installs too)

The DLLs only load when the game starts **through VanillaFixes**. Starting `WoW.exe` itself loads none of them.

- **OctoLauncher:** turn its **vanillaFixes** mod on (Settings / Mods) and press Play as usual.
- **Without the launcher**, or an old install: run this tool once. It puts VanillaFixes in if it's missing and makes a **Play OctoWoW** shortcut on your desktop. Always start the game with that shortcut, or by double-clicking `VanillaFixes.exe` in the game folder.
- You don't need to drag `WoW.exe` onto VanillaFixes: it finds `WoW.exe` in its own folder by itself. Dragging is only needed if your game's exe has a different name.

## Best FPS: your PC and Windows (2.3.0, 2.4.0)

- **2.4.0:** PerfBoost is no longer offered (an old archived copy nobody tried on OctoWoW). DucielPerf, in the list our addons use, is the speed DLL; installing it also takes `perf_boost.dll` out of `dlls.txt` (the file stays).

- **PC report for UpsiUI:** each time the tool opens it reads your graphics card, driver, screen, power and Windows' gaming settings (it only reads) and writes them to a small data addon, `Interface\AddOns\OctoPC`. UpsiUI's **Settings > Performance > Best FPS for your PC** uses it to say what slows your game down and what to set. `install-linux.sh` writes the same on Linux.
- **Set up Windows** button (bottom right): turns Game Mode on, Game Bar background recording off, puts `WoW.exe` and `VanillaFixes.exe` on your fast graphics card, and sets the power mode to Best performance (only when plugged in). It shows what it would change and asks first. It only changes your own user's settings, with no admin rights. Press it again later to **put Windows back** exactly as it was.

## White textures, then error #132

With DXVK (a `d3d9.dll` in the game folder), the game sometimes shows everything white a few seconds after logging in, then crashes with **ERROR #132** inside `d3d9.dll`. The fix is one line in `dxvk.conf`: `d3d9.textureMemory = 0`. **The tool adds it for you** every time you press Install / update. It keeps your other dxvk.conf lines and saves the old file once as `dxvk.conf.pfui-backup`.

**On Linux and Mac** the crash log may name `msvcrt.dll`, with `d3d9.dll` right under it. `install-linux.sh` (2.0.1) adds the same line each time you install or update. Still crashing on Steam? Put `DXVK_CONFIG="d3d9.textureMemory = 0" %command%` in the game's Launch Options.

## How to use the DLLs tab

1. **Download** the zip from the [latest release](https://github.com/bdot89/OctoInstaller/releases/latest) and unzip it anywhere.
2. **Close the game** completely.
3. Double-click **`Octo Installer.bat`** and open the **DLLs** tab.
4. Check the **game folder** is right (the folder with `WoW.exe` in it). If it isn't, press **Browse** and pick it.
5. **Tick** the DLLs you want. The top list, **For our addons**, is ticked to start with; the **Optional extras** under it are up to you.
6. Press **Install / update**. When it says *Done*, start the game from **OctoLauncher** as usual, or with the **Play OctoWoW** desktop shortcut (never `WoW.exe` itself).

**To update later**, get the newest Octo Installer and run it again: DLLs you don't have are installed, older ones are brought up to the newest release, and ones already on it (or newer) are left alone.
**Check for updates** only tells you what would change. It changes nothing. **Right-click** a DLL to open its page.

![The DLLs tab after Check for updates](images/dlls.png)

## For our addons (ticked to start with, except WeirdUtils)

| DLL | What it does | Used by |
| --- | --- | --- |
| **[DucielPerf](https://git.duciel.dev/duciel/DucielPerf)** (PRIORITY, first) | Goes hand in hand with BigWigs: it draws BigWigs' danger areas on the ground. And the speed DLL for OctoWoW: fast loading screens, no freezes, crash fixes. Takes over WeirdUtils, world markers, the transmog fix, Interact and PerfBoost (those leave `dlls.txt`) | BigWigs, UpsiUI |
| [ClassicAPI](https://github.com/brues-code/ClassicAPI) | Newer game functions for add-ons: auras, casts, items, loot, the combat log | UpsiUI, OctoBG, DmorphOcto, WhoDidIt, OctoArenaFrames, KillShot, UpsiAuras |
| [VanillaHelpers](https://github.com/isfir/VanillaHelpers) | Does DMorph's morphing and stops clothes that don't fit the skin from crashing the game | DmorphOcto (can't work without it) |
| [SuperWoW](https://github.com/balakethelock/SuperWoW) | Unit GUIDs, cast events, focus and mouseover casting | nearly all of them |
| [nampower](https://github.com/brues-code/nampower) | Faster spell casting (less delay between casts) and spell events for add-ons | UpsiUI, OctoBG, DmorphOcto, WhoDidIt, OctoRank, OctoArenaFrames, UpsiAuras, HoryRogue |
| [UnitXP_SP3](https://github.com/brues-code/UnitXP_SP3) | Distances, line of sight, camera, weather, targeting keys and a frame rate cap (its settings add-on is built in: an old `UnitXP_SP3_Addon` folder can go) | UpsiUI, WhoDidIt |
| **Graphics choice** (OctoGfx, ours + [DXVK 3.2](https://github.com/doitsujin/dxvk/releases)) | Pick the graphics version in game: UpsiUI, *Settings > Performance > Graphics version*. **Standard** is the one you have now and stays on until you change it; **New** is DXVK 3.2, made for less stutter and fewer memory crashes. Two failed starts in a row go back to Standard by themselves, and so does holding Shift while the game starts. AMD RX 5000 / 6000: stay on Standard. Windows only | UpsiUI |
| [WeirdUtils](https://codeberg.org/MarcelineVQ/WeirdUtils) | Optional (unticked to start with). World markers, minimap icons, a transmog fix, a bigger cursor and more | optional for UpsiUI, OctoBG |

Using DMorph? Press **Tick all for DMorph** on the DLLs tab, then Install / update.

OctoLauncher takes VanillaHelpers, nampower and UnitXP out of `dlls.txt` again while those mods are off in the launcher. The installer asks to switch them on there for you (close the launcher first).

## Optional extras (unticked)

From the [Vanilla Addon Index](https://vanilla-addon-index.github.io/?type=dll)'s DLL list. When a DLL comes with an addon, the addon goes into `Interface\AddOns` too. First in the list: **DmorphHelper** (weapon glows, your own skin / face / hair for DmorphOcto), put in by DmorphOcto's own installer, only when DmorphOcto is in your AddOns folder. Above it, in blue: **your own DLLs** (see below).

| DLL | What it does |
| --- | --- |
| [AuctionQueryThrottle](https://github.com/brues-code/AuctionQueryThrottle) | Lifts the game's 5-second wait between auction house searches, so the next search goes as soon as the server answers. Your call: it stays off unless you tick it |
| [Interact](https://github.com/lookino/Interact) | An interact key, with its key binding addon. **Careful:** v1.0.4 crashed OctoWoW on every key press when we tried it |
| [LockPort](https://octowow.st/git/OEVG/LockPort) | Warlock summoning with Auto Summon, with the LockPort addon |
| [OctoBus](https://octowow.st/git/OEVG/Octobus) | Zeppelin and boat timers: [ZepSense.dll](https://github.com/Phridgey/OctoBus) and the OctoBus addon |
| [TotemCircles](https://octowow.st/git/veber01/Octo-TotemCircles) | Totem ranges as circles on the ground, with its addon |
| Chat translator | For UpsiUI: Russian, Chinese and Hungarian chat in your language, and yours in theirs. Turn it on in the game: Chat > Translator. Our own small DLL (`WoWTranslate.dll`, in `installer/`); it sends the lines you tick to our own translation server, nothing to Google. Does nothing without UpsiUI |
| [WowPresence](https://octowow.st/git/Dusk/WowPresence) | Your character and zone in Discord, with `WowPresence.exe`. Needs your own Discord Application ID in `WowPresence\discord_application_id` |

**Left out of the index's list, and why**

- **VanillaHelpers, VanillaMultiMonitorFix, DXVK**: OctoLauncher puts these in and keeps them up to date itself.
- **VanillaFixes** is also the launcher's, but the tool puts it in when it is missing (only `VanillaFixes.exe` and `VfPatcher.dll` from its release, never its DXVK, which is older than the launcher's).
- **LeviFix**: OctoLauncher already has this fix.
- **No1600x1200**: clashes with VanillaMultiMonitorFix, which OctoLauncher puts in.
- **Vanilla Tweaks, Modernization Tool**: they change `WoW.exe` or set up the whole client. They aren't DLLs for `dlls.txt`.
- **GlueXML, RaidVisuals**: MPQ patches, not DLLs. GlueXML's `patch-Z.mpq` would also take the place of DMorph's ported pack.
- **HearthDB**: only its source code, no DLL to download.
- **PandaConquest**: an addon, no DLL in it.

## Your own DLLs (2.5.0)

Want a DLL that isn't in the lists? Paste its link in the **Your own DLL** box under the extras and press **Add DLL** (or Enter). Any of these work:

- its **page** on GitHub, Codeberg or octowow.st/git (like `https://github.com/someone/SomeDll`): you get its **newest release** every time you press Install / update. A `.../releases/tag/v1.2` link keeps you on that one release.
- a link to the **`.dll` file** itself.
- a link to a **`.zip`** with the DLL in it (with several DLLs in it, the one named like the zip is used; the log says which).

The tool downloads it once to check it's a real DLL, then lists it **first in the extras, in blue, ticked**. Install / update puts it in like the others: the old copy in `DLL-backups`, its line in `dlls.txt`. Your list is kept per game folder in `OctoInstaller-dlls.json`. **Right-click** it to open its page or **remove it from your list** (you choose whether its line leaves `dlls.txt` too; the file stays in the game folder).

Your own DLLs are **not pinned or checked by us**: you picked the link, so only add DLLs you trust. The log shows each download's SHA-256 whenever it changes. Only `https://` links. DLLs that Windows loads by name (`d3d9.dll`, `dxgi.dll`, `VfPatcher.dll` ...) never go in `dlls.txt`, so they're refused. Windows only for now: `install-linux.sh` has no own links yet.

## Newest releases

Each DLL comes from its author's **newest release** (2.9.0, 13 Dec 2026). On GitHub the release page gives each file's **SHA-256**: a download that is any other file (a broken upload, a swapped file) is **refused** in red and nothing is copied. Gitea sites (DucielPerf, WeirdUtils, octowow.st) give no SHA-256, so there the file is only checked to be a real DLL. A release newer than the one we tested says so in the log. If the newest release can't be read, the tested one below is used. Plain links and repository downloads stay pinned to one commit and the file's own SHA-256.

| DLL | Tested release |
| --- | --- |
| ClassicAPI | v1.25.2 |
| VanillaHelpers | v1.1.2 |
| SuperWoW | tag `Release` (2.2) |
| nampower | v5.0.1 |
| UnitXP_SP3 | v94 |
| Graphics choice | `OctoGfx.dll` 2 (comes with the installer); DXVK v3.2, `x32/d3d9.dll` put in `dxvk3\` |
| WeirdUtils | v0.7.1, `weirdutils_noperf.dll` (Codeberg) |
| DmorphHelper | the copy inside your DmorphOcto (nothing downloaded) |
| AuctionQueryThrottle | v1.2.0 |
| Interact | v1.0.4 |
| LockPort | commit `9227c16` (no releases) |
| OctoBus | ZepSense 1.3.1; the addon at commit `c3455b3` |
| TotemCircles | v0.5 |
| Chat translator (`WoWTranslate.dll`) | ours, version 1, checked by its SHA-256 |
| WowPresence | v1.3 (also `WowPresence.exe`) |
| VanillaFixes | v1.5.3 (`VanillaFixes.exe`, `VfPatcher.dll`) |

Our five are the same pins as UpsiUI's own installer. Checked 25 Nov 2026.

**Moving a pin to a newer release** (for whoever looks after this tool): test the new release in game first. Then hash the file:

```powershell
Get-FileHash .\nampower.dll -Algorithm SHA256
```

(on Linux: `sha256sum nampower.dll`). Change the DLL's `Tag` and `Sha256` in `installer\OctoInstaller.ps1` **and** its tag and `pin` line in `install-linux.sh`, in one commit, and release a new version of the tool.

## Safe by design

- Every download must match the SHA-256 its release page gives (plain links: the pinned one), or it is refused.
- A DLL is only replaced when the download is different, and **never** when the one you have is newer.
- Your old DLLs and addons are kept in **`DLL-backups`** inside the game folder.
- New DLLs are added to **`dlls.txt`** (the list the launcher loads). The first time, your old list is saved as `dlls.txt.pfui-backup`.
- Every download is checked to be a real Windows DLL before it's used.

- After it changes `dlls.txt` it writes `dlls.txt.cache` the way OctoLauncher does, so VanillaFixes doesn't ask about the new DLLs again and again.
- After installing it checks that nothing it put in was removed by your antivirus, and names what was.

**No `dlls.txt` yet** (a fresh install)? The tool makes it, keeping the launcher's own DLLs that are already in the folder.

**Undo:** copy the old DLL back from `DLL-backups`, or rename `dlls.txt.pfui-backup` back to `dlls.txt`.

## SuperWoW and Windows Defender

Windows Defender and other antivirus programs often flag **SuperWoW**. It changes how the game runs, which looks like what cheats and viruses do.
It's a well-known OctoWoW / Turtle WoW mod, but only allow it if you trust it. The tool's **Antivirus help** button shows these steps too.

**The easy way: allow what was blocked**

1. Open **Windows Security** (Start menu > type *Windows Security*).
2. **Virus & threat protection** > **Protection history**.
3. Click the newest **SuperWoW** item > **Actions** > **Allow on device**.
4. Press **Install / update** in the tool again.

**If it keeps getting blocked: exclude the game folder**

1. **Windows Security** > **Virus & threat protection**.
2. Under *Virus & threat protection settings* click **Manage settings**.
3. Scroll to **Exclusions** > **Add or remove exclusions**.
4. **Add an exclusion** > **Folder** > pick your game folder (the one with `WoW.exe`).
5. Press **Install / update** again. The tool downloads into the game folder, so the exclusion covers the download too.

**Another antivirus** (Avast, Norton, McAfee ...): look in its *Quarantine* or *Exceptions*, restore `SuperWoWhook.dll`, or add the game folder as an exception.

## Linux (Wine, Proton, Lutris)

No `.bat` needed. Linux has its own installer, **`install-linux.sh`**, with tick boxes for both the **game DLLs** and the **DMorph models** (races, heroes, armour, weapons, mounts).

**1. Close the game.**

**2. Open a terminal and paste this**, with your own game folder at the end (the folder with `WoW.exe` in it):

```
curl -fsSL https://raw.githubusercontent.com/bdot89/OctoInstaller/main/install-linux.sh -o octo.sh && bash octo.sh ~/Games/OctoWoW
```

**3. Tick what you want.** Arrow keys move, **Space** ticks, **Enter** goes on:

```
Octo Installer - what do you want to install or update?
ARROW KEYS move    SPACE ticks / unticks    ENTER = next    Q = quit

     [x] Game DLLs       faster casting, crash fixes, for our addons
 >   [x] DMorph models   races, heroes, armour, weapons, mounts (not in yet)
```

On the models page the line at the bottom shows how big your choice is. **S** = standard (about 6 GB), **M** = the smallest (about 2.5 GB), **E** = everything (about 29 GB), **R** = remove all models.

**4. Start the game through `VanillaFixes.exe`, never `WoW.exe`**, or neither the DLLs nor the models load:
   - **Lutris:** right-click the game > **Configure** > **Game options** > **Executable**: pick `VanillaFixes.exe` in the game folder.
   - **Steam / Proton** (as a non-Steam game): **Properties** > **Target**: the game folder's `VanillaFixes.exe`, **Start in**: the game folder.
   - **Plain Wine:** the tool makes **`Play OctoWoW.sh`** in the game folder and a **Play OctoWoW** launcher on your desktop and in your app menu. The first time, your desktop may ask you to allow launching it.
   - **OctoLauncher** under Wine: turn its **vanillaFixes** mod on, as on Windows.

**5. In game, type `/dmorph`** to open DMorph and pick a look.

**Good to know about the models**

- It puts in everything DMorph needs by itself: the DmorphOcto addon, DmorphHelper, VanillaHelpers and VanillaFixes.
- Every file is checked by SHA-256. If the download stops, or you stop it with Ctrl+C, run the same line again: it carries on where it was.
- **To update, run the same line again** and press Enter. Only what changed is downloaded.
- Unticking a model you have asks whether to delete it. Old DMorph patches from before the packs are taken out; all other patches in `Data` stay.
- **Models don't show in game?** Look at `DmorphHelper_Archives.log` in the game folder. It should say `ON`. If the file isn't there, the game was started through `WoW.exe` instead of `VanillaFixes.exe`.

**Without the tick boxes:** `--packs` goes straight to the models, `--packs=standard` (or `all`, `core`, `installed`, or names like `race-worgen,weapons,mounts`) asks nothing, `--remove-packs` takes them out. For the DLLs: `--check` only says what would change, `--yes` installs what's ticked to start with, `--only "SuperWoW,LockPort"` just those. `--no-shortcut` makes no launcher.

It only needs `bash` and `curl`. You can also unzip the [latest release](https://github.com/bdot89/OctoInstaller/releases/latest) and run `bash install-linux.sh ~/Games/OctoWoW` in its folder.

**Good to know on Linux**

- **UpsiUI:** with OctoLauncher, add `https://github.com/bdot89/UpsiUI` as a custom git addon, as above. Without the launcher, unzip `UpsiUI.zip` from the [UpsiUI releases](https://github.com/bdot89/UpsiUI/releases/latest) into `Interface/AddOns`.
- Folders with odd upper/lower case (`Interface/Addons`, `Nampower.dll`) are found and used as they are.
- The first start after new DLLs, VanillaFixes may ask you to confirm the DLL list once: say yes.
- **WowPresence** (Discord status) only reaches Discord on Linux through a Wine-to-Discord bridge such as *rpc-bridge* or *wine-discord-ipc-bridge*. The rest of the DLLs don't need anything extra.
- No antivirus steps are needed: Linux doesn't block SuperWoW.
- There's no AppImage on purpose. An AppImage would only wrap this same script, and the script runs on any Linux that has bash.
- **Tested:** the installer itself on Ubuntu (real downloads, installs, updates, removing). Playing with the models under Wine or Proton we haven't tested ourselves yet: tell us on Discord how it goes.

## Mac (CrossOver, Whisky, Wine)

The `.bat` is Windows-only, but the Linux script also runs on a Mac, with nothing to install first. It puts the DLLs, and the DMorph models if you tick them, into the game folder you already play from.

1. **Close the game.**
2. Open **Terminal** (press Cmd + Space, type `Terminal`, press Enter).
3. Paste this line and press Enter:

```
bash <(curl -fsSL https://raw.githubusercontent.com/bdot89/OctoInstaller/main/install-linux.sh)
```

4. If it asks for your OctoWoW folder, **drag the folder with `WoW.exe` in it from Finder into the Terminal window** and press Enter. (It looks in your CrossOver and Whisky bottles by itself first. If macOS asks whether Terminal may look in a folder, allow it.)
5. Tick what you want: arrow keys move, **Space** ticks, **Enter** goes on.
6. Start the game through **`VanillaFixes.exe`**, never `WoW.exe`, or no DLL loads. If you do that already, change nothing.
   - **CrossOver:** open the game's bottle > **Run Command** > **Browse** to `VanillaFixes.exe` in the game folder > **Save Command as a Launcher**.
   - **Whisky:** open the bottle > **Run** > pick `VanillaFixes.exe` in the game folder.

To update later, run the same line again. If something goes wrong, tell us on Discord.

## Nothing opens?

Right-click **`Octo Installer.bat`** > **Run as administrator**, or right-click `installer\OctoInstaller.ps1` > **Run with PowerShell**.

---

The DLLs and addons belong to their authors; this tool only downloads them from their own pages.
