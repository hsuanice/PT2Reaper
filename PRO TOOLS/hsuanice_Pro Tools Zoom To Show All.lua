--[[
@description hsuanice_Pro Tools Zoom To Show All
@version 26.1205.1230
@author hsuanice
@noindex
@changelog
  - Release: zooms horizontally to the whole session and resets the waveform zoom (tested in REAPER and Pro Tools).
  - Full history: Changelogs/ in the repository (https://github.com/hsuanice/PT2Reaper/tree/master/Changelogs)
@about
  Replicates Pro Tools: **Zoom To Show All**
  (PT key: Option+A)

  Zooms horizontally so the whole session (project start to the end of the last item /
  marker) fills the arrange view, with a small margin after the end (4 % of the length).
  Track heights are not changed; the waveform zoom (REAPER: peaks display zoom) is reset
  (Pro Tools). Empty project: only the waveform zoom is reset.
  Horizontal Zoom to Show All (Command+Control+[, Option+Control+A) zooms the same way but
  keeps the waveform zoom.

  - Tags : Zoom
  Built with AI: written with Claude Code (Anthropic); designed and tested by hsuanice.
@links
  https://forum.cockos.com/showthread.php?p=2910884#post2910884
--]]

local r = reaper
local MARGIN = 0.04 -- of the session length, after the end

local CMD_RESET_PEAKS_ZOOM = 42449 -- Peaks: Reset peaks display zoom for project

-- Horizontal Zoom to Show All runs this file with PT2R_HORIZONTAL_ONLY set: no waveform zoom reset
local horizontal_only = PT2R_HORIZONTAL_ONLY
PT2R_HORIZONTAL_ONLY = nil
if not horizontal_only then r.Main_OnCommand(CMD_RESET_PEAKS_ZOOM, 0) end

local len = r.GetProjectLength(0)
if len > 0 then
  r.GetSet_ArrangeView2(0, true, 0, 0, 0, len * (1 + MARGIN))
  r.UpdateArrange()
end
r.defer(function() end) -- no undo point (zoom is not undoable in Pro Tools either)
