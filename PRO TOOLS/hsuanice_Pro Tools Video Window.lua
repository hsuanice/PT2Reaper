--[[
@description hsuanice_Pro Tools Video Window
@version 26.1205.1850
@author hsuanice
@noindex
@changelog
  - Release: shows or hides the video window (REAPER action 50125) (tested in REAPER and Pro Tools).
  - Full history: Changelogs/ in the repository (https://github.com/hsuanice/PT2Reaper/tree/master/Changelogs)
@about
  Replicates Pro Tools: **Video Window**
  (PT key: Command+Numpad 9)

  Shows or hides the REAPER video window.

  - Tags : Window, Video
  Built with AI: written with Claude Code (Anthropic); designed and tested by hsuanice.
@links
  https://forum.cockos.com/showthread.php?p=2910884#post2910884
--]]

reaper.Main_OnCommand(50125, 0) -- Video: Show/hide video window
reaper.defer(function() end) -- no undo point (window only)
