-- Extends the render-markdown spec declared in codecompanion.lua (lazy.nvim merges specs by plugin name)
return {
  'MeanderingProgrammer/render-markdown.nvim',
  opts = {
    pipe_table = { style = 'full', cell = 'padded', padding = 2 },
  },
  config = function(_, opts)
    require('render-markdown').setup(opts)

    -- Add a blank virtual line under each table body row (except the last)
    local ns = vim.api.nvim_create_namespace 'table_row_spacing'
    local function space_rows(buf)
      vim.api.nvim_buf_clear_namespace(buf, ns, 0, -1)
      local ok, parser = pcall(vim.treesitter.get_parser, buf)
      if not ok then
        return
      end
      local query = vim.treesitter.query.parse(parser:lang(), '(pipe_table (pipe_table_row) @row)')
      local root = parser:parse()[1]:root()
      local set, rows = {}, {}
      for _, node in query:iter_captures(root, buf) do
        local r = node:range()
        set[r] = true
        rows[#rows + 1] = r
      end
      -- skip the last row of each table (next line isn't another row)
      for _, r in ipairs(rows) do
        if set[r + 1] then
          vim.api.nvim_buf_set_extmark(buf, ns, r, 0, { virt_lines = { { { '', '' } } } })
        end
      end
    end

    -- Re-run on every buffer change (on_lines also catches CodeCompanion's streamed output),
    -- debounced so it runs once per burst of edits
    local function attach(buf)
      if vim.b[buf].table_spacing_attached then
        return
      end
      vim.b[buf].table_spacing_attached = true
      local pending = false
      local function schedule()
        if pending then
          return
        end
        pending = true
        vim.defer_fn(function()
          pending = false
          if vim.api.nvim_buf_is_valid(buf) then
            space_rows(buf)
          end
        end, 50)
      end
      vim.api.nvim_buf_attach(buf, false, {
        on_lines = function()
          if not vim.api.nvim_buf_is_valid(buf) then
            return true
          end
          schedule()
        end,
      })
      schedule()
    end

    vim.api.nvim_create_autocmd('FileType', {
      pattern = { 'markdown', 'codecompanion' },
      callback = function(a)
        attach(a.buf)
      end,
    })
    -- the plugin loads on FileType, so the triggering buffer's event has already fired
    for _, buf in ipairs(vim.api.nvim_list_bufs()) do
      if vim.tbl_contains({ 'markdown', 'codecompanion' }, vim.bo[buf].filetype) then
        attach(buf)
      end
    end
  end,
}
