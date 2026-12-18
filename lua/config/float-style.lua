-- Visually separate floating windows (K hover, etc.) from the code beneath.
vim.o.winborder = 'rounded'

local function style_floats()
  local function get(name, attr)
    local hl = vim.api.nvim_get_hl(0, { name = name, link = false })
    return hl[attr]
  end
  local normal_bg = get('Normal', 'bg')
  local normal_fg = get('Normal', 'fg')
  if not normal_bg then
    return
  end
  -- Nudge the float background lighter/darker than the editor background.
  local function shift(c, amt)
    local r, g, b = math.floor(c / 65536) % 256, math.floor(c / 256) % 256, c % 256
    local light = (r * 299 + g * 587 + b * 114) / 1000 > 128
    local d = light and -amt or amt
    local function cl(x) return math.max(0, math.min(255, x + d)) end
    return cl(r) * 65536 + cl(g) * 256 + cl(b)
  end
  local float_bg = shift(normal_bg, 14)
  vim.api.nvim_set_hl(0, 'NormalFloat', { fg = normal_fg, bg = float_bg })
  vim.api.nvim_set_hl(0, 'FloatBorder', { fg = get('Comment', 'fg') or normal_fg, bg = float_bg })
end

style_floats()
vim.api.nvim_create_autocmd('ColorScheme', { callback = style_floats })
