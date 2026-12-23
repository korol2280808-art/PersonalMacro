# PersonalMacro 0.2

**Current source version: 0.2**

A Windows macro recorder, player, and auto-clicker for Roblox and other games. Built with **AutoHotkey v2**.

The project is developed with help from ChatGPT. Bugs may still occur. If you find an issue or have a suggestion, report it on Discord: **lordoffailure**. Replies may take some time, but reported problems will be reviewed.

## Features

- Records keyboard input, mouse buttons, and relative mouse movement through Windows Raw Input.
- Keeps recorded input events in their original timing and order.
- Captures the cursor position when recording starts and restores that starting position before playback.
- Plays macros with adjustable speed from **x1 to x100**.
- Supports a configurable repeat count or infinite playback.
- Supports pause and resume; held inputs are released while paused and restored on resume.
- Provides configurable hotkeys for recording, playback, pause/resume, emergency stop, and the auto-clicker.
- Includes an auto-clicker with an adjustable rate from **1 to 1000 clicks per second (CPS)** and timing diagnostics.
- Saves, loads, renames, and deletes macros in a built-in macro library.
- Includes a manual macro creator for building simple action sequences.
- Stores settings and macros locally on the computer.

## Requirements

- Windows
- [AutoHotkey v2](https://www.autohotkey.com/)

The application uses Windows low-level keyboard and mouse hooks and Raw Input to capture input. Windows may show security prompts depending on system settings.

## Run

1. Install **AutoHotkey v2**.
2. Download `PersonalMacro.ahk` from this repository.
3. Double-click the file to run it with AutoHotkey v2.

## Default hotkeys

| Action | Default key |
|---|---|
| Start / stop recording | F12 |
| Start / stop playback | F11 |
| Pause / resume playback | F10 |
| Emergency stop | F8 |
| Toggle auto-clicker | F9 |

Hotkeys can be changed in the application's **OPTIONS** settings. The auto-clicker hotkey can be changed from its main panel.

## Where data is saved

Macros are stored locally in:

`%AppData%\\PersonalMacro\\Macros`

Settings are stored locally in:

`%AppData%\\PersonalMacro\\settings.ini`

Macros and settings are not automatically uploaded to GitHub.

## Notes and limitations

- Relative mouse movement is captured through Raw Input. Absolute-coordinate devices, such as some tablets and touch devices, may not be captured in the same way.
- Mouse wheel scrolling is not currently recorded.
- The repository contains AutoHotkey source code; no prebuilt executable is included.
- The current version has not yet been confirmed through a full runtime test on a clean Windows installation. Please report any problems through Discord.

## License

This project is distributed under the MIT License. See [LICENSE](LICENSE).
