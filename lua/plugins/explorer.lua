-- Configuração do Snacks Explorer: oculta/exibe arquivos de teste Go (*_test.go)
local hide_tests = true
local pattern = "*_test.go"

local function apply_filter(opts)
  opts.exclude = vim.tbl_filter(function(item)
    return item ~= pattern
  end, opts.exclude or {})

  if hide_tests then
    table.insert(opts.exclude, pattern)
  end
end

return {
  {
    "folke/snacks.nvim",
    opts = {
      picker = {
        sources = {
          explorer = {
            config = apply_filter,
          },
        },
      },
    },
    keys = {
      {
        "<leader>ut",
        function()
          hide_tests = not hide_tests

          for _, picker in ipairs(
            Snacks.picker.get({ source = "explorer" })
          ) do
            apply_filter(picker.opts)
            picker.list:set_target()
            picker:find()
          end

          vim.notify(hide_tests
            and "Go tests: hidden"
            or "Go tests: visible")
        end,
        desc = "Toggle Go Test Files",
      },
    },
  },
}
