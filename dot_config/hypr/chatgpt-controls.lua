-- Keep ChatGPT's own title-bar buttons hidden while Hyprland manages the window.
local class, title = "chatgpt", "ChatGPT"
local function isChatGPT(w)
  return w and w.class == class and w.initial_title == title
end

o.window({ class = "^" .. class .. "$", initial_title = "^" .. title .. "$" }, {
  suppress_event = "fullscreen maximize",
  fullscreen_state = "0 2",
  sync_fullscreen = false,
})

-- Let the workspace layout finish changing before reading the actual mode.
local pending = false
local function refresh_controls()
  if pending then return end
  pending = true
  hl.timer(function()
    pending = false
    for _, w in ipairs(hl.get_windows()) do
      if w.mapped and isChatGPT(w)
          and w.fullscreen_client ~= 2 and w.fullscreen ~= nil then
        hl.dispatch(hl.dsp.window.fullscreen_state({
          window = w, internal = w.fullscreen, client = 2, action = "set",
        }))
      end
    end
  end, { type = "oneshot", timeout = 10 })
end

local function changed(w)
  if isChatGPT(w) then
    refresh_controls()
  end
end
hl.on("window.fullscreen", changed)
hl.on("window.update_state", changed)
hl.on("window.move_to_workspace", changed)
