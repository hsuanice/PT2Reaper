--[[
@description hsuanice_Pro Tools Close All Plugin, Panner, and Mic Pre Windows
@version 26.1205.1850
@author hsuanice
@noindex
@changelog
  - Release: closes every floating FX window and FX chain window (tracks, master, input / monitoring FX, item takes) (tested in REAPER and Pro Tools).
  - Full history: Changelogs/ in the repository (https://github.com/hsuanice/PT2Reaper/tree/master/Changelogs)
@about
  Replicates Pro Tools: **Close All Plugin, Panner, and Mic Pre Windows**
  (PT key: Command+Option+W)

  Closes every open plug-in window: the floating FX windows and the FX chain windows of all
  tracks (master included), their input FX (and the master's monitoring FX), and the takes of
  all items. Other windows (mixer, transport, video...) stay. Not a toggle (Pro Tools).
  REAPER has no separate panner or mic pre windows.

  - Tags : Window, FX
  Built with AI: written with Claude Code (Anthropic); designed and tested by hsuanice.
@links
  https://forum.cockos.com/showthread.php?p=2910884#post2910884
--]]

local r = reaper
local REC = 0x1000000 -- input FX index offset (master track: monitoring FX)

local function close_track(tr)
  for i = 0, r.TrackFX_GetCount(tr) - 1 do
    if r.TrackFX_GetFloatingWindow(tr, i) then r.TrackFX_Show(tr, i, 2) end
  end
  for i = 0, r.TrackFX_GetRecCount(tr) - 1 do
    if r.TrackFX_GetFloatingWindow(tr, REC + i) then r.TrackFX_Show(tr, REC + i, 2) end
  end
  if r.TrackFX_GetChainVisible(tr) ~= -1 then r.TrackFX_Show(tr, 0, 0) end
  if r.TrackFX_GetRecChainVisible(tr) ~= -1 then r.TrackFX_Show(tr, REC, 0) end
end

local function close_take(take)
  for i = 0, r.TakeFX_GetCount(take) - 1 do
    if r.TakeFX_GetFloatingWindow(take, i) then r.TakeFX_Show(take, i, 2) end
  end
  if r.TakeFX_GetChainVisible(take) ~= -1 then r.TakeFX_Show(take, 0, 0) end
end

r.PreventUIRefresh(1)
close_track(r.GetMasterTrack(0))
for t = 0, r.CountTracks(0) - 1 do close_track(r.GetTrack(0, t)) end
for i = 0, r.CountMediaItems(0) - 1 do
  local item = r.GetMediaItem(0, i)
  for k = 0, r.CountTakes(item) - 1 do
    local take = r.GetTake(item, k)
    if take and r.TakeFX_GetCount(take) > 0 then close_take(take) end
  end
end
r.PreventUIRefresh(-1)
r.defer(function() end) -- no undo point (window only)
