# Festive Fun 98 Defrosted – reverse-engineering notes

## Installer
- `Festive Fun 98 v1.5 (Win98).exe` is a **Wise** installer (7-Zip can't open it). Payload is raw deflate streams after the stub (offset 0x6E00).
- It installs only two files into `%WINDIR%`:
  - `Festive Fun 98.scr` (1,541,120 bytes), saved as `original/Festive Fun 98.scr`
  - `Festive Fun 98.doc` (Word 97 readme), saved as `original/Festive Fun 98.doc`
- It sets `HKCU\Control Panel\Desktop\SCRNSAVE.EXE` and `SYSTEM.INI [boot] SCRNSAVE.EXE`.
- The About box says "Version 1.6", although the installer is named v1.5.

## The screensaver (.scr)
- Written in **Borland Delphi 4** (VCL; it has BiDiMode properties and PACKAGEINFO), 32-bit x86, image base 0x400000.
- Graphics: **DirectDraw** (`DDRAW.DLL!DirectDrawCreate`) through a Delphi DirectDraw wrapper (TDirectDraw, TDirectDrawSurface, TDirectDrawPalette, TDirectDrawClipper). It uses a **256-colour (8bpp) palettized** exclusive full-screen mode.
- Music: MIDI playlist played through `TMediaPlayer` (MCI sequencer).
- Password: Win9x `PASSWORD.CPL!VerifyScreenSavePwd` (not used on NT-family Windows).
- Forms (Delphi DFM resources):
  - `TfrmSaver`: the saver window. It is borderless and stay-on-top, with a 320x200 design size. It has imgPalette, mpMusic and tmrTimer (default 30000 ms).
  - `TfrmConfigure` ("Settings..."): opens on a dedication/splash panel ("George's First Christmas", donation message, Festive Fun logo). The **Settings...** button (btnOK) reveals the option groups: Display Mode (combo filled from `EnumDisplayModes`), Change Every (15–300 s), MIDI Playlist plus Random Play, Speed (0–4) and Snow (0–4).
  - `TfrmInfo`: the About box.
- Registry: `HKCU\Software\Zoo Software Solutions\Festive Fun 98\1.0`, with the values Width, Height, Change, Speed, Snow, Playlist, Random Play.
- Art: 8bpp RLE bitmaps. They are ANGEL 425x684, HOLLY 525x630, PENGUIN 520x702, STAR 560x678, TEDDYBEAR 475x1338, TILES 512x512, ZOO 228x234 (logo, probably the start-up splash) and PALETTE 16x16.

## What actually goes wrong on Windows 11
- **Settings (/c)** works as it is.
- **Preview (/p)** works as it is, through Windows' own DirectDraw in windowed mode.
- **Full-screen saver (/s)**: the screen stays black. A hidden error box says `SetDisplayMode: Unsupported`, because Windows 11 can't switch to an 8-bit palettized mode.

## The fix (patched build)
`perl tools/build.pl` turns `original/Festive Fun 98.scr` into `build/Festive Fun 98.scr`. It applies the `patches/NN_*.asm` byte patches, checking the original bytes first. It then adds a new section, `.ff98` at VA 0x57F000, which holds `patches/cave.asm` and an enlarged copy of the TFRMCONFIGURE form.

- **cnc-ddraw** (FunkyFr3sh, MIT licence) provides the full-screen 8-bit mode, scaled to any monitor. It ships as **FF98DD.DLL**, so it is *not* picked up automatically as `ddraw.dll`. The program still imports Windows' DDRAW.DLL. cnc-ddraw is used only in `/s` mode:
  - `02_hooks.asm` @0x46AD8C (start of the `/S` branch) → `hook_saver` sets `saver_mode` and calls `load_cnc` *before any window exists*. Loading it later left a black 1280x720 window, intermittently.
  - `02_hooks.asm` @0x44F210 (DirectDrawCreate import thunk, single caller 0x44F685) → `hook_ddcreate` picks cnc-ddraw's or Windows' DirectDrawCreate.
  - Through Windows' DirectDraw, the preview draws correctly. Through cnc-ddraw it stays black, so the preview stays on Windows' DirectDraw.
  - When cnc-ddraw loads (DllMain), it calls `SetThreadExecutionState(ES_DISPLAY_REQUIRED)` and `SPI_SETSCREENSAVEACTIVE FALSE`, which suits games. For a screensaver that would stop the monitor sleeping. `load_cnc` saves the SPI state first, then restores it and clears the execution state. Checked: the system state stays 0x0, against 0x2 when cnc-ddraw is loaded the normal way.
- **01_palette_getcaps.asm** @0x450154: cnc-ddraw doesn't implement `IDirectDrawPalette::GetCaps`. That failure was fatal ("GetCaps: Invalid Object"); now it is treated as "no special caps".
- **Skip start-up splash**: `hook_lvl` @0x4566B9 (TLvl1 constructor). The original chooses scene 2 (Zoo logo over holly) unless in preview, where it picks `random(6) <> 2`. With the flag set it takes the preview's random branch.
- **Skip settings splash**: `hook_cfgcreate` @0x469D0D (end of TfrmConfigure.FormCreate) loads both checkboxes. If the flag is set, it calls `btnOKClick`, exactly as if "Settings..." had been clicked.
- **New controls**: `build.pl` adds `gbSplash` (TGroupBox, hidden) with `chkSkipStartup` and `chkSkipSettings` to the form resource. `hook_reveal` @0x46A1AB shows the group, grows the dialog by 50 px and moves Info/OK/Cancel down. `hook_save` @0x46A45C writes the two values when OK saves.
- New registry values (REG_DWORD 0/1) are `Skip Startup Splash` and `Skip Settings Splash`.

## Resolutions and aspect ratio
- The Display Mode list comes from DirectDraw's mode list. On this PC it shows 23 modes, from 640x480 to 2560x1440, including widescreen modes. With no saved mode, it uses the desktop mode.
- With cnc-ddraw, every mode fills the screen. `maintas=true` keeps the shape: 4:3 modes get black side bars, widescreen modes fill the monitor.
- Scenes are tiled backgrounds with sprites, so a bigger mode shows *more* of the scene with smaller sprites. A smaller mode shows bigger, chunkier sprites. On a 2560x1440 monitor, 1280x720 is an exact 2x scale and 640x480 an exact 3x.
- Motion is timed with GetTickCount, so speed doesn't depend on frame rate. The engine renders flat out (one CPU core busy), as it did on Windows 98. cnc-ddraw's `maxgameticks` limiter turned the picture black in every limiter mode, so it is not used.

## Other facts
- Command line: `/S`, `/C` (or no args), `/P <hwnd>`, `/A` (Win9x password change). The first two characters of ParamStr(1) are checked.
- Playlist values are `Playlist0000`, `Playlist0001`, ... (four digits). MIDI plays through MCI (`mciseq`, `midimap`), which works on Windows 11. Music errors are silently ignored.
- `[game+0x1C]` = show an FPS counter (0x45CAFD sets it to 0). Useful for testing only. Patching it on crashed after about 13 s.

## Tools (`tools/`)
- `build.pl`: builds the patched .scr.
- `unwise.pl`, `pe.pl`, `res.pl`, `dfm.pl`, `vmt.pl`, `rtti.pl`, `annotate.pl`, `dis.sh`: installer extraction, PE, resource, form and class dumps, and annotated disassembly. They are Perl because no Python is installed. NASM 3.02 is in `tools/nasm/`.
- `wintool.ps1` and `runsaver.ps1`: list, capture and click windows of a running .scr, and capture full-screen runs.

## Multiple displays
- Setting `Multi Display` (REG_DWORD): 0 main display only (original), 1 each display, 2 one picture across all. Settings: `gbDisplays` group with `cbxDisplays` combo (no TRadioButton is linked into the exe, so a combo box is used). ItemIndex via TComboBox GetItemIndex 0x426268 / SetItemIndex 0x426284.
- cnc-ddraw `fullscreen=true` always covers the primary display, so modes 1 and 2 use a borderless cnc-ddraw window instead: `multi_setup` (start of /S) copies `ddraw.ini` to `%TEMP%\FF98DD-<n>.ini`, sets `windowed=true fullscreen=false border=false center_window=0 maintas=false boxing=false devmode=true singlecpu=false posX/posY/width/height`, and points `CNC_DDRAW_CONFIG_FILE` at it before cnc-ddraw loads. Process is made per-monitor DPI aware first so rectangles are real pixels.
- Mode 1: the main copy covers the primary display and starts `"<exe>" /s` once per other display with `FF98_MONITOR=<n>` and `FF98_PARENT=<pid>` in its environment, in a job with KILL_ON_JOB_CLOSE. Extra copies skip the single-instance mutex (jmp 0x46ADBB), play no music (playlist count `[form+0x34C]` = 0), and watch the parent; the parent watches the children. Any copy ending ends all.
- Mode 2: one copy, window = the virtual screen (SM_X/Y/CX/CYVIRTUALSCREEN).
- Logo: the logo scene (setup 0x4586AC, logo sprite at 0x458AF3) places the logo at half the scene's *world* size, which is twice the picture size with the view centred (world 8960 wide for a 4480 picture), so the middle of the picture. In mode 2 `multi_setup` sets logo_dx/dy = main display centre - picture centre ((W - L - R)/2, 960,0 on the test layout), and since 1.6.6 `hook_switch` moves the scene's view (`[+0x68]`, X at +0x54, Y at +0x64) by that much the other way, so the middle of the scene, with the logo and the holly mirrored around it, is in the middle of the main display. Offset is 0 in the other modes. Each scene build makes new views, so later scenes aren't affected. (Before 1.6.6, hooks at 0x458B17 / 0x458B46 moved only the logo, which left the holly mirrored around the middle of the whole picture. Entries 0x57F02D / 0x57F032 are now unused.)
- With one display, modes 1 and 2 still use the borderless native-resolution window (only mode 0 uses Display Mode). Tested by a build with MAX_MON=1: one copy at 2560x1440 with Display Mode set to 1280x720.
- Hook 0x45CA19 (TfrmSaver.FormCreate after the settings load) overrides Width/Height `[+0x340/+0x344]` with the area size.
- Mouse: in windowed mode cnc-ddraw swallows mouse messages until the cursor is "locked" (hence `devmode=true`, which passes them through). The original FormMouseMove (0x45CD3C) compares client coords with the desktop cursor position saved in FormShow (0x45CD80), which only works at the top-left of the primary display; both are hooked to use GetCursorPos (resolved from user32 before cnc-ddraw loads, so not cnc-ddraw's hooked version) when Multiple Displays is on.
- Tested on 2560x1440 primary + 1920x1080 at (-1920,357): mode 1 = two copies placed exactly; mouse on either display or a key ends both; mode 2 = one 4480x1440 window; mode 0 unchanged.

## v1.6 installer (`installer/`)
- `build_installer.ps1` builds `release\Festive Fun 98 v1.6 Setup.exe` with Windows' own C# compiler (.NET Framework 4, C# 5, so no string interpolation). It embeds the patched .scr from `build/` and the cnc-ddraw files from `dist/`. `-TestOut <file>` makes a test build that installs to `%TEMP%\FF98SetupTest` under the Apps entry `FestiveFun98Test` and doesn't change the screensaver.
- `welcome.txt` is the welcome screen text. Lines starting `# ` are headings, `- ` are bullets, and anything else is a paragraph. Edit it, then rebuild.
- The installer is per-user (asInvoker manifest, no UAC). It installs to `%LOCALAPPDATA%\Programs\Festive Fun 98`, writes an uninstall entry `HKCU\...\Uninstall\FestiveFun98`, then runs `rundll32 desk.cpl,InstallScreenSaver <path>` with the path unquoted.
- `Uninstall Festive Fun 98.exe /uninstall` clears SCRNSAVE.EXE if it points to this install (it compares long paths), optionally removes the settings, and deletes the folder through a delayed hidden `cmd rmdir`.
- The logo is the original `imgFestiveFun` bitmap from the TFRMCONFIGURE form; green is its transparent colour. The icon is the .scr's MAINICON.

## Scene choice (Characters and Background)
- Setting `Scene` (REG_DWORD), Settings group `gbScene` (" Characters : ") / combo `cbxScene`: 0 all scenes (original), 1 everyone together, 2 angels, 3 penguins, 4 stars, 5 teddy bears, 6 holly. Program scene numbers (`[TLvl1+0x10]`): 0 mixed, 1 angels, 2 holly + logo (start-up only, never picked at random), 3 penguins, 4 stars, 5 teddies; `scene_map` converts.
- Scene machinery: tmrTimerTimer 0x45D09C -> 0x4570A8 (fade out) -> 0x457324 -> 0x457370 builds scene `[+0x10]` (switch at 0x457584, holly/logo setup 0x4586AC), then at 0x4575DF picks the next scene at random (not 2, not the current one).
- Hooks: 0x4566C5 (random first scene: preview or Skip at start-up) uses the chosen scene; 0x4575DF makes the next scene the chosen one and, once it is showing (not the start-up logo), sets `scene_locked`; 0x45D09C returns at once when locked, so the scene never changes; 0x458AF3 skips creating the logo unless the scene is the start-up splash (`splash_active`, set in hook_lvl), which gives holly without the logo.
- Tested: Penguins with logo first and Change=5 s: logo, fade, penguins, then unchanged for 5 more timer ticks; Holly with and without Skip at start-up; All scenes still rotates; preview shows the chosen scene (penguins, holly); Each display + Angels shows angels on both.
- Character checkboxes (replaced the single Characters list): settings `Characters` (REG_DWORD mask: bit 0 angels, 1 penguins, 2 stars, 3 teddy bears, 4 holly; 0 counts as all) and `Show` (0 each in its own scene, 1 all together, 2 both, the default). Without `Characters` the older `Scene` is converted (0 -> 31/both, 1 -> 31/together, 2..6 -> that one/own scene). Group `gbScene` now holds chkAngels..chkHolly, lblShow and combo `cbxShow` (component indices 15..11, 10, 9 from the end; the groups before it moved up by 6).
- Rotation: `load_scenes` builds `scene_list` (mixed scene 0 if Show > 0, then the ticked characters' own scenes 1, 3, 4, 5, 2 if Show <> 1). `pick_scene` returns the only one, or a random one other than the current; used for the first scene (0x4566C5) and the next (0x4575DF). With one scene `scene_locked` stops the timer as before. Holly's own scene (2) can now be in the rotation; `hook_logo` already builds it without the logo when it is not the start-up splash.
- Mixed scene (0x458226): each of about width/2 sprites gets its picture from `Random(5)` at 0x458374: 0 angel `[+0x1C]`, 1 holly `[+0x20]`, 2 penguin `[+0x24]`, 3 star `[+0x28]`, 4 teddy `[+0x50]`. Hook `hook_mixpick` (call 0x57F087) makes one `Random(count)` over the ticked characters instead; with all five ticked it is the same single `Random(5)`, so the default is unchanged.
- Settings: at least one character stays ticked (`on_choice_changed` re-ticks the sender if the mask became 0); Change Every greys out when `scene_total` is 1 and Skip at start-up is ticked.
- The preview never changes scene (also in the original and in v1.6 before this change), so rotation can only be checked full-screen.
- Tested (dialog): old Scene=3 opens as Penguins only / Each in its own scene, greyed; ticking Stars enables Change Every; unticking all re-ticks the last; All together greys it; Angels + Teddy bears / Both saved as Characters=9, Show=2. Preview: penguins + stars together shows only those two; holly together; holly own scene (black, no logo); angels + teddy bears together.
- Simplified (after use): the "Show them" list (lblShow, cbxShow) is gone. `show_for_mask` derives Show from the mask: one character 0 (own scene only), several 2 (own scenes and the mix); a saved `Show` value is ignored and no longer written. Component indices from the end are now gbSplash 19, chkSkipStartup 18, chkSkipSettings 17, gbDisplays 16, cbxDisplays 15, gbScene 14, chkAngels..chkHolly 13..9 (the rest unchanged); gbScene is 45 high and the groups below moved up 27, GROW 265. Background "Matching" renamed "Original". Tested: dialog (Stars+Holly opens with Change Every enabled; Holly alone greys it; the last box re-ticks; saves Characters=16); preview with an old Show=1 saved: holly alone gives holly's own scene, penguins alone the penguin scene, stars+holly gives stars, holly or the mix.
- "Keep them together in one scene" (chkTogether, last child of gbScene, index 7 from the end; the indices before it each went up by 1, GROW 230, gbScene 65 high): setting `Together` (REG_DWORD 0/1). `show_for_mask` returns Show 1 (mixed scene only) when it is set; an older `Scene` = 1 (everyone together) converts to all five with Together. Tested: dialog (ticking it greys Change Every with Skip at start-up; saves Together=1; reloads ticked); preview: stars+holly together 4 times, always the mixed scene with only those two; penguins alone together; all five together.
- Lower CPU use is no longer an option: `cpu_setup` always sets `low_cpu` (the old `Lower CPU` value is ignored). gbCpu and chkLowCpu are gone from the form, so every component index from the end dropped by 2 (gbSplash 17 .. tbVolume 1) and GROW is 210.
- Preview pacing: the small Screen Saver Settings preview (/p) has its own loop at 0x46ABFF..0x46AC97 (draw via 0x452964, Application.ProcessMessages, repeat while IsWindow(parent)), which never rested: about 90-100% of a core in v1.6 with the option on or off. Hook 0x46AC7B (before ProcessMessages) -> `hook_pvidle` calls the same `pace_frame` as `hook_idle` (the pacing was moved into that routine). Measured in a 480x360 preview: 100% -> 2% of a core, 60 frames a second, animating normally.
- Backgrounds: layer `[TLvl1+0x5C]` (characters are on `[+0x64]`; each layer has its own drifting view, `[+0x60]` / `[+0x68]`, and is twice the picture size). TILES bitmap is 512x512 = four 256x256 tiles, image `[+0x2C]`, frame number a double at sprite `+0x20`: 0 Christmas tree (angels), 1 ice (penguins), 2 starry sky (stars), 3 red (teddy bears); everyone together picks one at random (0x45826B), holly has none. All bitmaps share one PALETTE, so any mix shows correct colours.
- Setting `Background` (REG_DWORD), group `gbBackground` / combo `cbxBackground`: 0 original (shown as "Original"; was "Matching"), 1 tree, 2 ice, 3 starry, 4 red, 5 black. Hook 0x457584 (just before the per-scene switch, after the layer is cleared) lays the chosen tile (`build_tiles`, same grid as the scenes: (i*256-128, j*256-128), i <= w/256+1) or none for black, and sets `bg_active`; hooks at each scene's tiling loop (0x458278, 0x458509, 0x458C71, 0x459161, 0x4595DD) jump past the loop when `bg_active`. The start-up logo scene is left alone (keeps black).
- Tested: angels/ice, penguins/red, teddies/black, holly/starry, everyone/tree, stars/matching; All (changing) on ice with logo first (logo on black, then stars and teddies on ice); preview angels/red.

## Change Every
- Settings fields: gbChangeEvery 0x2F8, edtChange 0x2FC (TEdit, originally ReadOnly), updnChange 0x300 (TUpDown 15..300 step 5), lblSeconds 0x304. Saver reads `Change` straight into the timer (seconds*1000), no limits.
- `setup_change` (end of FormCreate): TUpDown Min 10 / Max 999, re-applies the saved `Change` (the original load clamped it to the old minimum of 15), edit not ReadOnly, MaxLength 3, ES_NUMBER. Hook 0x46A2BA (save): value = the typed number (GetWindowTextA + atoi), empty -> the up/down position, clamped 10..999.
- Greying: `update_change_enabled` disables edit, up/down, label and group when Characters != All and Skip at start-up is ticked. Runs at load and from TNotifyEvents set at runtime on cbxScene.FOnChange (+0x22C) and chkSkipStartup.FOnClick (+0x104), Data = the form. Enabled setter = VMT +0x60.
- Tested: letters refused, "7" saved as 7 and loaded back as 7; greyed at load with Angels + Skip; real click on Skip and real keyboard change of Characters update it live; saver changes scene every 7 s (minimum later raised to 10: a typed 7 now saves as 10).

## Snow
- Original: tbSnow (form +0x340, TTrackBar 0..4), registry `Snow` 0..4 -> TLvl1+0x18; flakes = 50 + 100 x Snow (0x456EF6), created by 0x456444 in three layers of count/3.
- Now: `Snow` = -1 means none (0 flakes, hook 0x456EF6); 0..4 unchanged. Slider 0..5 = Snow + 1 (set in `setup_change`: SetMax 0x464624, SetPosition 0x4645F4, value re-read with `read_dword_def` default 2), lblLess (+0x33C) caption "None", Left 4. Save hook 0x46A2F4 writes FPosition (+0x20C) - 1.
- Tested: Home on the slider saves -1 (shown as 4294967295 in regedit), reloads at position 0, End saves 4; saver with -1 draws no flakes, with 4 the full amount.

## Screensaver quitting when Windows starts it (fixed)
- Symptom: with Screen Saver Settings open, when the wait time ran out the screen flashed and the saver quit.
- Cause: the /p preview branch (0x46AB23) and the /s branch (0x46AD8C) both CreateMutex "ff98"; /s Halts if it already exists (ERROR_ALREADY_EXISTS). Windows 98 closed the preview first; Windows 10/11 keep the preview running when winlogon starts the saver. Reproduced: preview running, /s started and exited after 0.15 s.
- Fix: hook 0x46AB23 -> `hook_pvmutex`, the preview uses its own mutex "ff98 preview". Retested: /s stays up next to the preview.
- Winlogon runs the saver on a separate "Screen-saver" desktop (normal screen captures can't see it; testing used small helper tools, not included, that capture that desktop). Started by winlogon it works in all three Multiple Displays modes.
- Testing gotcha: Claude Code's sandboxed shell sees a private copy of HKCU. Processes started by Windows (winlogon) read the real settings, so real-settings experiments must run in the user's terminal.
- Follow-up: after the preview got its own lock, leaving a full-screen Preview could show "EDirectDraw ... SetCooperativeLevel: Invalid Params" in the small preview. Windows starts the new /p the instant the /s window closes, while that process is still releasing DirectDraw (the original lock used to make that /p quit silently: the blank preview). Fixes: /s keeps "ff98" until its process ends (0x46AE1C: the CloseHandle after Application.Run is nopped; Windows closes it at exit, after DirectDraw is released), and `hook_pvmutex` first waits up to 5 s while "ff98" exists (OpenMutex + CloseHandle + Sleep, never waits on it, so the preview can't end up owning it).
- Retested in the user's terminal: 6 Preview/exit cycles with no error and the preview back each time; timeout with Settings open keeps /s up; a /p started while /s runs waits, then runs.
- Testing gotcha: Start-Process on a .scr goes through the file association (on this PC another program opens .scr files). Always start it with UseShellExecute = false.

## Native mode, Random background, Music Volume, Lower CPU use
- **Settings** (two new groups at Top 515, GROW 215): gbVolume (lblVolOff,
  lblVolMax, tbVolume 0..10) and gbCpu (chkLowCpu). Component indices from the
  end shifted by 6. Registry: `Music Volume` (default 10), `Lower CPU`
  (default 1), `Native Mode` (0/1), `Background` 6 = Random.
- **Native (automatic)**: `setup_native` inserts the item at index 0 of
  cbxDisplayMode (CB_INSERTSTRING, after the original selected its item, so the
  selection moves down one). Saving index 0 writes `Native Mode`=1 plus the
  current size as Width/Height, so the original save code (which can't parse the
  item and would write 640x480) is overridden afterwards in `hook_save`.
  In the saver, `native_probe` reads the main display's mode with
  EnumDisplaySettingsA **before cnc-ddraw loads**: once loaded, cnc-ddraw
  answers with its emulated mode (1024x768), which drew a 1024x768 patch in the
  corner. `hook_formcreate` applies it in main-display-only mode.
- **Random background**: `hook_switch` picks Random(5) (tiles 0..3 or black)
  for every scene.
- **Music Volume**: `apply_volume` calls waveOutSetVolume(0, ...) at saver start
  (main copy only). On Vista+ that sets the process's session volume, which the
  in-process MIDI synth plays through; verified 0.40 in the Core Audio session
  list for volume 4.
- **Lower CPU use**: TfrmSaver.Idle (0x45CE46, hook_idle) renders a frame and
  asks for the next at once. With the option on, frames are paced to every Nth
  refresh, N = ceil(Hz/75) (239 Hz -> 59.75 fps), using timeGetTime with
  timeBeginPeriod(1) and Sleep. Pacing to the refresh rate itself did nothing on
  a 239 Hz monitor (a 2560x1440 frame costs about that long).
- **Faster collisions** (0x4530F1 -> `fast_collide`): the GameWorld pass tests
  every active sprite against every earlier one (O(n^2)), fetching sprites via
  GetGameSprite -> TList.Get, which builds an exception frame and string temp on
  each call. Spanning 4480x1440 there are hundreds of sprites (holly), and this
  overhead took a whole core at 43-60 fps. Same loop, same pairs/order/tests and
  OnCollide calls, with direct list reads (falls back to the original getter if
  an index is out of range, so it still raises the same exception).
- Measured (2560x1440 main + 1920x1080, 239 Hz), CPU of one core:
  main display 96% -> 13-20%; span 98-105% -> 18-23%; uncapped span now
  ~400 fps. Penguins: ~2,000 collision reactions a second, as before.
- **Fades** (0x453B60 -> `hook_vbwait`): each step of a palette fade (0x453898)
  first polls DirectDraw GetVerticalBlankStatus in a tight loop (0x453B60..7D),
  and the DelphiX wrapper (0x44FE4C) turns every result into an error string
  (0x44F590 -> 0x450DD4, LStrFromString -> Move). Under cnc-ddraw this spun the
  main thread: fades ran at 40-48 fps and 96% CPU (sampled: Move 0x402820 and
  the wrapper's string/finally code). With Lower CPU use the step is applied at
  once (jump to 0x453B7F); hook_idle still paces frames, and fade progress is
  GetTickCount-based, so it looks and lasts the same. Lower CPU off keeps the
  original wait. Measured with Change=10 (penguins/stars): 59% -> 25% of a core
  overall, 57-60 fps through the fades. It was the only GetVerticalBlankStatus
  caller.
- Test counters: `frame_count` (hook_idle) and `collide_count` follow the
  marker `FF98FRAMES\0` in the cave; read with ReadProcessMemory.
- Testing gotchas: full-screen test runs grab the user's screen and input (ask
  first, or when they're away). Windows' own screensaver starts after the
  user's timeout (60 s) and holds the "ff98" mutex, so test copies then quit at
  once; keep the system awake (SetThreadExecutionState with ES_DISPLAY_REQUIRED;
  in PowerShell pass the flags as [uint32]) during long runs.

## Number of characters, Let them wander, Defaults

- **Why counting doesn't work.** Each scene builder tries far more characters than fit: width/2 (mixed, angels, penguins, stars, teddy bears) or width/4 (holly) at random places. The overlap check (0x457644..0x45819F, full rectangle overlap) looks as if it gives each up to 10 random spots, but the flag in `bl` is set once (0x457652) and the retry jumps back after that (0x458212 → 0x457659), so a first overlap always ends in rejection. The rejected character stays in the list, hidden, at a last random spot, and blocks later ones there. That original bug leaves larger gaps than a working retry would. Measured in the 640 x 480 preview: 320 tries → about 30 angels, 21 stars, 12 teddy bears shown, and 80 tries showed about the same. So the screen always fills to the same density.
- **Amount** (REG_DWORD 0..6, default 3): the 44 width/height calls (0x4541DC / 0x454194) inside that check go through `scaled_width` / `scaled_height` (entries 0x57F096 / 0x57F0A5), which scale them by sqrt(100/p) for p = 40, 55, 75, 100, 125, 150, 200. At 3 they return the originals, so the check is unchanged. The retry code after 0x45819F still uses the real sizes. Holly tries too few to fill a tighter spacing, so above 100 % it also tries p % as many (0x4586B5 → `count_holly`, 0x57F09B). Preview coverage: angels 1.2 % / 8.9 % / 18.7 % at Fewer / middle / More (before the lowest steps were softened from 25 %).
- **Rejected characters cost nothing at run time:** they stay in the list inactive, and `fast_collide` skips inactive ones.
- **Wander** (REG_DWORD 0/1, default 0): the generic move routine (0x4550D0; Self = ebx, elapsed ms at [esp+8]) is hooked at 0x455115 → `hook_wander` (0x57F0A0). With Wander on, each moving character (direction byte 1/2 at +0x98 across, +0xA8 up/down) reverses one axis with probability elapsed/5000 per move, so about every 5 s. Snow (handler 0x4565C8) is left alone, and stars keep their vertical bounce (handler 0x459414).
- **Angels and the mixed scene don't move by themselves:** they hover while the view drifts, with direction 0. With Wander on, their builders' overlap call (0x4584DB, 0x458688 → `wander_start`, 0x57F0AA) gives each a random direction, a speed of Random(10) + (Speed+1) x 10 (via 0x454060), and holly's edge handler 0x458B84 (+0x68, scene at +0x6C), which bounces any character off its scene's picture edges.
- **Measured in the preview** (6 s): 12–45 direction changes per scene with Wander on, 0 with it off; 60 fps either way. Angels and the mixed scene stay on screen after 30 s.
- **Defaults button** (`btnDefaults`, the last component; all IDX_ values moved up by one): placed and wired in `place_defaults` when the options page shows, with the row now Info 15, Defaults 97, OK 179, Cancel 261. `on_defaults` sets every control to what a fresh install's Settings window shows. With nothing saved, the original keeps each control's DFM value (Change 30, Speed 2, Snow 2, Random Play ticked) and selects the current DirectDraw mode in Display Mode (FormCreate 0x469C94..0x469D08); `on_defaults` finds "W x H" of the current mode with CB_FINDSTRINGEXACT. The playlist is cleared with Items.Clear (VMT +0x40, as btnNewClick). Nothing is written until OK. The screensaver itself, with no Width/Height saved, runs 640 x 480; after OK it runs at the mode shown, just as a 1998 install did after its first OK.
- **Collision loop, faster still.** At "More" across both displays, stars and penguins fell to 40 fps at a full core, and stars at the middle setting already took 53–57 %. The pair test 0x454AD8 rebuilds both rectangles (0x4541A4) for every corner it checks. `fast_collide` now does the following, with the previous loop kept as `fast_collide_plain` for lists over RECT_CAP (4096):
  - once a frame, lists the switched-on sprites in list order and caches their rounded rectangles;
  - visits the same pairs in the same order;
  - runs the original handler check and pair test only when two rectangles are within 2 pixels. The test is only true for overlapping rectangles, and rounding differs by at most 1 pixel.
  - The bump reactions (stars 0x4593A8, penguins 0x458E94) use TList.IndexOf/Exchange to swap the two sprites' places, and penguins push the pair apart. They touch only those two, so both cache entries are refreshed after each reaction.
  - Preview bump counts match the old loop within run-to-run spread (penguins 629–1482 vs 779–1369 per 6 s).
  - Span, both displays, 60 fps throughout:

    | Run | CPU |
    |---|---|
    | Stars, middle | 15–19 % (was 53–57 %) |
    | Stars, More | 25–30 % (was 100 %, 40 fps) |
    | Penguins, More | 24–29 % |
    | Mixed, More + wander | 24–25 % |
    | Holly, More + wander | 44–47 % (twice the sprigs to draw) |
- **Holly's own scene and the rotation (after 1.6.2).** The original's next-scene choice (0x4575DF) and its random first scene (0x4566CA) both pick Random(6) and reject scene 2, holly's, which it shows only behind the start-up logo; holly sprigs do appear in the mixed scene (picture 1 of Random(5) at 0x458374). `load_scenes` now leaves holly's own scene out of the list unless holly is the only character ticked, so all five ticked is exactly the original rotation, and holly with others appears in the mix. Preview check: 12 starts with all five and 12 with penguins + holly never began on holly's own scene (94–96 % black); holly alone always did.
- **"Invalid floating point operation" crash (1.6.2 and 1.6.3, fixed in 1.6.4).** `cache_rect` converted positions with a 32-bit `fistp`. A teddy bear that drifts off the bottom is restarted above the top by 0x459891, which computes 0 - height unsigned and loads it as a 64-bit integer, so y becomes 4294967073 instead of -223. That doesn't fit 32 bits, and Delphi leaves invalid-operation exceptions switched on. The teddy keeps the bad position, so every later frame failed too, and the error boxes nested until uxtheme.dll crashed (0xC000041D at uxtheme+0x305EE, the only part Event Viewer shows).
  - Fix: use the program's own 64-bit Round (0x402950) and keep the low half, exactly as the original rectangle routine 0x4541A4 does.
  - Test: one teddy placed past the bottom edge. 1.6.3 failed on every frame from then on; the fix handled about 13,000 such positions in three copies with no failures.
  - **The preview hides this kind of error.** Its loop catches every exception (0x46AC48) and only acts on "Surface Lost", so a preview that keeps running doesn't prove there were no errors. Count entries and exits of the patched code instead.
  - To run several previews at once for a test, give each copy its own mutex names ("ff98" at 0x46AF14 and "ff98 preview" in the cave).
- **One version number (after 1.6.4).** The About box (Settings > Info, form TFRMINFO) kept the original's "Version 1.6" whatever the release. The version now lives only in the `VERSION` file. `tools/build.pl` writes it into the About box (the form is stored in `.ff98`, like TFRMCONFIGURE, and the label re-centred), and `installer/build_installer.ps1` uses it for the installer's file name, window, file details, manifest and Apps-list entry. The installer build stops if `build/Festive Fun 98.scr` has a different version. To change version: edit `VERSION`, run both build steps, copy the build to `dist/`, and add a "Changes in" section to README.md. Checked with 1.6.4 and a made-up 1.10.12.
- **Spread out evenly** (`Spread`, REG_DWORD 0/1, default 0; chkSpread, last child of gbScene, so the IDX_ values before it went up by one). The overlap check still decides how many characters are shown, so Amount works as before. Its start (0x457644 -> `hook_place`, 0x57F0AF) marks the scene; `fast_collide` then calls `spread_step` once a frame for that layer.
  - Layout, before the scene's first frame: each shown character goes in the emptiest of 24 random spots (largest gap to those already placed). 0-31 ms for up to 1,560 characters.
  - Pushes: each character is pushed from neighbours within 2 x the average spacing, at most 20 x (Speed + 1) px/s on top of its own drift; a sixteenth of them are recalculated each frame. Characters that only hover (angels, mixed, Wander off) are not pushed. A star's bounce height (+0x84) moves with it. Strength and reach were chosen with a simulation; a reach of 3 x made things worse.
  - Not used for the start-up logo scene, or when a scene lists over RECT_CAP (4096) sprites. Holly's four-way mirror symmetry is lost with it on.
  - **Two original faults it works around, only when on.** (1) Teddy bears: a downward one restarts at 2^32 - 223 (0x459891) and is switched off again at once, for ever, so the scene empties; `hook_teddy_y` / `hook_teddy_x` (0x57F0B4 / 0x57F0B9) sign-extend it and pick the emptiest place along the edge. (2) Penguins' bumps can push one right off the side, where it is switched off for good (419 -> 401 in two minutes); pushes keep them inside.
  - Measured in previews of a 4480 x 1440 picture: typical largest empty circle on a 2560 x 1440 screen after 2 minutes, off -> on: angels 388 -> 259 px, penguins 580 -> 367, teddy bears 595 or 1,033 (up or down) -> 379-397, holly 341 -> 241; mixed 317 and stars 402 with it on. 60 fps; entries = exits in all 14 runs with it on. CPU unchanged for penguins and stars; 1,560 holly with wander 21 % -> 28 % of a core.
- **Shooting stars (1.6.5, fixed in 1.6.6).** With Spread on, `spread_move` let a star's bounce height (+0x84) reach H - h. The original only uses Random(H - h), so at most H - h - 1. On the edge itself, a star falling to within half a pixel isn't yet at its bounce height, but Round(y) >= H - h, so the edge check in the star handler (0x459588) sets its direction to up without touching its acceleration. It then speeds up all the way to the top, is turned round there, and speeds down again. Now limited to H - h - 1.
  - Test: every star's position and speed read every 25 ms for 150 s. Spread off: never more than 164 px above its bounce height. 1.6.5 with Spread on: 2,831-2,868 px (the whole scene) in all six runs, with or without Wander. Fixed, ten runs at Speed 0, 2 and 4: 494 / 164 / 98 px, the same as with Spread off, although 30-76 stars a run reached the lowest bounce height allowed. A few stars (0-6 a run) still bounce right off the top and are switched off, as the original does with ones placed there.
- **Opening logo's holly (1.6.6).** The original builds that scene in fours: each holly and its mirror images across and down (0x4586C7..0x458AE7), which then move as one pattern. `splash_active` is cleared as soon as the scene is built, so `hook_wander` still turned each one at random while it was showing, and Amount changed the number. Now `splash_showing` (set in `hook_nextscene`, cleared when the next scene is built) keeps Wander off it, and `scale_size` / `count_holly` ignore Amount while it is built. Holly's own scene uses the same builder, so `scatter_holly` (from `hook_logo`) gives each holly its own place and directions there.
  - Test: previews made to show the logo scene (0x4566B7 jump removed), checking each holly for its mirror images at 2, 40 and 100 s. Before: 100 % mirrored with the defaults, 0 % with Wander, 884 holly at More. After: 100 % in all eight combinations, 412-472 holly (436 with the old defaults). Holly's own scene: 0 %.
  - One picture across all displays: the pattern was also centred 960 px from the logo (see the logo entry above). Test with a 4480 x 1440 picture and the main display's offset set by hand, for holly on the main display mirrored around the logo: before 0 %, after 100 % with offsets 960,0 / -960,0 / 1280,180 / 0,0.
  - Two displays side by side in one picture: each has its own pattern. `pattern_axis` (end of the span part of `multi_setup`) sets `pat_d` = the distance across between the middle of the main display and that of the nearest display beside it (0 = none, e.g. one display, other Multiple Displays choices, or displays above each other: then the original's own movement is used). `pattern_setup` (from `hook_logo`) takes over the scene's holly sprites and stops their own movement; `pattern_step` (from `fast_collide`) moves them. Mirroring across around two middles repeats every 2 x pat_d, so each of a four's images is shown at every repeat that falls in the picture. Up and down, everything is mirrored around the logo's height, so on a display set lower or higher the pattern's middle isn't that display's middle. With three or more displays only evenly spaced ones all match. `hook_switch` clears `pat_world` before the next scene is built.
  - Tested in previews with the display layout set by hand, at 2 and 45 s: 4480 x 1440 with the second display on the left or right, a narrow one, three in a row, a bigger one beside a small main one, above each other, Speed 4. Holly mirrored left-right around each display's middle and top-bottom around the logo: 100 % every time; largest step between readings 5.1 px, no jumps. Scene changes, with a test copy calling the scene builder 0x457370 every 4 s (previews have no scene timer and no palette to fade): six layouts and settings, four of them about 19 changes each, no crash, pattern only in the logo scene, later scenes centred. The fade itself and the real full-screen run were not covered.
- **Holly's own scene takes turns too (1.6.7).** `Holly Turn` (REG_DWORD 0/1, default 0; chkHollyTurn, after chkSpread, a fourth row in gbScene at Top 90, which grew from 92 to 114; gbBackground and gbVolume moved down to Top 579, GROW 279; IDX_chkHollyTurn 8 and the IDX_ values before it went up by one). `load_scenes` adds scene 2 (built without the logo, holly scattered by `scatter_holly`) for holly when it is ticked alone, as before, or when `Holly Turn` is set. Settings: loaded in `hook_cfgcreate`, saved in `hook_save`, unticked by Defaults, and greyed out by `update_change_enabled` unless Show is 2 (several characters, not together) with holly ticked. `scene_total` already counted holly, so Change Every's greying is unchanged.
  - Test, show (previews changing scene every 2 s through 0x457370): all five with it on: holly's own scene 4 of 26, logo once at the start; all five off: never; holly + penguins on: 11 of 26 with the mixed and penguin scenes; no holly, on: never; together, on: the mixed scene only; holly alone: its scene only. Never the same scene twice running.
  - Test, Settings: fresh: unticked and enabled; ticking and OK saves 1 and leaves the other settings at their defaults; greyed with Holly unticked, with Keep them together and with holly alone, enabled again when undone; Defaults unticks it (Cancel keeps the saved 1, OK saves 0). No window left disabled.
- **Default settings check (1.6.7).** Each hook reviewed: with a fresh install's settings every new feature takes its original path (Wander, Spread, Amount 3 = scale 1000 and holly count 100 %, Background Original, Multiple Displays main only so no logo offset or two-display pattern, all five characters so the original five scenes, Snow 2 = 250 flakes, Volume 10 = full). Scene choice: uniform over the other four of the five scenes, as the original's Random(6) skipping 2 and the current one; the mixed scene's Random(5) has its pictures in another order, with the same odds. A test build counting every non-original path, four previews from no settings at all, 103 scenes over 62 s: none taken; holly's own scene only as the start-up logo; scenes 19-21 each; never the same twice running. Differences that remain by design: cnc-ddraw drawing, about 60 frames a second (motion is timed by the clock), the faster collision pass (same pairs and results), fades without busy-waiting, and the preview's own lock.
