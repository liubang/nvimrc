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

return {
  {
    "mason-org/mason-lspconfig.nvim",
    cmd = {
      "Mason",
      "MasonUpdate",
      "MasonInstall",
      "MasonUninstall",
      "MasonUninstallAll",
      "MasonLog",
      "LspInstall",
      "LspUninstall",
    },
    dependencies = { "mason-org/mason.nvim" },
    opts = {
      automatic_enable = false,
      ensure_installed = {
        "clangd",
        "gopls",
        "lua_ls",
        "basedpyright",
        "ruff",
        "jsonls",
        "yamlls",
        "vtsls",
        "eslint",
        "bashls",
        "texlab",
        "tombi",
        "neocmake",
        "protols",
        "docker_language_server",
        "jdtls",
      },
    },
  },
  {
    "mason-org/mason.nvim",
    init = function()
      local mason_bin = vim.fn.stdpath("data") .. "/mason/bin"
      local sep = vim.fn.has("win32") == 1 and ";" or ":"
      local path = vim.env.PATH or ""
      if not vim.tbl_contains(vim.split(path, sep, { plain = true }), mason_bin) then
        vim.env.PATH = path == "" and mason_bin or (mason_bin .. sep .. path)
      end
    end,
    opts = {
      registries = {
        "github:mason-org/mason-registry",
      },
      ui = {
        border = "single",
        -- stylua: ignore
        icons = {
          package_pending     = " ",
          package_installed   = "󰄳 ",
          package_uninstalled = " ",
        },
      },
    },
  },
  { "b0o/schemastore.nvim" },
  {
    "folke/lazydev.nvim",
    ft = "lua",
    opts = {
      library = {
        { path = "${3rd}/luv/library", words = { "vim%.uv" } },
      },
    },
  },
  {
    "neovim/nvim-lspconfig",
    event = { "BufReadPre", "BufNewFile" },
    config = function()
      require("plugins.lsp.config").setup()
      require("plugins.lsp.servers").setup()
    end,
  },
}

-- vim: fdm=marker fdl=0
