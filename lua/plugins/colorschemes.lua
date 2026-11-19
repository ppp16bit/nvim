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

  {
    "LazyVim/LazyVim",
    opts = {
      colorscheme = "miasma",
    },
  },
}
