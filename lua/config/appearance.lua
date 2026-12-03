local M = {}

local solarized = {
  text = "#586e75",
  separator = "#93a1a1",
  blue = "#268bd2",
  green = "#859900",
  violet = "#6c71c4",
  red = "#dc322f",
  yellow = "#b58900",
  cyan = "#2aa198",
}

local gruvbox = {
  text = "#3c3836",
  separator = "#928374",
  blue = "#076678",
  green = "#79740e",
  violet = "#8f3f71",
  red = "#9d0006",
  yellow = "#b57614",
  cyan = "#427b58",
}

local themes = {
  solarized = {
    colors = solarized,
    background = "NeoTreeNormal",
    line_number = solarized.separator,
    cursor_line_number = "#657b83",
  },
  -- Keep the existing UI accents while using Miasma's native backgrounds and syntax.
  miasma = { colors = solarized, background = "NeoTreeNormal" },
  gruvbox = { colors = gruvbox, line_number = gruvbox.separator },
}

local color_groups = {
  text = "Normal",
  separator = "LineNr",
  blue = "Function",
  green = "String",
  violet = "Statement",
  red = "DiagnosticError",
  yellow = "DiagnosticWarn",
  cyan = "Type",
}

M.colors = vim.deepcopy(solarized)

local function highlight(name)
  return vim.api.nvim_get_hl(0, { name = name, link = false, create = false })
end

local function hex(rgb)
  return rgb and ("#%06x"):format(rgb)
end

function M.background()
  return hex(highlight("Normal").bg) or "NONE"
end

function M.setup()
  local colors = M.colors
  local set_hl = vim.api.nvim_set_hl
  local group = vim.api.nvim_create_augroup("UserAppearance", { clear = true })

  vim.api.nvim_create_autocmd("ColorSchemePre", {
    group = group,
    pattern = { "solarized", "gruvbox" },
    callback = function()
      if vim.o.background ~= "light" then
        -- Suspend Neovim's automatic reload of the outgoing colorscheme.
        local previous = vim.g.colors_name
        vim.g.colors_name = nil
        vim.o.background = "light"
        vim.g.colors_name = previous
      end
    end,
  })

  vim.api.nvim_create_autocmd("ColorScheme", {
    group = group,
    callback = function(event)
      -- This handler is registered in options.lua, before Lualine's own ColorScheme handler.
      local theme = themes[event.match] or {}
      for key, name in pairs(color_groups) do
        colors[key] = theme.colors and theme.colors[key] or hex(highlight(name).fg) or solarized[key]
      end

      local bg = highlight(theme.background or "Normal").bg or highlight("Normal").bg
      for _, name in ipairs({ "Normal", "NormalNC", "NeoTreeNormal", "NeoTreeNormalNC", "EndOfBuffer" }) do
        local hl = highlight(name)
        hl.bg = bg
        set_hl(0, name, hl)
      end

      set_hl(0, "LineNr", { fg = theme.line_number or highlight("LineNr").fg, bg = bg })
      set_hl(0, "CursorLineNr", {
        fg = theme.cursor_line_number or highlight("CursorLineNr").fg,
        bg = bg,
        bold = true,
      })
      set_hl(0, "SignColumn", { bg = bg })
      set_hl(0, "FoldColumn", { bg = bg })
      set_hl(0, "StatusLine", { fg = colors.text, bg = bg })
      set_hl(0, "StatusLineNC", { link = "StatusLine" })
      set_hl(0, "WinSeparator", { fg = colors.text, bg = bg })
      set_hl(0, "NeoTreeFileIcon", { fg = highlight("NeoTreeNormal").fg or colors.text })

      for name, fg in pairs({ DiagnosticError = colors.red, DiagnosticWarn = colors.yellow }) do
        local hl = highlight(name)
        if hex(hl.fg) ~= fg then
          hl.fg = fg
          set_hl(0, name, hl)
        end
      end

      for name, target in pairs({
        NeoTreeVertSplit = "WinSeparator",
        NeoTreeWinSeparator = "WinSeparator",
        NeoTreeSignColumn = "SignColumn",
        NeoTreeStatusLine = "StatusLine",
        NeoTreeStatusLineNC = "StatusLineNC",
        NeoTreeEndOfBuffer = "EndOfBuffer",
      }) do
        set_hl(0, name, { link = target })
      end

      for sign, fg in pairs({
        Add = colors.green,
        Untracked = colors.green,
        Change = colors.yellow,
        Changedelete = colors.yellow,
        Delete = colors.red,
        Topdelete = colors.red,
      }) do
        for _, prefix in ipairs({ "GitSigns", "GitSignsStaged" }) do
          set_hl(0, prefix .. sign, { fg = fg, bg = bg })
          set_hl(0, prefix .. sign .. "Cul", { link = prefix .. sign })
        end
      end
    end,
  })
end

return M
