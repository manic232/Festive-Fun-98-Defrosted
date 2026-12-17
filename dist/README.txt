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
  With everything ticked this is the original rotation, plus Holly's own
  scene (the original only showed it behind the opening logo). The logo still shows
  first unless "Skip at start-up" is ticked.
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
