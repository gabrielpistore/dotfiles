-- The compositor includes the dock and bar in the reserved area.
local dock = {}

function dock.area(m)
  local width, height = math.floor(m.width / m.scale), math.floor(m.height / m.scale)
  if (m.transform or 0) % 2 == 1 then width, height = height, width end
  local r = m.reserved or {}
  local left, top = r.left or 0, r.top or 0
  return {
    x = m.x + left, y = m.y + top,
    width = width - left - (r.right or 0),
    height = height - top - (r.bottom or 0),
  }
end

-- Window tags survive config reloads and disappear when the window closes.
-- Keep offsets relative to the usable area so restores follow the monitor.
function dock.geometryTag(w, area)
  return ("dock-restore_%.0f_%.0f_%.0f_%.0f"):format(
    w.at.x - area.x, w.at.y - area.y, w.size.x, w.size.y)
end

local function fit(offset, length, available)
  length = math.min(length, available)
  return math.max(0, math.min(offset, available - length)), length
end

function dock.geometry(w, area)
  for _, tag in ipairs(w.tags or {}) do
    local x, y, width, height = tag:match("^dock%-restore_(%-?%d+)_(%-?%d+)_(%d+)_(%d+)$")
    if x then
      if not area then return tag end
      x, width = fit(tonumber(x), tonumber(width), area.width)
      y, height = fit(tonumber(y), tonumber(height), area.height)
      return tag, { x = area.x + x, y = area.y + y, width = width, height = height }
    end
  end
end

return dock
