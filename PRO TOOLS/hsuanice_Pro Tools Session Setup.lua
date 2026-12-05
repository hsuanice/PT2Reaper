--[[
@description hsuanice_Pro Tools Session Setup
@version 26.1205.1535pre1
@author hsuanice
@noindex
@changelog
  - New: opens Project Settings (REAPER action 40021).
  - Full history: Changelogs/ in the repository (https://github.com/hsuanice/PT2Reaper/tree/master/Changelogs)
@about
  Replicates Pro Tools: **Session Setup**
  (PT key: Command+Numpad 2)

  Opens the REAPER Project Settings window (sample rate, frame rate, timecode start...).

  - Tags : Window, Setup
  Built with AI: written with Claude Code (Anthropic); designed and tested by hsuanice.
@links
  https://forum.cockos.com/showthread.php?p=2910884#post2910884
--]]

reaper.Main_OnCommand(40021, 0) -- File: Project settings...
reaper.defer(function() end) -- no undo point (window only)
