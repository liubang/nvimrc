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
  "saghen/blink.cmp",
  -- BufReadPre/BufNewFile loads blink before LSP clients initialize so they
  -- receive its capabilities; the other events cover insert and cmdline sessions.
  event = { "BufReadPre", "BufNewFile", "InsertEnter", "CmdlineEnter" },

  dependencies = {
    "saghen/blink.lib",
    "rafamadriz/friendly-snippets",
  },
  build = function()
    local cmp = require("blink.cmp")
    if vim.fn.executable("cargo") == 1 then
      cmp.build():pwait()
    else
      cmp.download():pwait()
    end
  end,
  opts_extend = {
    "sources.default",
  },
  opts = {
    snippets = { preset = "default" },
    sources = {
      default = { "lsp", "path", "snippets", "buffer" },
      per_filetype = {
        lua = { inherit_defaults = true, "lazydev" },
      },
      providers = {
        lazydev = {
          name = "LazyDev",
          module = "lazydev.integrations.blink",
          score_offset = 100,
        },
        cmdline = {
          min_keyword_length = function(ctx)
            if ctx.mode == "cmdline" and string.find(ctx.line, " ") == nil then
              return 3
            end
            return 0
          end,
        },
      },
    },
    completion = {
      documentation = { auto_show = false },
      ghost_text = { enabled = false },
      list = {
        selection = { preselect = true, auto_insert = false },
      },
    },
    cmdline = {
      enabled = true,
      keymap = { preset = "cmdline" },
    },
    fuzzy = {
      implementation = "prefer_rust_with_warning",
    },
    signature = { enabled = false },
    keymap = {
      preset = "enter",
      ["<Up>"] = {},
      ["<Down>"] = {},
      ["<C-k>"] = { "select_prev", "fallback_to_mappings" },
      ["<C-j>"] = { "select_next", "fallback_to_mappings" },
    },
  },
}
