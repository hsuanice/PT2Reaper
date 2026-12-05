--[[
@description hsuanice_Pro Tools Hide All Floating Windows
@version 26.1205.1956pre1
@author hsuanice
@noindex
@changelog
  - Fix: own toggle that looks at the windows really open on every press (REAPER's "Toggle show all floating windows" could close only one window right after showing them again).
  - Fix: every hidden window is remembered (not only the last one), so toggling never loses windows.
  - Fix: windows in a docker (docked in the main window or in a floating docker) are never touched.
  - Fix: after showing the windows again, the keyboard focus goes back to the main window.
  - New: every floating window is toggled (script windows too), except the mixer and the video window.
  - New: works while an FX window has the keyboard focus (the Pro Tools Background Helper catches the key there).
  - Fix: floating REAPER windows (Region/Marker Manager, Actions...) are toggled: a floating window is told from a docked one by being a top-level window (on macOS its parent is the main window).
  - Debug: temporary log in <REAPER resource path>/PT2Reaper_windows_debug.log (pre-release only).
  - Full history: Changelogs/ in the repository (https://github.com/hsuanice/PT2Reaper/tree/master/Changelogs)
@about
  Replicates Pro Tools: **Hide All Floating Windows**
  (PT key: Command+Option+Control+W)

  Every press looks at what is really open:
  - something open -> it is remembered and hidden;
  - nothing open -> the remembered windows come back.
  Toggled: every floating window - FX windows and FX chain windows (tracks, master, input /
  monitoring FX, item takes), REAPER windows (Transport, Big Clock, Region/Marker Manager,
  Media Explorer, Actions...) and script windows. Never touched: the mixer, the video window
  and everything in a docker (docked in the main window or in a floating docker).
  Windows opened while others are hidden are added to the hidden ones. After showing them
  again the keyboard focus goes back to the main window. The toolbar button is lit while
  windows are hidden.

  An FX window with the keyboard focus takes the key itself (it closes only itself and this
  script does not run). The Pro Tools Background Helper (started by this script, and at every
  REAPER start after that) catches the key there and runs this toggle with that window too.
  Needs js_ReaScriptAPI for everything except the FX windows.

  - Tags : Window, FX
  Built with AI: written with Claude Code (Anthropic); designed and tested by hsuanice.
@links
  https://forum.cockos.com/showthread.php?p=2910884#post2910884
--]]

local r = reaper
local NS, KEY = 'hsuanice_PT_Windows', 'hidden'
local REC = 0x1000000 -- input FX index offset (master track: monitoring FX)
local DIR = debug.getinfo(1, 'S').source:match('^@(.*[/\\])') or ''
local HELPER = DIR .. 'hsuanice_Pro Tools Background Helper.lua'

-- TEMPORARY debug log (pre-release): <REAPER resource path>/PT2Reaper_windows_debug.log
local function dlog(msg)
  local f = io.open(r.GetResourcePath() .. '/PT2Reaper_windows_debug.log', 'a')
  if f then f:write(string.format('%.3f ', r.time_precise()), msg, '\n'); f:close() end
end

-- set by the Background Helper when it runs this toggle (the key went to an FX window)
local extra, from_helper = PT2R_EXTRA_OPEN, PT2R_HIDE_CMD
PT2R_EXTRA_OPEN, PT2R_HIDE_CMD = nil, nil

-- REAPER windows hidden with their own show/hide action (keeps REAPER's state right)
local NATIVE = {
  { 40259, 'Transport' },
  { 40378, 'Big Clock' },
  { 40378, 'Big Clock Plus' },
  { 40326, 'Region/Marker Manager' },
  { 50124, 'Media Explorer' },
}
-- never touched (Pro Tools: the Mix window is not a floating window; video stays)
local KEEP = { ['Mixer'] = true, ['Video Window'] = true, ['Video'] = true }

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

local JS = r.JS_Window_Find and r.JS_Window_ListAllTop and r.JS_Window_AddressFromHandle and true

-- the top-level windows (floating windows; docked ones live inside the main window or a
-- docker and are never top-level). On macOS a floating window's parent is the main window.
local TOP
local function top_list()
  local t = {}
  local ok, list = r.JS_Window_ListAllTop()
  if ok and list then
    for a in list:gmatch('[^,]+') do
      local addr = tonumber(a)
      if addr then t[#t + 1] = addr end
    end
  end
  return t
end
local function is_top(hwnd)
  if not TOP then
    TOP = {}
    for _, a in ipairs(top_list()) do TOP[a] = true end
  end
  return TOP[r.JS_Window_AddressFromHandle(hwnd)] == true
end
local function is_docker(hwnd)
  local ok, list = r.JS_Window_ListAllChild(hwnd)
  if not ok or not list then return false end
  for a in list:gmatch('[^,]+') do
    local c = r.JS_Window_HandleFromAddress(tonumber(a))
    if c and r.DockIsChildOfDock(c) ~= -1 then return true end
  end
  return false
end

-- a free floating native window: visible, top-level, not a docker. In doubt: never touched.
local function floating(title)
  if not JS then return false end
  local hwnd = r.JS_Window_Find(title, true)
  if not hwnd or not r.JS_Window_IsVisible(hwnd) then return false end
  return is_top(hwnd) and r.DockIsChildOfDock(hwnd) == -1 and not is_docker(hwnd)
end

-- other visible top-level windows (after the FX and REAPER windows are hidden)
local function other_windows(add)
  if not JS then return end
  local main = r.GetMainHwnd()
  for _, addr in ipairs(top_list()) do
    local h = r.JS_Window_HandleFromAddress(addr)
    if h and h ~= main and r.JS_Window_IsVisible(h) then
      local title = r.JS_Window_GetTitle(h) or ''
      local _, w, hh = r.JS_Window_GetClientSize(h)
      if title ~= '' and not KEEP[title] and (w or 0) > 0 and (hh or 0) > 0
        and r.DockIsChildOfDock(h) == -1 and not is_docker(h) then
        add('W', string.format('%.0f', addr), 0)
      end
    end
  end
end

-- the FX and REAPER windows open now, as entries "kind|id|index"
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

-- show (true) or hide (false) the windows of a list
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
    elseif e.kind == 'W' and JS then
      local h = r.JS_Window_HandleFromAddress(tonumber(e.g))
      if h and r.JS_Window_IsWindow(h) then r.JS_Window_Show(h, show and 'SHOWNA' or 'HIDE') end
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
local function merge(into, list)
  local seen = {}
  for _, e in ipairs(into) do seen[e] = true end
  for _, e in ipairs(list) do if not seen[e] then into[#into + 1] = e; seen[e] = true end end
  return into
end

r.SetExtState(NS, 'last_run', string.format('%.3f', r.time_precise()), false)
local open = merge(open_now(), extra or {})
local hidden = split(r.GetExtState(NS, KEY))
local now_hidden
r.PreventUIRefresh(1)
if #open > 0 then
  apply(open, false)
  -- the other windows are looked at once the FX and REAPER windows are gone
  local others = {}
  other_windows(function(...) others[#others + 1] = table.concat({ ... }, '|') end)
  apply(others, false)
  merge(hidden, merge(open, others))
  now_hidden = true
else
  local others = {}
  other_windows(function(...) others[#others + 1] = table.concat({ ... }, '|') end)
  if #others > 0 then -- only script / other windows open: hide them
    apply(others, false)
    merge(hidden, others)
    now_hidden = true
  else
    apply(hidden, true)
    hidden = {}
    now_hidden = false
  end
end
r.PreventUIRefresh(-1)
dlog(string.format('HideAll by=%s -> %s open=%d remembered=%d 41077=%d', from_helper and 'helper' or 'shortcut', now_hidden and 'HIDE' or 'SHOW', #open, #hidden, r.GetToggleCommandState(41077)))
if #hidden > 0 then
  r.SetExtState(NS, KEY, table.concat(hidden, ';'), false) -- ';': no line breaks in ExtState
else
  r.DeleteExtState(NS, KEY, false)
end
local cmd = from_helper
if not cmd then cmd = select(4, r.get_action_context()) end
if cmd and cmd ~= 0 then r.SetToggleCommandState(0, cmd, now_hidden and 1 or 0); r.RefreshToolbar2(0, cmd) end

-- start the Background Helper (it catches this key while an FX window has the focus)
if not from_helper and r.GetExtState(NS, 'helper_off') ~= '1' and r.file_exists(HELPER) then
  local hb = tonumber(r.GetExtState(NS, 'helper_hb'))
  if not (hb and r.time_precise() - hb < 2) then
    local hc = r.AddRemoveReaScript(true, 0, HELPER, true)
    if hc and hc ~= 0 then r.Main_OnCommand(hc, 0) end
  end
end

-- give the keyboard focus back to the main window once the windows have opened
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
  local t0 = r.time_precise()
  local function wait()
    cycles = cycles + 1
    if cycles == 3 then refocus(); dlog('HideAll SHOW +3 cycles: open=' .. #open_now()) end
    -- debug: watch the shown windows for 2 s
    local dt = r.time_precise() - t0
    if cycles > 3 and math.floor(dt / 0.25) ~= math.floor((dt - 0.04) / 0.25) then
      dlog(string.format('HideAll SHOW +%.2fs: open=%d fg="%s"', dt, #open_now(),
        r.JS_Window_GetForeground and (r.JS_Window_GetTitle(r.JS_Window_GetForeground()) or '') or '?'))
    end
    if dt < 2 then return r.defer(wait) end
  end
  r.defer(wait)
end
