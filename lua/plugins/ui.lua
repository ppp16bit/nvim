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
      local bar = { fg = "#fdf6e3", bg = "#576e74" }
      local directory_color = { fg = bar.fg, bg = "#819396" }
      local theme = { a = directory_color, b = bar, c = bar }
      opts.options.theme = { normal = theme, inactive = theme }
      opts.options.section_separators = ""
      opts.options.component_separators = ""

      local function directory()
        local path = vim.fn.fnamemodify(vim.fn.getcwd(), ":~")
        local limit = math.max(8, math.floor(vim.o.columns / 4))
        local tree_width
        for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
          if vim.bo[vim.api.nvim_win_get_buf(win)].filetype == "nerdtree"
            and vim.api.nvim_win_get_position(win)[2] == 0
            and vim.api.nvim_win_get_width(win) < vim.o.columns
          then
            tree_width = vim.api.nvim_win_get_width(win)
            limit = tree_width - 2
            break
          end
        end
        if limit < 1 then
          return string.rep(" ", tree_width)
        end
        if vim.fn.strdisplaywidth(path) > limit then
          path = vim.fn.strcharpart(path, math.max(0, vim.fn.strchars(path) - limit + 1))
          while vim.fn.strdisplaywidth(path) >= limit do
            path = vim.fn.strcharpart(path, 1)
          end
          path = "<" .. path
        end
        local trailing = tree_width and tree_width - 1 - vim.fn.strdisplaywidth(path) or 1
        return " " .. path:gsub("%%", "%%%%") .. string.rep(" ", trailing)
      end

      local function manager()
        if vim.bo.filetype ~= "markdown" then
          return ""
        end
        local tick = vim.api.nvim_buf_get_changedtick(0)
        local cached = vim.b.statusline_manager
        if not cached or cached.tick ~= tick then
          local name = ""
          for _, line in ipairs(vim.api.nvim_buf_get_lines(0, 0, -1, false)) do
            local value = line:match("^%s*[-*]?%s*[Mm]anager:%s*(%S.-)%s*$")
            if value then
              name = "Manager " .. value:gsub("%%", "%%%%")
              break
            end
          end
          cached = { tick = tick, name = name }
          vim.b.statusline_manager = cached
        end
        return cached.name
      end

      local function last_updated()
        if vim.bo.buftype ~= "" then
          return ""
        end
        local stamp = vim.fn.getftime(vim.api.nvim_buf_get_name(0))
        if stamp < 0 then
          return ""
        end
        local seconds = math.max(0, os.time() - stamp)
        local age
        if seconds < 60 then
          age = seconds .. "s"
        elseif seconds < 3600 then
          age = math.floor(seconds / 60) .. "m"
        elseif seconds < 86400 then
          age = math.floor(seconds / 3600) .. "h"
        else
          age = math.floor(seconds / 86400) .. "d"
        end
        return ("Last updated %s (%s ago)"):format(os.date("%a, %b %d, %H:%M:%S", stamp), age)
      end

      opts.sections = {
        lualine_a = { { directory, padding = 0 } },
        lualine_b = {},
        lualine_c = { { "%t", type = "stl", padding = 0 }, { manager } },
        lualine_x = { { last_updated }, { "%l,%v", type = "stl" } },
        lualine_y = {},
        lualine_z = { { "%P", type = "stl", color = bar } },
      }
      opts.inactive_sections = vim.deepcopy(opts.sections)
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
