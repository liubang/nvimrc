<h1 align="center">Neovim Configuration</h1>

<div align="center"><p>
    <a href="https://github.com/neovim/neovim">
        <img src="https://img.shields.io/badge/Neovim-0.13.0-blueviolet.svg?style=flat-square&logo=Neovim&color=90E59A&logoColor=white" alt="Neovim"/>
    </a>
    <a href="https://github.com/liubang/nvimrc/actions">
        <img src="https://img.shields.io/github/actions/workflow/status/liubang/nvimrc/ci.yml?style=flat-square&branch=main" alt="Build" />
    </a>
    <a href="#">
        <img src="https://img.shields.io/badge/platform-linux%20macOS-blue?style=flat-square" alt="Platform"/>
    </a>
    <a href="https://github.com/liubang/nvimrc/releases">
        <img src="https://img.shields.io/github/v/release/liubang/nvimrc?style=flat-square" alt="Release" />
    </a>
    <a href="https://github.com/liubang/nvimrc/blob/main/LICENSE">
        <img src="https://img.shields.io/github/license/liubang/nvimrc?style=flat-square&logo=apache&label=License" alt="License"/>
    </a>
</p></div>

<p align="center">A fast, practical, and fully Lua-based Neovim setup for day-to-day development.</p>

![Neovim](./static/1.png)

## Overview

This repository contains my personal Neovim configuration, shaped around a few goals:

- Fast startup and responsive editing.
- Sensible defaults that work out of the box.
- A modern Lua-first configuration built on top of `lazy.nvim`.
- Useful tooling for real projects, including LSP, Snacks pickers, Git, Markdown, Java, LaTeX, and Bazel workflows.
- Auto-generated documentation for keymaps and installed plugins so the README stays in sync with the config.

Startup time is typically in the **30–50 ms** range on a modern machine after the one-time syntax cache has been generated. Actual timing depends on hardware, filesystem, and plugin state. Measurements can be taken with [rhysd/vim-startuptime](https://github.com/rhysd/vim-startuptime).

## Table of Contents

- [Overview](#overview)
- [Requirements](#requirements)
- [Quick Start](#quick-start)
- [Local Installation](#local-installation)
- [What You Get](#what-you-get)
- [Screenshots](#screenshots)
- [Keymaps](#keymaps)
- [Plugins](#plugins)

## Requirements

Required:

- Neovim >= **0.13.0** with **LuaJIT**
- Git >= **2.19.0** for partial clone support
- A [Nerd Font](https://www.nerdfonts.com/)

Recommended:

- `ripgrep` for fast project search
- `fd` for faster file discovery in Snacks pickers
- Language-specific tools you already use locally, such as LSP servers, formatters, Java runtimes, or Bazel

## Quick Start

If you want to try the configuration without touching your local setup, run it with [Docker](https://www.docker.com/):

### Start Neovim in a container

```bash
docker run -it --rm liubang/nvim
```

### Open a local project inside the container

```bash
docker run -it --rm -v "$(pwd)":/home/neovim/workspace liubang/nvim
```

## Local Installation

Clone this repository into your Neovim config directory:

```bash
git clone https://github.com/liubang/nvimrc ~/.config/nvim
nvim
```

If you already have a Neovim configuration, back it up first:

```bash
mv ~/.config/nvim ~/.config/nvim.bak
git clone https://github.com/liubang/nvimrc ~/.config/nvim
nvim
```

On first launch, `lazy.nvim` will install the configured plugins automatically.

## What You Get

- Editor UX: statusline, tabline, file explorer, surrounding/comment helpers, and accelerated navigation.
- Project navigation: Snacks pickers for files, buffers, live grep, recent files, Git, tasks, and diagnostics.
- Coding support: Treesitter, LSP, completion, snippets, formatting, and diagnostics.
- LSP management: `:LspStatus` reports configured servers and whether their executables are available.
- Git workflow: signs, blame, diff views, and buffer-aware navigation.
- Language extras: dedicated support for Java, Markdown preview, LaTeX, TLA+, Bazel, and custom file types.

## Screenshots

![Neovim](./static/2.png)

![Neovim](./static/3.png)

## Notes

The `Keymaps` and `Plugins` sections below are generated from the actual configuration. Run `:DocUpdate` after changing plugin specs or keymaps; it always writes `README.md` in the configuration root.

## Keymaps

Buffer-local LSP mappings are installed after a language server attaches:

| Key          | Action                |
| ------------ | --------------------- |
| `<Leader>gd` | Definitions           |
| `<Leader>gD` | Declarations          |
| `<Leader>gi` | Implementations       |
| `<Leader>gr` | References            |
| `<Leader>gy` | Type definitions      |
| `<Leader>gw` | Workspace symbols     |
| `<Leader>go` | Document symbols      |
| `<Leader>gc` | Incoming calls        |
| `<Leader>gC` | Outgoing calls        |
| `<Leader>rn` | Rename symbol         |
| `<Leader>ca` | Code actions          |
| `<Leader>ee` | Line diagnostics      |
| `<Leader>es` | Buffer diagnostics    |
| `<Leader>eS` | Workspace diagnostics |
| `<C-k>`      | Hover documentation   |
| `<C-h>`      | Signature help        |
| `<Leader>uh` | Toggle inlay hints    |

<!-- keymaps:start -->

| Key | Description | Mode |
| --- | --- | --- |
| ``n`` | Next search result | **n**, **x**, **o** |
| ``N`` | Previous search result | **n**, **x**, **o** |
| ``<S-j>`` | Move lines down | **n**, **x** |
| ``<S-k>`` | Move lines up | **n**, **x** |
| ``<Esc><Esc>`` | Clear hlsearch | **n** |
| ``/`` | Search in visually selected region | **x** |
| ``<`` | Keep the visually selected area when indenting | **x** |
| ``>`` | Keep the visually selected area when indenting | **x** |
| ``p`` | Replace the selection without overwriting the default register | **x** |
| ``<Leader>bp`` | Previous | **n** |
| ``<Leader>bn`` | Next | **n** |
| ``<Leader>bf`` | First | **n** |
| ``<Leader>bl`` | Last | **n** |
| ``<Leader>ww`` | Toggle between open windows | **n** |
| ``<Leader>wd`` | Delete window | **n** |
| ``<Leader>wh`` | Move to the left window | **n** |
| ``<Leader>wl`` | Move to the right window | **n** |
| ``<Leader>wj`` | Move to the bottom window | **n** |
| ``<Leader>wk`` | Move to the top window | **n** |
| ``<Leader>ws`` | Split window horizontally | **n** |
| ``<Leader>wv`` | Split window vertically | **n** |
| ``<C-Up>`` | Increase window height | **n** |
| ``<C-Down>`` | Decrease window height | **n** |
| ``<C-Left>`` | Decrease window width | **n** |
| ``<C-Right>`` | Increase window width | **n** |
| ``<Leader>?`` | KeyFinder | **n** |
| ``j`` | Accelerated j | **n**, **x** |
| ``k`` | Accelerated k | **n**, **x** |
| ``<Leader>tb`` | [asynctasks.vim](https://github.com/skywind3000/asynctasks.vim.git) Build current file | **n** |
| ``<Leader>tr`` | [asynctasks.vim](https://github.com/skywind3000/asynctasks.vim.git) Run current file | **n** |
| ``<Leader>tx`` | [asynctasks.vim](https://github.com/skywind3000/asynctasks.vim.git) Build and run current file | **n** |
| ``cr`` | [coerce.nvim](https://github.com/gregorias/coerce.nvim.git) Coerce word | **n** |
| ``co`` | [coerce.nvim](https://github.com/gregorias/coerce.nvim.git) Coerce word (no LSP) | **n** |
| ``gC`` | [coerce.nvim](https://github.com/gregorias/coerce.nvim.git) Coerce motion | **n** |
| ``gC`` | [coerce.nvim](https://github.com/gregorias/coerce.nvim.git) Coerce selection | **x** |
| ``<Leader>fm`` | [conform.nvim](https://github.com/stevearc/conform.nvim.git) Format buffer | **n**, **v** |
| ``s`` | [flash.nvim](https://github.com/folke/flash.nvim.git) Flash | **n**, **x**, **o** |
| ``S`` | [flash.nvim](https://github.com/folke/flash.nvim.git) Flash Treesitter | **n**, **x**, **o** |
| ``r`` | [flash.nvim](https://github.com/folke/flash.nvim.git) Remote Flash | **o** |
| ``R`` | [flash.nvim](https://github.com/folke/flash.nvim.git) Treesitter Search | **o**, **x** |
| ``<Leader>mp`` | [folio.nvim](https://github.com/liubang/folio.nvim.git) Markdown Preview | **n** |
| ``]h`` | [gitsigns.nvim](https://github.com/lewis6991/gitsigns.nvim.git) Next hunk | **n** |
| ``[h`` | [gitsigns.nvim](https://github.com/lewis6991/gitsigns.nvim.git) Prev hunk | **n** |
| ``<Leader>hs`` | [gitsigns.nvim](https://github.com/lewis6991/gitsigns.nvim.git) Stage the hunk at the cursor position | **n** |
| ``<Leader>hr`` | [gitsigns.nvim](https://github.com/lewis6991/gitsigns.nvim.git) Reset the lines of the hunk at the cursor position | **n** |
| ``<leader>sr`` | [grug-far.nvim](https://github.com/MagicDuck/grug-far.nvim.git) Search and Replace | **n**, **v** |
| ``-`` | [mini.files](https://github.com/nvim-mini/mini.files.git) Open mini.files (parent directory) | **n** |
| ``<leader>ft`` | [mini.files](https://github.com/nvim-mini/mini.files.git) Toggle mini.files (Directory of Current File) | **n** |
| ``<leader>fT`` | [mini.files](https://github.com/nvim-mini/mini.files.git) Toggle mini.files (cwd) | **n** |
| ``gsa`` | [mini.surround](https://github.com/nvim-mini/mini.surround.git) Add surrounding | **n**, **v** |
| ``gsd`` | [mini.surround](https://github.com/nvim-mini/mini.surround.git) Delete surrounding | **n** |
| ``gsf`` | [mini.surround](https://github.com/nvim-mini/mini.surround.git) Find right surrounding | **n** |
| ``gsF`` | [mini.surround](https://github.com/nvim-mini/mini.surround.git) Find left surrounding | **n** |
| ``gsh`` | [mini.surround](https://github.com/nvim-mini/mini.surround.git) Highlight surrounding | **n** |
| ``gsr`` | [mini.surround](https://github.com/nvim-mini/mini.surround.git) Replace surrounding | **n** |
| ``gsn`` | [mini.surround](https://github.com/nvim-mini/mini.surround.git) Update `MiniSurround.config.n_lines` | **n** |
| ``<Leader>i`` | [nvim-treesitter](https://github.com/nvim-treesitter/nvim-treesitter.git) Treesitter Increment Selection | **n**, **x** |
| ``<Leader>I`` | [nvim-treesitter](https://github.com/nvim-treesitter/nvim-treesitter.git) Treesitter Decrement Selection | **x** |
| ``<Leader>tl`` | [outline.nvim](https://github.com/hedyhli/outline.nvim.git) Open or close the outline window | **n** |
| ``<Leader>ff`` | [snacks.nvim](https://github.com/folke/snacks.nvim.git) Find files | **n** |
| ``<Leader>rf`` | [snacks.nvim](https://github.com/folke/snacks.nvim.git) Recent files | **n** |
| ``<Leader>ag`` | [snacks.nvim](https://github.com/folke/snacks.nvim.git) Live grep in files | **n** |
| ``<Leader>Ag`` | [snacks.nvim](https://github.com/folke/snacks.nvim.git) Search for string under cursor | **n**, **x** |
| ``<Leader>bb`` | [snacks.nvim](https://github.com/folke/snacks.nvim.git) List open buffers | **n** |
| ``<Leader>bd`` | [snacks.nvim](https://github.com/folke/snacks.nvim.git) Delete buffer | **n** |
| ``<Leader>bD`` | [snacks.nvim](https://github.com/folke/snacks.nvim.git) Delete buffer (force) | **n** |
| ``<Leader>br`` | [snacks.nvim](https://github.com/folke/snacks.nvim.git) Bazel run | **n** |
| ``<Leader>bt`` | [snacks.nvim](https://github.com/folke/snacks.nvim.git) Bazel test | **n** |
| ``<Leader>bs`` | [snacks.nvim](https://github.com/folke/snacks.nvim.git) Bazel build | **n** |
| ``<Leader>ts`` | [snacks.nvim](https://github.com/folke/snacks.nvim.git) AsyncTasks | **n** |
| ``<Leader>sb`` | [snacks.nvim](https://github.com/folke/snacks.nvim.git) Buffer lines | **n** |
| ``<Leader>sk`` | [snacks.nvim](https://github.com/folke/snacks.nvim.git) Search keymaps | **n** |
| ``<Leader>gf`` | [snacks.nvim](https://github.com/folke/snacks.nvim.git) Git files | **n** |
| ``<Leader>gs`` | [snacks.nvim](https://github.com/folke/snacks.nvim.git) Git status | **n** |
| ``<Leader>gl`` | [snacks.nvim](https://github.com/folke/snacks.nvim.git) Git log | **n** |
| ``<Leader>gL`` | [snacks.nvim](https://github.com/folke/snacks.nvim.git) Git log (current file) | **n** |
| ``<Leader>gh`` | [snacks.nvim](https://github.com/folke/snacks.nvim.git) Git log (current line) | **n** |
| ``<Leader>gv`` | [snacks.nvim](https://github.com/folke/snacks.nvim.git) Git diff (hunks) | **n** |
| ``<Leader>gb`` | [snacks.nvim](https://github.com/folke/snacks.nvim.git) Git blame (current line) | **n** |
| ``<Leader>gB`` | [snacks.nvim](https://github.com/folke/snacks.nvim.git) Git branches | **n** |
| ``<C-t>`` | [toggleterm.nvim](https://github.com/akinsho/toggleterm.nvim.git) Toggle terminal | **n** |
| ``<Leader>tc`` | [toggleterm.nvim](https://github.com/akinsho/toggleterm.nvim.git) New terminal tab | **n** |
| ``<Leader>tn`` | [toggleterm.nvim](https://github.com/akinsho/toggleterm.nvim.git) Next terminal tab | **n** |
| ``<Leader>tp`` | [toggleterm.nvim](https://github.com/akinsho/toggleterm.nvim.git) Previous terminal tab | **n** |
| ``<Leader>tR`` | [toggleterm.nvim](https://github.com/akinsho/toggleterm.nvim.git) Rename current terminal | **n** |
| ``<leader>vv`` | [venn.nvim](https://github.com/jbyuki/venn.nvim.git) Toggle draw box | **n** |

<!-- keymaps:end -->

## Plugins

<!-- plugins:start -->

- [asyncrun.vim](https://github.com/skywind3000/asyncrun.vim)
- [asynctasks.vim](https://github.com/skywind3000/asynctasks.vim)
- [blink.cmp](https://github.com/saghen/blink.cmp)
- [blink.lib](https://github.com/saghen/blink.lib)
- [coerce.nvim](https://github.com/gregorias/coerce.nvim)
- [conform.nvim](https://github.com/stevearc/conform.nvim)
- [everforest](https://github.com/sainnhe/everforest)
- [fidget.nvim](https://github.com/j-hui/fidget.nvim)
- [flash.nvim](https://github.com/folke/flash.nvim)
- [folio.nvim](https://github.com/liubang/folio.nvim)
- [friendly-snippets](https://github.com/rafamadriz/friendly-snippets)
- [gitsigns.nvim](https://github.com/lewis6991/gitsigns.nvim)
- [grug-far.nvim](https://github.com/MagicDuck/grug-far.nvim)
- [gruvbox-material](https://github.com/sainnhe/gruvbox-material)
- [lazy.nvim](https://github.com/folke/lazy.nvim)
- [lazydev.nvim](https://github.com/folke/lazydev.nvim)
- [lualine.nvim](https://github.com/nvim-lualine/lualine.nvim)
- [mason-lspconfig.nvim](https://github.com/mason-org/mason-lspconfig.nvim)
- [mason.nvim](https://github.com/mason-org/mason.nvim)
- [mini.align](https://github.com/nvim-mini/mini.align)
- [mini.cursorword](https://github.com/nvim-mini/mini.cursorword)
- [mini.files](https://github.com/nvim-mini/mini.files)
- [mini.icons](https://github.com/nvim-mini/mini.icons)
- [mini.pairs](https://github.com/nvim-mini/mini.pairs)
- [mini.surround](https://github.com/nvim-mini/mini.surround)
- [mini.tabline](https://github.com/nvim-mini/mini.tabline)
- [neogen](https://github.com/danymat/neogen)
- [nvim-highlight-colors](https://github.com/brenoprata10/nvim-highlight-colors)
- [nvim-jdtls](https://github.com/mfussenegger/nvim-jdtls)
- [nvim-lint](https://github.com/mfussenegger/nvim-lint)
- [nvim-lspconfig](https://github.com/neovim/nvim-lspconfig)
- [nvim-navic](https://github.com/SmiteshP/nvim-navic)
- [nvim-treesitter](https://github.com/nvim-treesitter/nvim-treesitter)
- [outline.nvim](https://github.com/hedyhli/outline.nvim)
- [plenary.nvim](https://github.com/nvim-lua/plenary.nvim)
- [schemastore.nvim](https://github.com/b0o/schemastore.nvim)
- [snacks.nvim](https://github.com/folke/snacks.nvim)
- [spring-boot.nvim](https://github.com/JavaHello/spring-boot.nvim)
- [toggleterm.nvim](https://github.com/akinsho/toggleterm.nvim)
- [venn.nvim](https://github.com/jbyuki/venn.nvim)
- [vim-diagon](https://github.com/willchao612/vim-diagon)
- [vim-matchup](https://github.com/andymass/vim-matchup)
- [vimtex](https://github.com/lervag/vimtex)

<!-- plugins:end -->
