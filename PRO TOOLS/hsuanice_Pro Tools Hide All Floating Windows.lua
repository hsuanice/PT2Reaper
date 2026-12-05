--[[
@description hsuanice_Pro Tools Hide All Floating Windows
@version 26.1205.1903pre1
@author hsuanice
@noindex
@changelog
  - Fix: own toggle that looks at the windows really open on every press (REAPER's "Toggle show all floating windows" could close only one window right after showing them again).
  - Fix: every hidden window is remembered (not only the last one), so toggling never loses windows.
  - Fix: windows in a docker (docked in the main window or in a floating docker) are never touched.
  - Fix: after showing the windows again, the keyboard focus goes back to the main window, so the next press is not caught by the last FX window opened.
  - Full history: Changelogs/ in the repository (https://github.com/hsuanice/PT2Reaper/tree/master/Changelogs)
@about
  Replicates Pro Tools: **Hide All Floating Windows**
  (PT key: Command+Option+Control+W)

  Every press looks at what is really open:
  - something open -> it is remembered and hidden: floating FX windows and FX chain windows
    (tracks, master, input / monitoring FX, item takes), and the Transport, Big Clock,
    Region/Marker Manager, Media Explorer and Video window only when they are free floating
    windows (in no docker);
  - nothing open -> the remembered windows come back.
  Windows opened while others are hidden are added to the hidden ones. The mixer and docked
  windows (in any docker) are never touched (the Pro Tools Mix and Edit windows are not floating windows).
  Without js_ReaScriptAPI only the FX windows are hidden (floating and docked windows cannot
  be told apart). The toolbar button is lit while windows are hidden.
  After showing the windows again the keyboard focus goes back to the main window: a focused
  FX window takes the key itself (it closes only itself and this script does not run).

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
  { 40378, 'Big Clock Plus' },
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

-- a free floating native window: visible, in no docker and not inside the main window.
-- When in doubt it is treated as docked (never touched); false without js_ReaScriptAPI.
local function floating(title)
  if not (r.JS_Window_Find and r.JS_Window_GetParent) then return false end
  local hwnd = r.JS_Window_Find(title, true)
  if not hwnd then return false end
  if r.JS_Window_IsVisible and not r.JS_Window_IsVisible(hwnd) then return false end
  if r.DockIsChildOfDock(hwnd) ~= -1 then return false end
  local main, p, n = r.GetMainHwnd(), r.JS_Window_GetParent(hwnd), 0
  while p and n < 20 do -- a docker or the main window above it = docked
    if p == main or r.DockIsChildOfDock(p) ~= -1 then return false end
    p, n = r.JS_Window_GetParent(p), n + 1
  end
  return true
end

-- what is open now, as entries "kind|guid|index"
local function open_now()
  local list = {}
  local function add(...) list[#list + 1] = table.concat({ ... }, '|') end
  local done = {}
  for _, n in ipairs(NATIVE) do
    if not done[n[1]] and r.GetToggleCommandState(n[1]) == 1 and floating(n[2]) then
      add('N', n[1], 0); done[n[1]] = true
    end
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
  for e in (s or ''):gmatch('[^;]+') do t[#t + 1] = e end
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
  r.SetExtState(NS, KEY, table.concat(hidden, ';'), false) -- ';': no line breaks in ExtState
  now_hidden = true
else
  apply(hidden, true)
  r.DeleteExtState(NS, KEY, false)
  now_hidden = false
end
r.PreventUIRefresh(-1)
local _, _, _, cmd = r.get_action_context()
if cmd and cmd ~= 0 then r.SetToggleCommandState(0, cmd, now_hidden and 1 or 0); r.RefreshToolbar2(0, cmd) end

-- give the keyboard focus back to the main window once the FX windows have opened
local function refocus()
  local main = r.GetMainHwnd()
  if r.JS_Window_SetForeground then r.JS_Window_SetForeground(main) end
  local tv = r.JS_Window_FindChildByID and r.JS_Window_FindChildByID(main, 1000)
  if tv and r.JS_Window_SetFocus then r.JS_Window_SetFocus(tv) end
  r.SetCursorContext(1, nil) -- arrange
end
if now_hidden then
  r.defer(function() end) -- no undo point (window only)
else
  local cycles = 0
  local function wait()
    cycles = cycles + 1
    if cycles < 3 then return r.defer(wait) end
    refocus()
  end
  r.defer(wait)
end
