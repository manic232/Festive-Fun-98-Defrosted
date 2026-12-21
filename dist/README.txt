Festive Fun '98 Defrosted for Windows 10/11
===========================================
Festive Fun '98 Defrosted is the original Festive Fun '98 (Zoo Software
Solutions, 1998), patched to run on modern Windows. It is a free, unofficial
fan update: it is not made, supported or endorsed by Zoo Software Solutions,
and Festive Fun '98 is (c) 1998 Zoo Software Solutions. Please don't sell it.
If you hold the rights to Festive Fun '98 and would like this taken down,
please open an issue on the project's GitHub page and it will be removed.

Install:   right-click Install.ps1 > Run with PowerShell
           (or: powershell -ExecutionPolicy Bypass -File Install.ps1)
           It copies everything to %LOCALAPPDATA%\Programs\Festive Fun 98, makes
           it your screensaver and opens Screen Saver Settings.
Uninstall: powershell -ExecutionPolicy Bypass -File Uninstall.ps1
           (add -RemoveSettings to also forget your Festive Fun settings)

What's new in Settings
  Splash Screens : [ ] Skip at start-up   - begin on a random scene instead of
                                            the Zoo Software logo
                   [ ] Skip in Settings   - open straight on the options page
Display Mode lists every mode your graphics card offers, including widescreen.
The picture always fills the screen and keeps its shape. Higher modes show more
of each scene with smaller sprites, and lower modes show bigger ones.
"Native (automatic)", at the top of the list, always uses the main display's
own resolution, read each time the screensaver starts (so a new monitor needs
no change).
Multiple Displays :
  Main display only            - the original behaviour, at the Display Mode
  Each display                 - its own show on every display, each at its
                                 native resolution
  One picture across all       - one big picture spanning every display, at
  displays                       native resolution
                                 (the opening logo is centred on the main
                                 display)
Change Every ... seconds: type any number from 10 to 999, or use the
arrows (steps of 5). It is greyed out when it would have no effect: only one
scene to show (see Characters) with "Skip at start-up" ticked.
Snow: six steps from None (no snow at all) to More. The original five amounts
are unchanged.
Characters :
  Tick the characters you want: Angels, Penguins, Stars, Teddy bears, Holly
  (at least one stays ticked).
  One character      - its own scene, which never changes
  Several            - their own scenes and a scene with them all mixed,
                       in turn
  Keep them together in one scene (tick box): only the scene with the ticked
  characters all mixed together, which never changes.
  Holly's own scene (the holly on black from behind the opening logo) is
  only used when Holly is the one character ticked; with others, the holly
  joins the mixed scene, as in the original. With everything ticked (and the
  tick boxes unticked) this is exactly the original rotation. The logo still shows
  first unless "Skip at start-up" is ticked. The holly behind the logo keeps
  its original mirrored pattern; the options below don't affect it.
  Fewer ... More (slider): how many characters are on screen, from about
  two in five of the original number to twice as many. The middle is the
  original. (Each scene fills the screen as far as its characters fit without
  overlapping; this changes how much room each one needs.)
  Let them wander (tick box): now and then each character changes direction,
  and angels and the mixed scene, which only hover in the original, drift
  about too. Off by default.
  Spread out evenly (tick box): the same number of characters, laid out
  evenly instead of at random, and gently nudged apart as they move so that
  no big gaps open up. Off by default, as in the original.
  Holly's own scene takes turns too (tick box): with Holly and other
  characters ticked, holly's own scene (without the logo) takes its turn
  with the others' scenes. Off by default, as in the original. Greyed out
  when it can't apply: Holly unticked, Holly alone, or "Keep them together".
Background :
  Original                                 - each scene's own, as in 1998
  Christmas tree, Ice, Starry sky, Red,    - that background behind any
  Black                                      characters, also while the
                                             scenes change. The opening logo keeps
                                             its black background.
  Random                                   - a different one of the five for
                                             each scene

Music Volume: Off to Max (the original was always at full volume). It sets
Festive Fun's own volume, as shown in Windows' Volume mixer.
Defaults (button): puts every setting back to how a freshly installed copy
shows it, as in 1998: your current screen mode, Change Every 30, Speed and
Snow in the middle, an empty playlist with Random Play ticked, both splash
screens shown, and every new option as in the original. Nothing is saved
until you click OK; Cancel undoes it.
Lower CPU use (always on, no setting needed):
  Draws about 60 frames a second, as the original did on 1998 screens, and
  rests in between, instead of drawing as fast as the computer can. The
  animation is just as smooth and at the same speed, with far less CPU use.
  This includes the small preview picture in Screen Saver Settings.
  The collision checks between characters are also faster in this version
  (with the same results), which matters most for one picture spanning several
  displays, and the fades between scenes no longer keep the computer busy
  waiting for the screen (they look and last exactly the same).

Multiple displays:
  Moving the mouse or pressing a key on any display ends them all. Only the
  main display plays music. With one display, "Each display" and "One picture"
  both run it at its native resolution, and "Main display only" uses Display
  Mode.

Files
  Festive Fun 98.scr               the screensaver (patched)
  FF98DD.DLL, ddraw.ini, Shaders\  cnc-ddraw 7.1 by FunkyFr3sh (MIT licence),
                                   used for the full-screen display. Edit
                                   ddraw.ini to change the scaling filter.
