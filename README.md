# Neovim

A personal Neovim configuration based on [LazyVim](https://www.lazyvim.org/).

![Solarized Light with NERDTree on the left and the directory, file status, and file details along the bottom](assets/neovim.png)

## Features

- **Themes** — Solarized Light by default, with copper line numbers. Gruvbox Light Soft and Miasma are also available.
- **File explorer** — NERDTree shows hidden files and Go tests by default. Open the project root with `<leader>e`, open the working directory with `<leader>E`, or toggle `*_test.go` files with `<leader>ut`.
- **Statusline** — The directory segment aligns with the edge of NERDTree. The rest of the bar shows the filename, last save time, cursor position, and scroll progress. Markdown files can supply a `Manager:` field.
- **File details** — A second row shows the filename, line count, byte count, and writable or read-only status. Unsaved changes appear as `[+]`.
- **Editing** — Absolute line numbers, active-scope dimming, dotted indentation guides, and instant scrolling. Formatting runs on demand with `<leader>cf`.
- **Git** — Slim gutter marks show added, changed, and deleted lines. Open Git status with `<leader>ge`.
- **Language support** — LazyVim extras for C/C++, Clojure, Dart, Go, Haskell, Java, Lean, Python, Rust, SQL, TypeScript, and Zig, plus tooling for CMake, Docker, JSON, Markdown, TOML, and YAML.
- **Discord** — Rich Presence through cord.nvim.
