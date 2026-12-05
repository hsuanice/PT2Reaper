--[[
@description hsuanice_Pro Tools Big Counter
@version 26.1205.1850
@author hsuanice
@noindex
@changelog
  - Release: shows or hides the Big Clock (REAPER action 40378) (tested in REAPER and Pro Tools).
  - Full history: Changelogs/ in the repository (https://github.com/hsuanice/PT2Reaper/tree/master/Changelogs)
@about
  Replicates Pro Tools: **Big Counter**
  (PT key: Command+Numpad 3)

  Shows or hides the REAPER Big Clock.

  - Tags : Window, Transport
  Built with AI: written with Claude Code (Anthropic); designed and tested by hsuanice.
@links
  https://forum.cockos.com/showthread.php?p=2910884#post2910884
--]]

reaper.Main_OnCommand(40378, 0) -- View: Show big clock plus window
reaper.defer(function() end) -- no undo point (window only)
