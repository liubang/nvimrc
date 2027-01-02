-- Copyright (c) 2025 The Authors. All rights reserved.
--
-- Licensed under the Apache License, Version 2.0 (the "License");
-- you may not use this file except in compliance with the License.
-- You may obtain a copy of the License at
--
--      https://www.apache.org/licenses/LICENSE-2.0
--
-- Unless required by applicable law or agreed to in writing, software
-- distributed under the License is distributed on an "AS IS" BASIS,
-- WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
-- See the License for the specific language governing permissions and
-- limitations under the License.

-- Authors: liubang (it.liubang@gmail.com)

return {
  {
    "lervag/vimtex",
    -- Keep eager: plugin/vimtex.vim is lightweight and eager loading preserves
    -- :VimtexInverseSearch and ftplugin load order.
    lazy = false,
    init = function()
      vim.g.tex_flavor = "latex"

      -- Performance: delegate bracket matching to vim-matchup and disable
      -- expensive VimTeX regex indent/folding and insert-mode maps.
      vim.g.vimtex_matchparen_enabled = 0
      vim.g.vimtex_imaps_enabled = 0
      vim.g.vimtex_indent_enabled = 0
      vim.g.tex_indent_items = 0
      vim.g.tex_indent_brace = 0
      vim.g.vimtex_fold_enabled = 0

      -- Keep global mappings off; buffer-local mappings are defined in after/ftplugin/tex.lua.
      vim.g.vimtex_mappings_enabled = 0

      -- Quickfix: never steal focus on build and filter benign LaTeX noise.
      vim.g.vimtex_quickfix_mode = 0
      vim.g.vimtex_quickfix_open_on_warning = 0
      vim.g.vimtex_quickfix_ignore_filters = {
        "Underfull",
        "Overfull",
        "LaTeX Warning: .\\+ float specifier changed to",
        "Package hyperref Warning",
        "Font Warning",
      }

      -- Compiler: align default XeLaTeX engine and build/ output directory with texlab.
      vim.g.vimtex_compiler_method = "latexmk"
      vim.g.vimtex_compiler_latexmk_engines = {
        _ = "-xelatex",
      }
      vim.g.vimtex_compiler_latexmk = {
        aux_dir = "build",
        out_dir = "build",
        callback = 1,
        continuous = 1,
        executable = "latexmk",
        options = {
          "-file-line-error",
          "-interaction=nonstopmode",
          "-synctex=1",
          "-shell-escape",
        },
      }

      -- Viewer: SyncTeX forward search without stealing editor focus on macOS Skim.
      if require("venux.utils.util").is_linux then
        vim.g.vimtex_view_method = "zathura"
      else
        vim.g.vimtex_view_method = "skim"
        vim.g.vimtex_view_skim_sync = 1
        vim.g.vimtex_view_skim_activate = 0
        vim.g.vimtex_view_skim_reading_bar = 1
      end

      vim.g.vimtex_toc_config = {
        name = "TOC",
        split_pos = "vert rightbelow",
        split_width = 36,
        show_help = 0,
        layer_status = {
          content = 1,
          label = 0,
          todo = 1,
          include = 1,
        },
      }

      vim.g.vimtex_syntax_conceal = {
        accents = 1,
        ligatures = 1,
        cites = 1,
        fancy = 1,
        spacing = 1,
        greek = 1,
        math_bounds = 1,
        math_delimiters = 1,
        math_fracs = 1,
        math_super_sub = 1,
        math_symbols = 1,
        sections = 0,
        styles = 1,
      }
    end,
  },
}
