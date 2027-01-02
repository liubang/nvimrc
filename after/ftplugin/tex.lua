-- Copyright (c) 2026 The Authors. All rights reserved.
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

vim.opt_local.conceallevel = 2
vim.opt_local.wrap = true
vim.opt_local.linebreak = true
vim.opt_local.spell = true
vim.opt_local.spelllang = { "en_us", "cjk" }

local buf = vim.api.nvim_get_current_buf()

-- Avoid auto-pairing single quotes (e.g. derivatives f'(x) and ``quotes'').
vim.keymap.set("i", "'", "'", { buf = buf, silent = true, desc = "Literal apostrophe in TeX" })

local function plug(mode, lhs, rhs, desc)
  vim.keymap.set(mode, lhs, rhs, { buf = buf, remap = true, silent = true, desc = desc })
end

-- Compilation, viewing, TOC, and project actions
plug("n", "<Leader>ll", "<Plug>(vimtex-compile)", "LaTeX toggle continuous compile")
plug("n", "<Leader>ls", "<Plug>(vimtex-compile-ss)", "LaTeX compile once")
plug("n", "<Leader>lk", "<Plug>(vimtex-stop)", "LaTeX stop compiler")
plug("n", "<Leader>lv", "<Plug>(vimtex-view)", "LaTeX forward search / view PDF")
plug("n", "<Leader>lt", "<Plug>(vimtex-toc-toggle)", "LaTeX toggle TOC")
plug("n", "<Leader>le", "<Plug>(vimtex-errors)", "LaTeX show compile errors")
plug("n", "<Leader>lc", "<Plug>(vimtex-clean)", "LaTeX clean auxiliary files")
plug("n", "<Leader>lC", "<Plug>(vimtex-clean-full)", "LaTeX clean aux and output files")
plug("n", "<Leader>li", "<Plug>(vimtex-info)", "LaTeX project info")
vim.keymap.set("n", "<Leader>lw", "<Cmd>VimtexCountWords<CR>", { buf = buf, silent = true, desc = "LaTeX word count" })

-- Surround-like environment, command, math, and delimiter operators
plug("n", "dse", "<Plug>(vimtex-env-delete)", "Delete surrounding LaTeX env")
plug("n", "cse", "<Plug>(vimtex-env-change)", "Change surrounding LaTeX env")
plug("n", "tse", "<Plug>(vimtex-env-toggle-star)", "Toggle starred LaTeX env")
plug("n", "dsc", "<Plug>(vimtex-cmd-delete)", "Delete surrounding LaTeX command")
plug("n", "csc", "<Plug>(vimtex-cmd-change)", "Change surrounding LaTeX command")
plug("n", "ds$", "<Plug>(vimtex-env-delete-math)", "Delete surrounding math env")
plug("n", "cs$", "<Plug>(vimtex-env-change-math)", "Change surrounding math env")
plug("n", "tsd", "<Plug>(vimtex-delim-toggle-modifier)", "Toggle \\left/\\right delimiters")

-- Text objects for environments, commands, math, and delimiters
plug({ "x", "o" }, "ie", "<Plug>(vimtex-ie)", "Inner LaTeX environment")
plug({ "x", "o" }, "ae", "<Plug>(vimtex-ae)", "Around LaTeX environment")
plug({ "x", "o" }, "ic", "<Plug>(vimtex-ic)", "Inner LaTeX command")
plug({ "x", "o" }, "ac", "<Plug>(vimtex-ac)", "Around LaTeX command")
plug({ "x", "o" }, "i$", "<Plug>(vimtex-i$)", "Inner LaTeX math")
plug({ "x", "o" }, "a$", "<Plug>(vimtex-a$)", "Around LaTeX math")
plug({ "x", "o" }, "id", "<Plug>(vimtex-id)", "Inner LaTeX delimiter")
plug({ "x", "o" }, "ad", "<Plug>(vimtex-ad)", "Around LaTeX delimiter")
