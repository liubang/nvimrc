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
-- Created: 2026/06/14 16:58

local MAX_AUTOFORMAT_BYTES = 256 * 1024
local MAX_AUTOFORMAT_LINES = 5000

local function is_large_buffer(bufnr)
  if vim.bo[bufnr].filetype == "bigfile" then
    return true
  end
  local name = vim.api.nvim_buf_get_name(bufnr)
  if name ~= "" then
    local stat = vim.uv.fs_stat(name)
    if stat and stat.size and stat.size > MAX_AUTOFORMAT_BYTES then
      return true
    end
  end
  return vim.api.nvim_buf_line_count(bufnr) > MAX_AUTOFORMAT_LINES
end

return {
  "stevearc/conform.nvim",
  event = { "BufWritePre" },
  cmd = { "ConformInfo" },
  keys = {
    {
      "<Leader>fm",
      function()
        local lsp_format = vim.bo.filetype == "go" and "last" or "fallback"
        require("conform").format({ async = true, lsp_format = lsp_format })
      end,
      mode = { "n", "v" },
      desc = "Format buffer",
    },
  },
  opts = {
    default_format_opts = { stop_after_first = true },
    format_on_save = function(bufnr)
      if vim.g.disable_autoformat or vim.b[bufnr].disable_autoformat or is_large_buffer(bufnr) then
        return
      end
      local ft = vim.bo[bufnr].filetype
      if ft == "go" then
        return { timeout_ms = 1000, lsp_format = "last" }
      end
      if ft == "lua" then
        return { timeout_ms = 500, lsp_format = "fallback" }
      end
      if ft == "python" then
        return { timeout_ms = 1000, lsp_format = "fallback" }
      end
    end,
    formatters_by_ft = {
      lua = { "stylua" },
      asm = { "asmfmt" },
      bzl = { "buildifier" },
      go = { "goimports" },
      python = { "ruff_organize_imports", "ruff_format", stop_after_first = false },
      css = { "prettier" },
      graphql = { "prettier" },
      handlebars = { "prettier" },
      html = { "prettier" },
      javascript = { "prettier" },
      javascriptreact = { "prettier" },
      json = { "prettier" },
      jsonc = { "prettier" },
      less = { "prettier" },
      markdown = { "prettier" },
      mdx = { "prettier" },
      scss = { "prettier" },
      typescript = { "prettier" },
      typescriptreact = { "prettier" },
      vue = { "prettier" },
      yaml = { "prettier" },
      sh = { "shfmt" },
      bash = { "shfmt" },
      zsh = { "shfmt" },
      sql = { "sql_formatter" },
    },
    formatters = {
      shfmt = {
        prepend_args = { "-i", "4", "-ci", "-bn" },
      },
      sql_formatter = {
        prepend_args = {
          "--config=" .. vim.fn.stdpath("config") .. "/data/sql-formatter/sql-formatter.json",
        },
      },
    },
  },
}
