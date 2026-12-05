--[[
@description hsuanice_Pro Tools Background Helper
@version 26.1205.2021pre1
@author hsuanice
@noindex
@changelog
  - New: catches Hide All Floating Windows (Command+Option+Control+W) while an FX window has the keyboard focus.
  - Fix: FX chain windows are recognised also when REAPER reports the focused FX a moment after the click (looked up again every 0.1 s).
  - Fix: the focused FX window no longer closes itself first: W is kept from it while Command+Option+Control are held over it, and everything toggles together.
  - Fix: also when the key closes the focused FX window at once (it is remembered for 0.5 s), and floating plug-in windows are recognised by their window, parent or title.
  - Fix: no second toggle right after the windows come back (the shortcut's own run is seen up to 0.5 s back; only a real FX window in front counts).
  - Full history: Changelogs/ in the repository (https://github.com/hsuanice/PT2Reaper/tree/master/Changelogs)
@about
  Background helper of PT2Reaper (a light defer script, no window).

  An FX window with the keyboard focus takes some keys itself: Command+Option+Control+W only
  closes that FX window and the REAPER shortcut does not run. This helper sees the key there
  and runs Hide All Floating Windows with that FX window counted as open, so every press
  toggles all floating windows wherever the focus is.
  While Command+Option+Control are held over an FX window, the W key is kept from it (only W,
  only then), so the FX window does not close itself before the others.

  Started by Hide All Floating Windows; it also adds itself to Scripts/__startup.lua (a
  marked block) so it runs at every REAPER start. Run this action again to stop it: it takes
  itself out of __startup.lua and Hide All no longer starts it (run it by hand to turn it on
  again). Each cycle it only reads the keyboard and the focused window.
  Needs js_ReaScriptAPI.
  If REAPER ever asks "terminate all instances of this script, or launch a new instance?"
  (older REAPER versions), choose New instance and tick "Remember my answer".

  - Tags : Window, FX
  Built with AI: written with Claude Code (Anthropic); designed and tested by hsuanice.
@links
  https://forum.cockos.com/showthread.php?p=2910884#post2910884
--]]

local r = reaper
local NS = 'hsuanice_PT_Windows'
local DIR = debug.getinfo(1, 'S').source:match('^@(.*[/\\])') or ''
local HIDE = DIR .. 'hsuanice_Pro Tools Hide All Floating Windows.lua'
local SELF = debug.getinfo(1, 'S').source:match('^@(.*)$') or ''
local STARTUP = r.GetResourcePath() .. '/Scripts/__startup.lua'
local MARK_A = '-- >>> PT2Reaper Background Helper (added by hsuanice_Pro Tools Background Helper.lua)'
local MARK_B = '-- <<< PT2Reaper Background Helper'
local VK_W = 0x57
local MODS = 4 | 8 | 16 | 32 -- JS_Mouse_GetState: Cmd, Shift, Option, Control (macOS)
local WANT = 4 | 16 | 32     -- Command+Option+Control


if not (r.JS_VKeys_GetState and r.JS_Window_GetForeground) then return end
-- run again while running: REAPER ends the running one (atexit) and starts this one, no dialog
if r.set_action_options then r.set_action_options(1 | 2) end
local _, _, sec, cmd = r.get_action_context()

-- __startup.lua: a marked block that starts this helper at every REAPER start
local function read(path)
  local f = io.open(path, 'rb'); if not f then return nil end
  local s = f:read('*a'); f:close(); return s
end
local function write(path, s)
  local f = io.open(path, 'wb'); if not f then return end
  f:write(s); f:close()
end
local function strip(s)
  local a = s:find(MARK_A, 1, true)
  local b = a and s:find(MARK_B, a, true)
  if not b then return s end
  local e = s:find('\n', b) or #s
  return s:sub(1, a - 1) .. s:sub(e + 1)
end
local function add_startup()
  local s = read(STARTUP) or ''
  local block = MARK_A .. '\n' .. 'do\n'
    .. '  local p = ' .. string.format('%q', SELF) .. '\n'
    .. '  if reaper.file_exists(p) then\n'
    .. '    local c = reaper.AddRemoveReaScript(true, 0, p, true)\n'
    .. '    if c and c ~= 0 then reaper.Main_OnCommand(c, 0) end\n'
    .. '  end\n'
    .. 'end\n' .. MARK_B .. '\n'
  local new = strip(s)
  if new ~= '' and new:sub(-1) ~= '\n' then new = new .. '\n' end
  new = new .. block
  if new ~= s then write(STARTUP, new) end
end

-- the running helper has just ended: this launch was "run again" -> stop, leave __startup.lua
local ended = tonumber(r.GetExtState(NS, 'helper_exit'))
r.SetExtState(NS, 'helper_exit', '', false)
if ended and r.time_precise() - ended < 0.5 then
  local s = read(STARTUP)
  if s then local n = strip(s); if n ~= s then write(STARTUP, n) end end
  r.SetExtState(NS, 'helper_off', '1', true) -- Hide All no longer starts it
  if cmd and cmd ~= 0 then r.SetToggleCommandState(sec, cmd, 0); r.RefreshToolbar2(sec, cmd) end
  return
end
r.DeleteExtState(NS, 'helper_off', true)
add_startup()
if cmd and cmd ~= 0 then r.SetToggleCommandState(sec, cmd, 1); r.RefreshToolbar2(sec, cmd) end

-- an FX chain window (its title: "FX: Track 1 ...", "FX: Item ...")
local function chain_window(fg)
  local t = r.JS_Window_GetTitle and r.JS_Window_GetTitle(fg) or ''
  return t:sub(1, 4) == 'FX: '
end

-- is fw (an FX floating window) the foreground window fg? (fg itself, its parent, or the same title)
local function same_window(fw, fg)
  if not fw then return false end
  if fw == fg then return true end
  if r.JS_Window_GetParent and r.JS_Window_GetParent(fw) == fg and fg ~= r.GetMainHwnd() then return true end
  local a = r.JS_Window_GetTitle and r.JS_Window_GetTitle(fw) or ''
  return a ~= '' and a == (r.JS_Window_GetTitle and r.JS_Window_GetTitle(fg) or '')
end

-- the FX window that is the foreground window now, as a Hide All entry (F/C track, f/c take);
-- nil when the foreground window is not that FX window (mixer, other windows...)
local function focused_fx(fg)
  local rv, tnum, inum, fx = r.GetFocusedFX2()
  if not rv or rv & 4 ~= 0 or rv & 3 == 0 then return nil end
  local tr = tnum == 0 and r.GetMasterTrack(0) or r.GetTrack(0, tnum - 1)
  if not tr then return nil end
  if rv & 1 == 1 then
    local g = r.GetTrackGUID(tr)
    if same_window(r.TrackFX_GetFloatingWindow(tr, fx), fg) then return 'F|' .. g .. '|' .. fx end
    if chain_window(fg) then return 'C|' .. g .. '|' .. fx end
    return nil
  end
  local item = r.GetTrackMediaItem(tr, inum)
  local take = item and r.GetTake(item, fx >> 16)
  if not take then return nil end
  local g = select(2, r.GetSetMediaItemTakeInfo_String(take, 'GUID', '', false))
  local i = fx & 0xFFFF
  if same_window(r.TakeFX_GetFloatingWindow(take, i), fg) then return 'f|' .. g .. '|' .. i end
  if chain_window(fg) then return 'c|' .. g .. '|' .. i end
  return nil
end

local main = r.GetMainHwnd()
local last_fg, last_fx, was_down, pending, beat = nil, nil, false, nil, 0
local left_fx, left_at = nil, 0 -- the FX window that was in front until just now
local looked = 0                -- last time the focused FX was looked up

-- W is kept from the FX window while Command+Option+Control are held over it, so the FX window
-- does not close itself; released as soon as the modifiers are up or another window is in front
local intercepting = false
local function set_intercept(on)
  if on == intercepting or not r.JS_VKeys_Intercept then return end
  r.JS_VKeys_Intercept(VK_W, on and 1 or -1)
  intercepting = on
end

local function run_hide(entry)
  PT2R_EXTRA_OPEN = { entry }
  PT2R_HIDE_CMD = r.AddRemoveReaScript(true, 0, HIDE, false)
  local ok, err = pcall(dofile, HIDE)
  PT2R_EXTRA_OPEN, PT2R_HIDE_CMD = nil, nil
  if not ok then r.ShowConsoleMsg('PT2Reaper Background Helper: ' .. tostring(err) .. '\n') end
end

local function loop()
  local now = r.time_precise()
  if now - beat > 0.5 then r.SetExtState(NS, 'helper_hb', string.format('%.3f', now), false); beat = now end

  -- which FX window has the focus: looked up when the foreground window changes, and again
  -- every 0.1 s while it is not the main window (REAPER reports the focused FX a moment later)
  local fg = r.JS_Window_GetForeground()
  if fg ~= last_fg then
    -- the key closes the focused FX window at once: remember it for a moment
    if last_fx then left_fx, left_at = last_fx, now end
    last_fg = fg
    last_fx = (fg and fg ~= main) and focused_fx(fg) or nil
    looked = now
  elseif fg and fg ~= main and now - looked > 0.1 and not intercepting then
    last_fx = focused_fx(fg)
    looked = now
  end

  local mods = r.JS_Mouse_GetState(MODS) == WANT
  local was_intercepting = intercepting
  set_intercept(mods and last_fx ~= nil)

  -- the key went to an FX window: run the toggle unless the shortcut itself ran
  local keys = r.JS_VKeys_GetState(-2) -- held, pressed in the last 2 s
  local down = keys and keys:byte(VK_W) ~= 0 and mods
  local fx_now = last_fx or (left_fx and now - left_at < 0.5 and left_fx) or nil
  if down and not was_down and fx_now then
    if was_intercepting then
      -- W never reached any window (no shortcut, the FX window stays open): toggle now
      set_intercept(false)
      run_hide(fx_now)
      last_fg, last_fx, left_fx = nil, nil, nil
    else
      pending = { entry = fx_now, at = now }
    end
  end
  was_down = down
  if pending and now - pending.at > 0.15 then
    local ran = tonumber(r.GetExtState(NS, 'last_run'))
    -- the shortcut ran around this press (before the helper saw the key, or just after)
    if not (ran and ran >= pending.at - 0.5) then run_hide(pending.entry) end
    pending = nil
    last_fg, last_fx, left_fx = nil, nil, nil
  end
  r.defer(loop)
end

r.atexit(function()
  set_intercept(false)
  r.SetExtState(NS, 'helper_hb', '', false)
  r.SetExtState(NS, 'helper_exit', string.format('%.3f', r.time_precise()), false)
  if cmd and cmd ~= 0 then r.SetToggleCommandState(sec, cmd, 0); r.RefreshToolbar2(sec, cmd) end
end)
loop()
