# hsuanice_Pro Tools Hide All Floating Windows.lua — Changelog

hsuanice_Pro Tools Hide All Floating Windows

## 26.1205.2003pre1

- Fix: own toggle that looks at the windows really open on every press (REAPER's "Toggle show all floating windows" could close only one window right after showing them again).
- Fix: every hidden window is remembered (not only the last one), so toggling never loses windows.
- Fix: windows in a docker (docked in the main window or in a floating docker) are never touched.
- Fix: after showing the windows again, the keyboard focus goes back to the main window.
- New: every floating window is toggled (script windows too), except the mixer and the video window.
- New: works while an FX window has the keyboard focus (the Pro Tools Background Helper catches the key there).
- Fix: floating REAPER windows (Region/Marker Manager, Actions...) are toggled: a floating window is told from a docked one by being a top-level window (on macOS its parent is the main window).
- Fix: pressing again quickly never asks "terminate instances or new instance".

## 26.1205.2000pre1

- Fix: own toggle that looks at the windows really open on every press (REAPER's "Toggle show all floating windows" could close only one window right after showing them again).
- Fix: every hidden window is remembered (not only the last one), so toggling never loses windows.
- Fix: windows in a docker (docked in the main window or in a floating docker) are never touched.
- Fix: after showing the windows again, the keyboard focus goes back to the main window.
- New: every floating window is toggled (script windows too), except the mixer and the video window.
- New: works while an FX window has the keyboard focus (the Pro Tools Background Helper catches the key there).
- Fix: floating REAPER windows (Region/Marker Manager, Actions...) are toggled: a floating window is told from a docked one by being a top-level window (on macOS its parent is the main window).
- Fix: pressing again quickly never asks "terminate instances or new instance".

## 26.1205.1956pre1

- Fix: own toggle that looks at the windows really open on every press (REAPER's "Toggle show all floating windows" could close only one window right after showing them again).
- Fix: every hidden window is remembered (not only the last one), so toggling never loses windows.
- Fix: windows in a docker (docked in the main window or in a floating docker) are never touched.
- Fix: after showing the windows again, the keyboard focus goes back to the main window.
- New: every floating window is toggled (script windows too), except the mixer and the video window.
- New: works while an FX window has the keyboard focus (the Pro Tools Background Helper catches the key there).
- Fix: floating REAPER windows (Region/Marker Manager, Actions...) are toggled: a floating window is told from a docked one by being a top-level window (on macOS its parent is the main window).
- Debug: temporary log in <REAPER resource path>/PT2Reaper_windows_debug.log (pre-release only).

## 26.1205.1954pre1

- Fix: own toggle that looks at the windows really open on every press (REAPER's "Toggle show all floating windows" could close only one window right after showing them again).
- Fix: every hidden window is remembered (not only the last one), so toggling never loses windows.
- Fix: windows in a docker (docked in the main window or in a floating docker) are never touched.
- Fix: after showing the windows again, the keyboard focus goes back to the main window.
- New: every floating window is toggled (script windows too), except the mixer and the video window.
- New: works while an FX window has the keyboard focus (the Pro Tools Background Helper catches the key there).
- Fix: floating REAPER windows (Region/Marker Manager, Actions...) are toggled: a floating window is told from a docked one by being a top-level window (on macOS its parent is the main window).

## 26.1205.1920pre1

- Fix: own toggle that looks at the windows really open on every press (REAPER's "Toggle show all floating windows" could close only one window right after showing them again).
- Fix: every hidden window is remembered (not only the last one), so toggling never loses windows.
- Fix: windows in a docker (docked in the main window or in a floating docker) are never touched.
- Fix: after showing the windows again, the keyboard focus goes back to the main window.
- New: every floating window is toggled (script windows too), except the mixer and the video window.
- New: works while an FX window has the keyboard focus (the Pro Tools Background Helper catches the key there).

## 26.1205.1903pre1

- Fix: own toggle that looks at the windows really open on every press (REAPER's "Toggle show all floating windows" could close only one window right after showing them again).
- Fix: every hidden window is remembered (not only the last one), so toggling never loses windows.
- Fix: windows in a docker (docked in the main window or in a floating docker) are never touched.
- Fix: after showing the windows again, the keyboard focus goes back to the main window, so the next press is not caught by the last FX window opened.

## 26.1205.1858pre1

- Fix: own toggle that looks at the windows really open on every press (REAPER's "Toggle show all floating windows" could close only one window right after showing them again).
- Fix: every hidden window is remembered (not only the last one), so toggling never loses windows.
- Fix: windows in a docker (docked in the main window or in a floating docker) are never touched.

## 26.1205.1851pre1

- Fix: own toggle that looks at the windows really open on every press (REAPER's "Toggle show all floating windows" could close only one window right after showing them again).

## 26.1205.1535pre1

- New: hides all floating windows, again shows them (REAPER action 41077).

