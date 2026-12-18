--return {
--  'afonsofrancof/worktrees.nvim',
--  event = 'VeryLazy',
--  opts = {
--    -- Specify where to create worktrees relative to git common dir
--    -- The common dir is the .git dir in a normal repo or the root dir of a bare repo
--    base_path = '..', -- Parent directory of common dir
--
--    -- Template for worktree folder names
--    -- This is only used if you don't specify the folder name when creating the worktree
--    path_template = '{branch}', -- Default: use branch name
--
--    -- Command names (optional)
--    commands = {
--      create = 'WorktreeCreate',
--      delete = 'WorktreeDelete',
--      switch = 'WorktreeSwitch',
--    },
--
--    -- Key mappings for interactive UI (optional)
--    mappings = {
--      create = '<leader>wtc',
--      delete = '<leader>wtd',
--      switch = '<leader>wts',
--    },
--  },
--}

return {
  'ThePrimeagen/git-worktree.nvim',
  config = function()
    require('git-worktree').setup()
  end,
  keys = {
    {
      '<leader>gw',
      function()
        require('telescope').extensions.git_worktree.git_worktrees()
      end,
      desc = 'Git Worktrees (Telescope)',
    },
  },
}
