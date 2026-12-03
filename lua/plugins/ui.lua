local appearance = require("config.appearance")
local colors = appearance.colors
local separator = "%#WinSeparator#|"

local modes = {
  n = { symbol = "[ ]", color = "blue" },
  i = { symbol = "[+]", color = "green" },
  v = { symbol = "[~]", color = "violet" },
  R = { symbol = "[=]", color = "red" },
  c = { symbol = "[:]", color = "yellow" },
  t = { symbol = "[>]", color = "cyan" },
}
modes.V, modes["\22"] = modes.v, modes.v
modes.s, modes.S, modes["\19"] = modes.v, modes.v, modes.v
modes.r, modes["!"] = modes.R, modes.c

local function current_mode()
  return modes[vim.api.nvim_get_mode().mode:sub(1, 1)] or modes.n
end

local function location(self)
  return ("L:%d %s%s C:%d"):format(vim.fn.line("."), separator, self:get_default_hl(), vim.fn.charcol("."))
end

return {
  {
    "folke/snacks.nvim",
    init = function()
      vim.api.nvim_create_autocmd("VimEnter", {
        once = true,
        callback = function()
          Snacks.dim.enable()
        end,
      })
    end,
    opts = {
      scroll = {
        enabled = false,
      },

      indent = {
        indent = {
          char = "·",
        },

        scope = {
          char = "·",
        },
      },
    },
  },

  {
    "LazyVim/LazyVim",
    opts = {
      news = {
        lazyvim = false,
        neovim = false,
      },
    },
  },

  {
    "nvim-lualine/lualine.nvim",
    opts = function(_, opts)
      opts.options.section_separators = ""
      opts.options.component_separators = separator
      opts.options.theme = function()
        local bg = appearance.background()
        local text = { fg = colors.text, bg = bg }
        local sections = { a = text, b = text, c = text }
        return { normal = sections, inactive = sections }
      end

      local path = LazyVim.lualine.pretty_path({ filename_hl = "", modified_hl = "", readonly_icon = "" })
      local language_names = { go = "Go", lua = "Lua", typescript = "TypeScript", typescriptreact = "TypeScript (TSX)" }
      opts.sections = {
        lualine_a = {},
        lualine_b = {},
        lualine_c = {
          {
            function()
              return current_mode().symbol
            end,
            color = function()
              return { fg = colors[current_mode().color], gui = "bold" }
            end,
          },
          "branch",
          { path },
        },
        lualine_x = {
          {
            "diff",
            source = function()
              local git = vim.b.gitsigns_status_dict or {}
              return { added = git.added, removed = git.removed }
            end,
            diff_color = { added = "GitSignsAdd", removed = "GitSignsDelete" },
          },
          {
            "diagnostics",
            sources = { "nvim_lsp" },
            sections = { "error", "warn" },
            symbols = { error = "E:", warn = "W:" },
            diagnostics_color = { error = "DiagnosticError", warn = "DiagnosticWarn" },
          },
          {
            "filetype",
            icons_enabled = false,
            fmt = function(ft)
              return language_names[ft] or ft:gsub("^%l", string.upper)
            end,
          },
          { location },
        },
        lualine_y = {},
        lualine_z = {},
      }
      opts.inactive_sections = { lualine_c = { { path } }, lualine_x = { { location } } }
      opts.extensions = {}
    end,
  },
  {
    "lewis6991/gitsigns.nvim",
    opts = {
      signs = {
        delete = { text = "▎" },
        topdelete = { text = "▎" },
      },
      signs_staged = {
        delete = { text = "▎" },
        topdelete = { text = "▎" },
      },
      numhl = false,
      linehl = false,
      word_diff = false,
      current_line_blame = false,
    },
  },
}
