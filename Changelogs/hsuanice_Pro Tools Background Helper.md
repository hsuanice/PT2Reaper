# hsuanice_Pro Tools Background Helper.lua — Changelog

hsuanice_Pro Tools Background Helper

## 26.1205.2021pre1

- New: catches Hide All Floating Windows (Command+Option+Control+W) while an FX window has the keyboard focus.
- Fix: FX chain windows are recognised also when REAPER reports the focused FX a moment after the click (looked up again every 0.1 s).
- Fix: the focused FX window no longer closes itself first: W is kept from it while Command+Option+Control are held over it, and everything toggles together.
- Fix: also when the key closes the focused FX window at once (it is remembered for 0.5 s), and floating plug-in windows are recognised by their window, parent or title.
- Fix: no second toggle right after the windows come back (the shortcut's own run is seen up to 0.5 s back; only a real FX window in front counts).

## 26.1205.2016pre1

- New: catches Hide All Floating Windows (Command+Option+Control+W) while an FX window has the keyboard focus.
- Fix: the focused FX window no longer closes itself first: W is kept from it while Command+Option+Control are held over it, and everything toggles together.
- Fix: also when the key closes the focused FX window at once (it is remembered for 0.5 s), and floating plug-in windows are recognised by their window, parent or title.
- Fix: no second toggle right after the windows come back (the shortcut's own run is seen up to 0.5 s back; only a real FX window in front counts).

## 26.1205.2005pre1

- New: catches Hide All Floating Windows (Command+Option+Control+W) while an FX window has the keyboard focus.
- Fix: also when the key closes the focused FX window at once (it is remembered for 0.5 s), and floating plug-in windows are recognised by their window, parent or title.
- Fix: no second toggle right after the windows come back (the shortcut's own run is seen up to 0.5 s back; only a real FX window in front counts).

## 26.1205.2003pre1

- New: catches Hide All Floating Windows (Command+Option+Control+W) while an FX window has the keyboard focus.
- Fix: no second toggle right after the windows come back (the shortcut's own run is seen up to 0.5 s back; only a real FX window in front counts).

## 26.1205.2000pre1

- New: catches Hide All Floating Windows (Command+Option+Control+W) while an FX window has the keyboard focus.
- Fix: no second toggle right after the windows come back (the shortcut's own run is seen up to 0.5 s back; only a real FX window in front counts).

## 26.1205.1956pre1

- New: catches Hide All Floating Windows (Command+Option+Control+W) while an FX window has the keyboard focus.
- Fix: no second toggle right after the windows come back (the shortcut's own run is seen up to 0.5 s back; only a real FX window in front counts).
- Debug: temporary log in <REAPER resource path>/PT2Reaper_windows_debug.log (pre-release only).

## 26.1205.1950pre1

- New: catches Hide All Floating Windows (Command+Option+Control+W) while an FX window has the keyboard focus.
- Fix: no second toggle right after the windows come back (the shortcut's own run is seen up to 0.5 s back; only a real FX window in front counts).

## 26.1205.1920pre1

- New: catches Hide All Floating Windows (Command+Option+Control+W) while an FX window has the keyboard focus.

