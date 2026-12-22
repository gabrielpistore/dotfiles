-- Learn how to configure Hyprland: https://wiki.hypr.land/Configuring/Start/

-- Omarchy's bootstrap keeps path setup out of this user config.
dofile((os.getenv("OMARCHY_PATH") or "/usr/share/omarchy") .. "/default/hypr/bootstrap.lua")

-- Disable all Omarchy default bindings. Add your own in hypr/bindings.lua.
-- omarchy_default_bindings = false
--
-- Or disable only bindings for Omarchy's preinstalled apps/web apps while
-- keeping core window-manager bindings:
-- omarchy_preinstalled_bindings = false
--
-- Disable Omarchy's default touchpad gestures. Add your own in hypr/input.lua.
-- omarchy_default_gestures = false

-- Load Omarchy defaults.
require("default.hypr.omarchy")

-- Put your personal overrides in these files. They're loaded after Omarchy's
-- defaults so package updates can improve the defaults without rewriting your
-- ~/.config/hypr files.
require("hypr.monitors")
require("hypr.input")
require("hypr.looknfeel")
require("hypr.autostart")

-- Toggle config flags dynamically.
require("default.hypr.toggles")
-- Apply the dock-fill override after Omarchy registers its floating titlebars.
require("hypr.bindings")

-- Add any other personal Hyprland configuration below.
-- o.window("qemu", { workspace = "5" })

dofile(os.getenv("HOME") .. "/.config/hypr/chatgpt-controls.lua")

-- The dock reserves its own edge. Focusing a tile exits maximize in place.
hl.config({
	misc = { on_focus_under_fullscreen = 2 },
	general = {
		border_size = 0,
		gaps_in = 2,
		gaps_out = 0,
	},
})

-- Keep sharp corners available and preserve larger theme radii.
local minimumRadius = 16
local radius = hl.get_config("decoration.rounding")
if radius and radius > 0 and radius < minimumRadius then
  hl.config({ decoration = { rounding = minimumRadius } })
end
