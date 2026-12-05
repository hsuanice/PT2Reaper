--[[
@description hsuanice_Pro Tools Toggle Mix and Edit Windows
@version 26.1205.1850
@author hsuanice
@noindex
@changelog
  - Release: shows or hides the mixer (REAPER action 40078) (tested in REAPER and Pro Tools).
  - Full history: Changelogs/ in the repository (https://github.com/hsuanice/PT2Reaper/tree/master/Changelogs)
@about
  Replicates Pro Tools: **Toggle Mix and Edit Windows**
  (PT key: Command+Equals)

  Pro Tools switches between the Mix and the Edit window, each keeping its last size. Here the
  REAPER mixer is shown or hidden where it was last (docked or floating); the arrange view
  (the Edit window) stays.

  - Tags : Window, Mixer
  Built with AI: written with Claude Code (Anthropic); designed and tested by hsuanice.
@links
  https://forum.cockos.com/showthread.php?p=2910884#post2910884
--]]

reaper.Main_OnCommand(40078, 0) -- View: Toggle mixer visible
reaper.defer(function() end) -- no undo point (window only)
