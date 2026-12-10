![Screen Blackout](banner.png)

# Screen Blackout

Turn any of your monitors **pure black** with a single key press, and keep working on the others.

## Made for OLED and Mini-LED

Screen Blackout is designed first and foremost for **OLED** monitors, and also for **Mini-LED** ones. Both can show true black:

- **OLED:** black pixels switch off completely. A blacked-out OLED screen looks exactly like a monitor that's turned off. It also gives the panel a rest, which **reduces the risk of burn-in** from things that sit still on screen for hours, like taskbars, game HUDs, chat windows or a paused video.
- **Mini-LED:** with local dimming on, the backlight zones behind the black image dim right down, so the screen goes properly dark instead of glowing grey.

That makes it a quick alternative to switching a monitor off with its power button. Turning a monitor off often makes Windows shuffle your windows and icons onto the other screens. Screen Blackout doesn't, and the screen is back instantly.

On a regular LCD it still works, but black will glow slightly because the backlight stays on.

## How to use

1. Start **ScreenBlackout.bat**.
2. A big number appears in the middle of every screen.
3. Pick what to black out:

![Screen Blackout showing a number on each monitor](showcase.png)

| To do this… | Press | Or click |
|---|---|---|
| Black out one monitor | its number (**1**, **2**, **3**…) | the big number |
| Black out every monitor | **0** | **All monitors** |
| Black out several chosen monitors | **Ctrl + number** to tick each one, then **Enter** | right-click the boxes (or their checkboxes), then **Black out ticked** |
| Switch between black and white | **Space** | — |
| Cancel | **Esc** | — |

**Only one screen?** There's nothing to choose, so it goes black straight away. Press **Space** while it's black to switch to white and back.

When every screen is covered (with **0**, or by ticking them all), the mouse pointer is hidden too and comes back when you close it.

To bring a screen back, click on the black screen or press any key while it's focused. You can also right-click **Screen Blackout** in the taskbar and choose **Close window**.

> **Tip: pin it for quick access.** The first time you start it, Screen Blackout adds itself to the Start menu. Search for **Screen Blackout** in Start, right-click it and choose **Pin to taskbar** (or **Pin to Start**). The pinned shortcut always runs your `.bat`, so your settings and any updates are picked up automatically. If you move the `.bat` to another folder, start it once from the new place and the shortcut follows it.

## Good to know

- **Black or white.** Press **Space** to switch to white mode, which fills the screen with pure white instead. The boxes and the app icon turn light so you can see which mode you're in. Your last choice is remembered for next time. White mode doesn't help against OLED burn-in; use black for that.
- **First launch takes a few seconds.** Screen Blackout sets itself up the first time you run it. Every launch after that is close to instant.
- **Nothing to install.** Everything lives inside the single `.bat` file. It uses tools that already come with Windows.
- **Works on Windows 7 and newer** (7, 8, 8.1, 10 and 11). It should also work on Vista and XP but hasn't been tested there. XP also needs .NET Framework 2.0 or newer installed.
- **Speaks your language.** It follows your Windows language automatically: English, Spanish, French, German, Russian, Chinese, Japanese, Korean and more than 20 others.
- **Want a different language?** Open the `.bat` in Notepad and set `FORCE_LANG`, e.g. `set "FORCE_LANG=ja"`. You can also launch it with `--lang ja`.
- **Games:** if a game runs in *exclusive fullscreen*, Windows may not let anything appear on top of it. Switch the game to *borderless windowed* mode.
