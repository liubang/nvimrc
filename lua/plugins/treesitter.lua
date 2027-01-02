-- Copyright (c) 2024 The Authors. All rights reserved.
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

-- Official nvim-treesitter (main branch for Neovim 0.12+).
-- Manages parsers and queries; highlighting, folding, and selection use Neovim 0.12 built-ins.
local ensure_installed = {
  "bash",
  "zsh",
  "go",
  "rust",
  "python",
  "java",
  "json",
  "proto",
  "gomod",
  "gosum",
  "gowork",
  "sql",
  "regex",
  "tlaplus",
}

local function install_missing(ts)
  local missing = vim.tbl_filter(function(lang)
    return #vim.api.nvim_get_runtime_file("parser/" .. lang .. ".*", false) == 0
  end, ensure_installed)
  if #missing > 0 then
    ts.install(missing)
  end
end

return {
  "nvim-treesitter/nvim-treesitter",
  branch = "main",
  lazy = false,
  build = ":TSUpdate",
  keys = {
    { "<Leader>i", desc = "Treesitter Increment Selection" },
    { "<Leader>i", desc = "Treesitter Increment Selection", mode = "x" },
    { "<Leader>I", desc = "Treesitter Decrement Selection", mode = "x" },
  },
  opts = {
    ensure_installed = ensure_installed,
  },
  config = function()
    local ts = require("nvim-treesitter")
    ts.setup({})
    require("venux.treesitter").setup()

    vim.api.nvim_create_user_command("TSInstallMissing", function()
      install_missing(ts)
    end, { desc = "Install missing configured Treesitter parsers" })

    if #vim.api.nvim_list_uis() > 0 and vim.fn.executable("tree-sitter") == 1 then
      vim.schedule(function()
        install_missing(ts)
      end)
    end
  end,
}
