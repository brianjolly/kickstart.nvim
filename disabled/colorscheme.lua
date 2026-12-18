-- return {
--   'thesimonho/kanagawa-paper.nvim',
--   lazy = false,
--   priority = 1000,
--   init = function()
--     vim.cmd.colorscheme 'kanagawa-paper-ink'
--   end,
--   opts = { ... },
-- }
--
return {
  'scottmckendry/cyberdream.nvim',
  lazy = false,
  priority = 1000,
  config = function()
    -- vim.cmd.colorscheme 'cyberdream'
  end,
}

-- return {
--   'maxmx03/fluoromachine.nvim',
--   lazy = false,
--   priority = 1000,
--   brightness = 2.9,
--   config = function()
--     local fm = require 'fluoromachine'
--
--     fm.setup {
--       glow = true,
--       theme = 'fluoromachine',
--       transparent = true,
--     }
--
--     vim.cmd.colorscheme 'fluoromachine'
--   end,
-- }
