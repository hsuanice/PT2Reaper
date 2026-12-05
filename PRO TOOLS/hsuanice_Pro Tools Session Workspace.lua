--[[
@description hsuanice_Pro Tools Session Workspace
@version 26.1205.1850
@author hsuanice
@noindex
@changelog
  - Release: shows or hides the Media Explorer (REAPER action 50124) (tested in REAPER and Pro Tools).
  - Full history: Changelogs/ in the repository (https://github.com/hsuanice/PT2Reaper/tree/master/Changelogs)
@about
  Replicates Pro Tools: **Session Workspace**
  (PT key: Option+O)

  Shows or hides the REAPER Media Explorer, the closest thing to the Pro Tools Workspace
  (browse files and sound libraries, audition, import).

  - Tags : Window, Import
  Built with AI: written with Claude Code (Anthropic); designed and tested by hsuanice.
@links
  https://forum.cockos.com/showthread.php?p=2910884#post2910884
--]]

reaper.Main_OnCommand(50124, 0) -- Media explorer: Show/hide media explorer
reaper.defer(function() end) -- no undo point (window only)
