--[[
@description hsuanice_Pro Tools Memory Locations
@version 26.1205.1850
@author hsuanice
@noindex
@changelog
  - Release: shows or hides the Region/Marker Manager (REAPER action 40326) (tested in REAPER and Pro Tools).
  - Full history: Changelogs/ in the repository (https://github.com/hsuanice/PT2Reaper/tree/master/Changelogs)
@about
  Replicates Pro Tools: **Memory Locations**
  (PT key: Command+Numpad 5)

  Shows or hides the REAPER Region/Marker Manager (the Pro Tools Memory Locations window).

  - Tags : Window, Markers
  Built with AI: written with Claude Code (Anthropic); designed and tested by hsuanice.
@links
  https://forum.cockos.com/showthread.php?p=2910884#post2910884
--]]

reaper.Main_OnCommand(40326, 0) -- View: Show region/marker manager window
reaper.defer(function() end) -- no undo point (window only)
