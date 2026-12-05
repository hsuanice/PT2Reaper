--[[
@description hsuanice_Pro Tools Hide All Floating Windows
@version 26.1205.1535pre1
@author hsuanice
@noindex
@changelog
  - New: hides all floating windows, again shows them (REAPER action 41077).
  - Full history: Changelogs/ in the repository (https://github.com/hsuanice/PT2Reaper/tree/master/Changelogs)
@about
  Replicates Pro Tools: **Hide All Floating Windows**
  (PT key: Command+Option+Control+W)

  Hides every floating window; pressing it again shows them again (Pro Tools). Uses REAPER's
  "Toggle show all floating windows (except mixer)".

  - Tags : Window
  Built with AI: written with Claude Code (Anthropic); designed and tested by hsuanice.
@links
  https://forum.cockos.com/showthread.php?p=2910884#post2910884
--]]

reaper.Main_OnCommand(41077, 0) -- Toggle show all floating windows (except mixer)
reaper.defer(function() end) -- no undo point (window only)
