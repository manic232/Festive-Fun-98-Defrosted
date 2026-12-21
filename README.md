# Festive Fun '98 Defrosted

**Festive Fun '98**, the 1998 Christmas screensaver by Zoo Software Solutions, thawed out to run on Windows 10 and 11.

![Teddy bears, angels, smiling stars and penguins from Festive Fun '98](docs/scenes.png)

Festive Fun '98 was a free screensaver for Windows 95 and 98. Teddy bears with balloons, angels, penguins and smiling stars drift over festive backgrounds while snow falls, with your own MIDI Christmas music playing. On modern Windows it shows only a black screen. This project patches the original program so it runs again, and adds a few options. Everything else is the original program, exactly as it was.

## Download and install

Get the latest **Festive Fun 98 Defrosted ... Setup.exe** from the [Releases](../../releases) page and run it.

- It installs for the current user only (no administrator rights needed), makes it your screensaver and opens Screen Saver Settings.
- Windows may say "Windows protected your PC" because the installer isn't signed. Click **More info**, then **Run anyway**.
- To remove it, go to **Settings > Apps > Installed apps** and uninstall **Festive Fun '98 Defrosted**.

The [dist](dist) folder has the same files with PowerShell install scripts, if you'd rather not use the installer (see [dist/README.txt](dist/README.txt)).

## What's new

![The Settings page, with the new options at the bottom](docs/settings.png)

- **Runs on Windows 10 and 11** full-screen at any resolution, including widescreen and 4K, keeping the picture's shape. The preview in Screen Saver Settings works again.
- **Display Mode** lists every mode your graphics card offers. **Native (automatic)** always uses your screen's own resolution.
- **Multiple displays:** main display only (the original), its own show on each display, or one big picture spanning them all, at each display's native resolution.
- **Characters:** tick any of angels, penguins, stars, teddy bears and holly. One character gets its own scene; several take turns between their own scenes and a mix of them (with all five ticked, exactly the original). Holly on its own gets the holly scene from behind the opening logo; with others it joins the mix, and **Holly's own scene takes turns too** adds that scene to the turns as well. Or tick **Keep them together in one scene** to have just the mix, all the time. A **Fewer ... More** slider sets how many are on screen (the middle is the original), **Let them wander** makes them change direction now and then, and **Spread out evenly** fills the gaps the original leaves.
- **Background:** each scene's own (the original), any one of Christmas tree, ice, starry sky, red or black, or a random one for each scene.
- **Splash screens:** skip the Zoo Software logo at start-up, and skip the dedication page when Settings opens.
- **Change Every** can be typed in (10 to 999 seconds). **Snow** can be turned off completely.
- **Music Volume** slider.
- **Defaults** button: everything back to how a freshly installed copy has it, as in 1998 (saved only when you click OK).
- **Lower CPU use** (always on): about 60 frames a second instead of as fast as possible, plus a much faster collision check between characters and fades between scenes that no longer busy-wait for the screen. CPU use drops from a whole core to about 15-20%. The little preview in Screen Saver Settings is paced too.

## Changes in 1.6.7

- **Holly's own scene takes turns too** tick box (off by default, as in the original). With Holly and other characters ticked, the holly scene from behind the opening logo, without the logo, takes its turn with the others' scenes. Before, it was only used when Holly was the one character ticked.

## Changes in 1.6.6

- Fixed a fault in **Spread out evenly** (new in 1.6.5): now and then a star near the bottom of its scene shot up and down the whole picture.
- The holly behind the opening logo moves in its original mirrored pattern again, whatever the settings. **Let them wander** was breaking the pattern up, and **Fewer ... More** changed how much holly there was. The character options no longer affect that screen. With one picture across all displays, the pattern is now centred on the logo, in the middle of the main display, and a display beside it gets its own mirrored pattern.
- That pattern is now only on the opening screen. In Holly's own scene, each piece of holly drifts on its own.

## Changes in 1.6.5

- **Spread out evenly** tick box (off by default). The original places characters at random and, because of a bug, never retries one that doesn't fit, which leaves large gaps in some places and crowds in others. With this ticked, the same number of characters are laid out evenly, and the ones that move are gently nudged apart so they stay that way. Holly then drifts freely instead of in its mirrored pattern.
- With it ticked, teddy bears that float off the bottom also come back at the top. In the original they never do, so that scene slowly empties when they are drifting down.

## Changes in 1.6.4

- Fixed a crash ("Invalid floating point operation") in 1.6.2 and 1.6.3. It could happen when a teddy bear drifted off the bottom of the picture and started again at the top.
- The Info page in Settings now shows the release's version number (it always said 1.6).

## Changes in 1.6.3

- Holly's own scene (the holly on black from behind the opening logo) no longer joins the rotation when other characters are ticked, as in the 1998 original; holly then appears in the mixed scene. Ticking Holly alone still gives its own scene. With all five ticked (the default), the rotation is exactly the original's again.

## Changes in 1.6.2

- **Fewer ... More** slider for the number of characters on screen (the middle is the original). Each scene fills the screen as far as its characters fit without overlapping, so the slider changes how much room each one needs.
- **Let them wander** tick box: characters change direction now and then, and angels and the mixed scene, which only hover in the original, drift about too.
- **Keep them together in one scene** tick box: just the mix of the ticked characters, all the time.
- **Defaults** button: every setting back to how a freshly installed copy has it, as in 1998 (saved only when you click OK).
- Faster collision checks between stars and penguins: across two displays, stars use about 17% of a core instead of 55%, and stay at 60 frames a second even with "More".

## Changes in 1.6.1

- Characters are now five tick boxes instead of a single list, so you can pick any mix of angels, penguins, stars, teddy bears and holly. One gives its own scene; several take turns between their own scenes and a scene mixing them. Holly now has a scene of its own in the rotation.
- The Background choice "Matching" is now called "Original".
- Lower CPU use is always on (no longer a setting), and now also covers the small preview in Screen Saver Settings (from a whole CPU core to about 2%).
- Fades between scenes no longer keep the computer busy waiting for the screen (CPU use while scenes change: about 59% of a core to 25%).

## How it works

The original `Festive Fun 98.scr` (a Delphi 4 program) is patched rather than rewritten:

- Full-screen drawing goes through [cnc-ddraw](https://github.com/FunkyFr3sh/cnc-ddraw) by FunkyFr3sh (MIT licence), shipped as `FF98DD.DLL`, which replaces the old DirectDraw display modes with modern scaled rendering.
- Small changes to the original code are written in assembly in [patches/](patches): a few in-place edits ([02_hooks.asm](patches/02_hooks.asm)) that jump to new code in an added section ([cave.asm](patches/cave.asm)). New Settings controls are added to the original form resource.
- [NOTES.md](NOTES.md) is the reverse-engineering log: what goes wrong on modern Windows, every patch and how each was tested.

## Building

Needs Windows, Perl (Git for Windows includes it) and the .NET Framework C# compiler that comes with Windows. NASM is included in [tools/nasm](tools/nasm).

```
perl tools/build.pl
```

This patches [original/Festive Fun 98.scr](original) into `build/Festive Fun 98.scr`. Copy it into `dist/` to update the install scripts' copy. Then, in PowerShell:

```powershell
.\installer\build_installer.ps1
```

This builds `release\Festive Fun 98 Defrosted v<version> Setup.exe`. The version number comes from the [VERSION](VERSION) file, which also sets the one on the Info page in Settings; after changing it, run both build steps again. The welcome page text is in [installer/welcome.txt](installer/welcome.txt).

## Credits and legal

- **This project's own code** (the patches, build tools, install scripts and installer) is under the MIT licence in [LICENSE](LICENSE). That licence does not cover the original program, cnc-ddraw or NASM, which keep their own terms below.
- **Festive Fun '98** is © 1998 Zoo Software Solutions. The original program and its readme are in [original/](original) because the patches are applied to it.
- **cnc-ddraw** © FunkyFr3sh, MIT licence ([dist/FF98DD (cnc-ddraw) LICENSE.txt](dist/FF98DD%20(cnc-ddraw)%20LICENSE.txt)).
- **NASM**, BSD licence ([tools/nasm/LICENSE](tools/nasm/LICENSE)).

This is a free, unofficial fan project. It is not made, supported or endorsed by Zoo Software Solutions or any later owner of Festive Fun '98, and it must not be sold. If you hold the rights to Festive Fun '98 and would like it taken down, please [open an issue](../../issues) and it will be removed.
