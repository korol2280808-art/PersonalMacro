# PersonalMacro

**Current source version: 0.3**

A lightweight macro recorder and player for Roblox and other Windows games. Built with **AutoHotkey v2**.

I created this project with help from the free version of ChatGPT, so bugs may still occur. If you find an issue or have a suggestion, report it to me on Discord: **lordoffailure**. I may take some time to respond, but I'll try to fix reported bugs.

## Features

- Records keyboard input, mouse buttons, and raw relative mouse movement packets (dx/dy) with timing and packet order.
- Captures the cursor's screen position at REC start and returns to that anchor before playback.
- Replays every recorded relative mouse packet in order without dropping intermediate movement events.
- Plays recordings back with a speed multiplier from **x1 to x100**.
- Supports a configurable record, play, and pause hotkey.
- Saves, loads, plays, and deletes macros in a built-in macro library.
- Supports a chosen repeat count or infinite playback.
- Includes pause and resume controls.
- Ignores mouse clicks on the app's own windows while recording.

## Requirements

- Windows
- [AutoHotkey v2](https://www.autohotkey.com/)

This project uses Windows low-level keyboard and mouse hooks to capture input. Windows may show security prompts depending on your system settings.

## Run

1. Install AutoHotkey **v2**.
2. Download `PersonalMacro.ahk` from this repository.
3. Double-click the file to run it with AutoHotkey v2.

## Default hotkeys

| Action | Default key |
|---|---|
| Start / stop recording | F12 |
| Start / stop playback | F11 |
| Pause / resume playback | F10 |

You can change these keys in the **OPTIONS** windows.

## Where macros are saved

Recorded macros are stored locally in:

`%AppData%\PersonalMacro\Macros`

They are not automatically uploaded to GitHub.

## Notes and limitations

- Version 0.3 records relative raw mouse deltas. Absolute-coordinate devices (some tablets/touch devices) are not captured by the raw-movement recorder.
- Mouse wheel scrolling is not currently recorded.
- The repository provides AHK source scripts; no prebuilt executable is included.
- The project has not yet been runtime-tested on a clean Windows installation. Please report problems through Discord.

## License

This project is distributed under the MIT License. See [LICENSE](LICENSE).
