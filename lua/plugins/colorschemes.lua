return {
  -- Miasma
  {
    "OldJobobo/miasma.nvim",
    priority = 1000,
  },

  -- Solarized
  {
    "maxmx03/solarized.nvim",
    lazy = true,
    priority = 1000,
    opts = {
      transparent = {
        enabled = false,
      },
    },
  },

  -- Gruvbox
  {
    "ellisonleao/gruvbox.nvim",
    lazy = true,
    priority = 1000,
    opts = {
      contrast = "soft",
      transparent_mode = false,
    },
  },

  -- Tema padrão
  {
    "LazyVim/LazyVim",
    opts = {
      colorscheme = "solarized",
    },
  },
}
