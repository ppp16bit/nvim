-- Configuração do Neo-tree: mapeamento <leader>ut para alternar arquivos de teste Go (*_test.go)
return {
  {
    "nvim-neo-tree/neo-tree.nvim",
    opts = {
      default_component_configs = {
        icon = {
          use_filtered_colors = false,
          provider = function(icon, node, state)
            local default_icon = require("neo-tree.defaults").default_component_configs.icon
            icon = default_icon.provider(icon, node, state) or icon
            icon.highlight = "NeoTreeFileIcon"
            return icon
          end,
        },
      },
      filesystem = {
        filtered_items = { visible = true },
        window = {
          mappings = {
            ["<leader>ut"] = function(state)
              local pattern = "_test%.go$"

              local filters = state.filtered_items
              local patterns = filters.never_show_by_pattern or {}

              local hidden = vim.tbl_contains(patterns, pattern)

              if hidden then
                patterns = vim.tbl_filter(function(p)
                  return p ~= pattern
                end, patterns)
              else
                table.insert(patterns, pattern)
              end

              filters.never_show_by_pattern = patterns

              require("neo-tree.sources.filesystem.commands")
                .refresh(state)

              vim.notify(hidden
                and "Go tests: visible"
                or "Go tests: hidden")
            end,
          },
        },
      },
    },
  },
}
