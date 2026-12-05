--[[
@description hsuanice_Pro Tools Hide All Floating Windows
@version 26.1205.1851pre1
@author hsuanice
@noindex
@changelog
  - Fix: own toggle that looks at the windows really open on every press (REAPER's "Toggle show all floating windows" could close only one window right after showing them again).
  - Full history: Changelogs/ in the repository (https://github.com/hsuanice/PT2Reaper/tree/master/Changelogs)
@about
  Replicates Pro Tools: **Hide All Floating Windows**
  (PT key: Command+Option+Control+W)

  Every press looks at what is really open:
  - something open -> it is remembered and hidden: floating FX windows and FX chain windows
    (tracks, master, input / monitoring FX, item takes), and the Transport, Big Clock,
    Region/Marker Manager, Media Explorer and Video window when they float (not docked in the
    main window);
  - nothing open -> the remembered windows come back.
  Windows opened while others are hidden are added to the hidden ones. The mixer and docked
  windows are never touched (the Pro Tools Mix and Edit windows are not floating windows).
  Without js_ReaScriptAPI only the FX windows are hidden (floating and docked windows cannot
  be told apart). The toolbar button is lit while windows are hidden.

  - Tags : Window, FX
  Built with AI: written with Claude Code (Anthropic); designed and tested by hsuanice.
@links
  https://forum.cockos.com/showthread.php?p=2910884#post2910884
--]]

local r = reaper
local NS, KEY = 'hsuanice_PT_Windows', 'hidden'
local REC = 0x1000000 -- input FX index offset (master track: monitoring FX)

-- REAPER windows: show/hide action and window title
local NATIVE = {
  { 40259, 'Transport' },
  { 40378, 'Big Clock' },
  { 40326, 'Region/Marker Manager' },
  { 50124, 'Media Explorer' },
  { 50125, 'Video Window' },
}

local function take_guid(take) return select(2, r.GetSetMediaItemTakeInfo_String(take, 'GUID', '', false)) end

-- every track (master first) and every take with FX
local function each_track(fn)
  fn(r.GetMasterTrack(0))
  for t = 0, r.CountTracks(0) - 1 do fn(r.GetTrack(0, t)) end
end
local function each_take(fn)
  for i = 0, r.CountMediaItems(0) - 1 do
    local item = r.GetMediaItem(0, i)
    for k = 0, r.CountTakes(item) - 1 do
      local take = r.GetTake(item, k)
      if take and r.TakeFX_GetCount(take) > 0 then fn(take) end
    end
  end
end

-- a native window that floats (not docked in the main window); false without js_ReaScriptAPI
local function floating(title)
  if not r.JS_Window_Find then return false end
  local hwnd = r.JS_Window_Find(title, true)
  if not hwnd then return false end
  local dock, in_floating_docker = r.DockIsChildOfDock(hwnd)
  return dock == -1 or in_floating_docker
end

-- what is open now, as entries "kind|guid|index"
local function open_now()
  local list = {}
  local function add(...) list[#list + 1] = table.concat({ ... }, '|') end
  for _, n in ipairs(NATIVE) do
    if r.GetToggleCommandState(n[1]) == 1 and floating(n[2]) then add('N', n[1], 0) end
  end
  each_track(function(tr)
    local g = r.GetTrackGUID(tr)
    for i = 0, r.TrackFX_GetCount(tr) - 1 do
      if r.TrackFX_GetFloatingWindow(tr, i) then add('F', g, i) end
    end
    for i = 0, r.TrackFX_GetRecCount(tr) - 1 do
      if r.TrackFX_GetFloatingWindow(tr, REC + i) then add('F', g, REC + i) end
    end
    local c = r.TrackFX_GetChainVisible(tr)
    if c ~= -1 then add('C', g, math.max(c, 0)) end
    c = r.TrackFX_GetRecChainVisible(tr)
    if c ~= -1 then add('C', g, REC + math.max(c, 0)) end
  end)
  each_take(function(take)
    local g = take_guid(take)
    for i = 0, r.TakeFX_GetCount(take) - 1 do
      if r.TakeFX_GetFloatingWindow(take, i) then add('f', g, i) end
    end
    local c = r.TakeFX_GetChainVisible(take)
    if c ~= -1 then add('c', g, math.max(c, 0)) end
  end)
  return list
end

-- show (1) or hide (0) the windows of a list
local function apply(list, show)
  local by = {}
  for _, e in ipairs(list) do
    local kind, g, i = e:match('^(%a)|([^|]+)|(%-?%d+)$')
    if kind then by[#by + 1] = { kind = kind, g = g, i = tonumber(i) } end
  end
  local tracks, takes = {}, {}
  each_track(function(tr) tracks[r.GetTrackGUID(tr)] = tr end)
  each_take(function(take) takes[take_guid(take)] = take end)
  for _, e in ipairs(by) do
    if e.kind == 'N' then
      local id = tonumber(e.g)
      if (r.GetToggleCommandState(id) == 1) ~= show then r.Main_OnCommand(id, 0) end
    end
  end
  for _, e in ipairs(by) do
    local tr, take = tracks[e.g], takes[e.g]
    if e.kind == 'F' and tr then r.TrackFX_Show(tr, e.i, show and 3 or 2)
    elseif e.kind == 'C' and tr then r.TrackFX_Show(tr, e.i, show and 1 or 0)
    elseif e.kind == 'f' and take then r.TakeFX_Show(take, e.i, show and 3 or 2)
    elseif e.kind == 'c' and take then r.TakeFX_Show(take, e.i, show and 1 or 0) end
  end
end

local function split(s)
  local t = {}
  for e in (s or ''):gmatch('[^\n]+') do t[#t + 1] = e end
  return t
end

local open = open_now()
local hidden = split(r.GetExtState(NS, KEY))
local now_hidden
r.PreventUIRefresh(1)
if #open > 0 then
  apply(open, false)
  local seen = {}
  for _, e in ipairs(hidden) do seen[e] = true end
  for _, e in ipairs(open) do if not seen[e] then hidden[#hidden + 1] = e end end
  r.SetExtState(NS, KEY, table.concat(hidden, '\n'), false)
  now_hidden = true
else
  apply(hidden, true)
  r.DeleteExtState(NS, KEY, false)
  now_hidden = false
end
r.PreventUIRefresh(-1)
local _, _, _, cmd = r.get_action_context()
if cmd and cmd ~= 0 then r.SetToggleCommandState(0, cmd, now_hidden and 1 or 0); r.RefreshToolbar2(0, cmd) end
r.defer(function() end) -- no undo point (window only)
