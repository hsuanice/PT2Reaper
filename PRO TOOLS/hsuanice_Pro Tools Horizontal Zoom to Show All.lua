--[[
@description hsuanice_Pro Tools Horizontal Zoom to Show All
@version 26.1205.1230
@author hsuanice
@noindex
@changelog
  - Release: zooms horizontally to the whole session, keeps the waveform zoom (tested in REAPER and Pro Tools).
  - Full history: Changelogs/ in the repository (https://github.com/hsuanice/PT2Reaper/tree/master/Changelogs)
@about
  Replicates Pro Tools: **Horizontal Zoom to Show All**
  (PT keys: Command+Control+[, Option+Control+A)

  Zooms like Zoom To Show All (horizontally only): the whole session fills the arrange
  view; track heights are not changed. Unlike Zoom To Show All the waveform zoom is kept.

  Self-contained: runs hsuanice_Pro Tools Zoom To Show All.lua (same folder).
  - Tags : Zoom
  Built with AI: written with Claude Code (Anthropic); designed and tested by hsuanice.
@links
  https://forum.cockos.com/showthread.php?p=2910884#post2910884
--]]

local DIR = debug.getinfo(1, 'S').source:match('^@(.*[/\\])') or ''
PT2R_HORIZONTAL_ONLY = true -- read (and cleared) by Zoom To Show All
dofile(DIR .. 'hsuanice_Pro Tools Zoom To Show All.lua')
