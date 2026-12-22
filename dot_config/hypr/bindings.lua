-- Keep only your personal keybinding overrides here. Add new bindings with
-- o.bind or replace defaults with o.rebind.

-- See current bindings and descriptions:
--   omarchy menu keybindings --print

-- To disable every Omarchy default binding, set this in
-- ~/.config/hypr/hyprland.lua before require("default.hypr.omarchy"), then add
-- only the bindings you want below:
--   omarchy_default_bindings = false

-- To disable only the preinstalled app/webapp bindings, set this in the same
-- place in ~/.config/hypr/hyprland.lua:
--   omarchy_preinstalled_bindings = false

-- Add a new binding. xdg-terminal-exec opens the default terminal.
-- o.bind("SUPER + SHIFT + R", "SSH", "xdg-terminal-exec -e ssh your-server")

-- Change an existing binding. o.rebind takes the same arguments as o.bind.
-- This example replaces the default file manager with Flea.
-- o.rebind("SUPER + SHIFT + F", "File manager", { launch = "flea" })

-- Disable a default binding without replacing it.
-- hl.unbind("SUPER + SHIFT + B")

-- Logitech MX Keys examples:
-- o.bind("SUPER + H", nil, "voxtype record toggle")
-- o.bind("SUPER + PERIOD", nil, { panel = "omarchy.emojis" })

-- Keep tiles in the layout. Only floating windows need custom geometry.
local dock = require("hypr.dock")
local fillTag = "dock-fill"
if hl.plugin and hl.plugin.hyprbars then
  hl.window_rule({ match = { tag = fillTag }, tag = "-omarchy-titlebar", ["hyprbars:no_bar"] = true })
end

local function setTag(w, tag, on)
  hl.dispatch(hl.dsp.window.tag({ window = w, tag = (on and "+" or "-") .. tag }))
end

local function clearFill(w, area)
  local tag, original = dock.geometry(w, area)
  setTag(w, fillTag, false)
  if tag then setTag(w, tag, false) end
  return original
end

-- Super + T can retile a filled window without going through the shortcut.
hl.on("window.update_state", function(w)
  if w and not w.floating and o.has_tag(w, fillTag) then clearFill(w) end
end)

-- Reevaluate the override if Omarchy reapplied its titlebar during reload.
hl.on("config.reloaded", function()
  for _, w in ipairs(hl.get_windows({ tag = fillTag })) do
    if not w.floating then
      clearFill(w)
    elseif o.has_tag(w, "omarchy-titlebar") then
      setTag(w, fillTag, false)
      setTag(w, fillTag, true)
    end
  end
end)

local function place(w, rect)
  hl.dispatch(hl.dsp.window.resize({ window = w, relative = false, x = rect.width, y = rect.height }))
  hl.dispatch(hl.dsp.window.move({ window = w, relative = false, x = rect.x, y = rect.y }))
end

local function restore(w)
  local original = clearFill(w, dock.area(w.monitor))
  if original then
    place(w, original)
  else
    hl.dispatch(hl.dsp.window.float({ window = w, action = "off" }))
  end
end

-- A tiled window can receive focus behind a filled window. Let the dock
-- finish moving/focusing its target before changing the layout.
local pending = false
hl.on("window.active", function(target)
  if pending or not target or target.floating then return end
  pending = true
  hl.timer(function()
    pending = false
    local active = hl.get_active_window()
    if not active or active.floating or not active.workspace then return end
    local id = active.workspace.id
    if not id or id < 1 then return end
    for _, w in ipairs(hl.get_windows({ tag = fillTag })) do
      if w.floating and w.monitor and w.workspace and w.workspace.id == id then
        restore(w)
      end
    end
  end, { type = "oneshot", timeout = 10 })
end)

o.rebind("SUPER + ALT + F", "Fill screen beside dock", function()
  local w = hl.get_active_window()
  if not w or not w.monitor then return end
  if (w.fullscreen or 0) > 0 then
    hl.dispatch(hl.dsp.window.fullscreen({ window = w, mode = w.fullscreen == 1 and "maximized" or "fullscreen", action = "unset" }))
    return
  end
  if w.floating and o.has_tag(w, fillTag) then return restore(w) end

  if not w.floating then
    hl.dispatch(hl.dsp.window.fullscreen({ window = w, mode = "maximized", action = "set" }))
    return
  end

  local area = dock.area(w.monitor)
  setTag(w, dock.geometryTag(w, area), true)
  setTag(w, fillTag, true)
  place(w, area)
end)
