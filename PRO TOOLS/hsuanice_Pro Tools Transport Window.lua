--[[
@description hsuanice_Pro Tools Transport Window
@version 26.1205.1850
@author hsuanice
@noindex
@changelog
  - Release: shows or hides the transport (REAPER action 40259) (tested in REAPER and Pro Tools).
  - Full history: Changelogs/ in the repository (https://github.com/hsuanice/PT2Reaper/tree/master/Changelogs)
@about
  Replicates Pro Tools: **Transport Window**
  (PT key: Command+Numpad 1)

  Shows or hides the REAPER transport where it was last (docked or floating).

  - Tags : Window, Transport
  Built with AI: written with Claude Code (Anthropic); designed and tested by hsuanice.
@links
  https://forum.cockos.com/showthread.php?p=2910884#post2910884
--]]

reaper.Main_OnCommand(40259, 0) -- View: Toggle transport visible
reaper.defer(function() end) -- no undo point (window only)
