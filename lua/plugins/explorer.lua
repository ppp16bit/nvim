local function toggle_tree(dir)
  vim.cmd("call g:NERDTreeCreator.ToggleTabTree(" .. vim.fn.string(dir) .. ")")
end

local function toggle_tests()
  local pattern = [[_test\.go$]]
  local filters = vim.g.NERDTreeIgnore
  local hidden = vim.tbl_contains(filters, pattern)
  if hidden then
    filters = vim.tbl_filter(function(filter) return filter ~= pattern end, filters)
  else
    table.insert(filters, pattern)
  end
  vim.g.NERDTreeIgnore = filters
  for _, win in ipairs(vim.api.nvim_list_wins()) do
    if vim.bo[vim.api.nvim_win_get_buf(win)].filetype == "nerdtree" then
      vim.api.nvim_win_call(win, function() vim.cmd("call b:NERDTree.ui.renderViewSavingPosition()") end)
    end
  end
  vim.notify(hidden and "Go tests: visible" or "Go tests: hidden")
end

return {
  {
    "folke/snacks.nvim",
    opts = { explorer = { enabled = false } },
    keys = {
      { "<leader>e", false }, { "<leader>E", false },
      { "<leader>fe", false }, { "<leader>fE", false },
    },
  },
  {
    "preservim/nerdtree",
    lazy = false,
    init = function()
      vim.g.NERDTreeShowHidden = 1
      vim.g.NERDTreeIgnore = {}
      vim.g.NERDTreeMinimalUI = 1
      vim.api.nvim_create_autocmd("FileType", {
        pattern = "nerdtree",
        callback = function(event)
          local opts = { buffer = event.buf, remap = true, silent = true }
          vim.keymap.set("n", "l", "o", opts)
          vim.keymap.set("n", "h", "x", opts)
          vim.keymap.set("n", "P", "go", opts)
          local function selected_path()
            return vim.fn.eval("g:NERDTreeFileNode.GetSelected().path.str()")
          end
          vim.keymap.set("n", "Y", function() vim.fn.setreg("+", selected_path()) end, { buffer = event.buf })
          vim.keymap.set("n", "O", function() vim.ui.open(selected_path()) end, { buffer = event.buf })
        end,
      })
    end,
    keys = {
      { "<leader>fe", function() toggle_tree(LazyVim.root()) end, desc = "NERDTree (Root Dir)" },
      { "<leader>fE", function() toggle_tree(vim.fn.getcwd()) end, desc = "NERDTree (cwd)" },
      { "<leader>e", "<leader>fe", remap = true, desc = "NERDTree (Root Dir)" },
      { "<leader>E", "<leader>fE", remap = true, desc = "NERDTree (cwd)" },
      { "<leader>ut", toggle_tests, desc = "Toggle Go Test Files" },
      { "<leader>ge", function() Snacks.picker.git_status() end, desc = "Git Status" },
      { "<leader>be", function() Snacks.picker.buffers() end, desc = "Buffers" },
    },
  },
}
