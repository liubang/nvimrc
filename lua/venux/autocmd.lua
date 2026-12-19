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

local filetype_commands_group = vim.api.nvim_create_augroup("FILETYPE_COMMANDS", { clear = true })

-- close lspinfo popup and help,qf buffers with q {{{
vim.api.nvim_create_autocmd("FileType", {
  group = filetype_commands_group,
  pattern = {
    "checkhealth",
    "grug-far",
    "notify",
    "tsplayground",
    "lspinfo",
    "lsp-installer",
    "help",
    "qf",
  },
  callback = function(event)
    vim.bo[event.buf].buflisted = false
    vim.schedule(function()
      if not vim.api.nvim_buf_is_valid(event.buf) then
        return
      end
      vim.keymap.set("n", "q", function()
        pcall(vim.cmd, "close")
        pcall(vim.api.nvim_buf_delete, event.buf, { force = true })
      end, {
        buf = event.buf,
        silent = true,
        desc = "Quit buffer",
      })
    end)
  end,
}) -- }}}

local special_settings_group = vim.api.nvim_create_augroup("SPECIAL_SETTINGS", { clear = true })

-- create missing parent directories automatically {{{
vim.api.nvim_create_autocmd("BufNewFile", {
  group = special_settings_group,
  callback = function()
    vim.api.nvim_create_autocmd("BufWritePre", {
      buf = 0,
      once = true,
      callback = function()
        local path = vim.fn.expand("%:p:h")
        if path ~= "" and vim.fn.isdirectory(path) == 0 then
          vim.fn.mkdir(path, "p")
        end
      end,
      desc = "create missing parent directories automatically",
    })
  end,
}) -- }}}

-- go to last loc when opening a buffer {{{
vim.api.nvim_create_autocmd("BufReadPost", {
  group = special_settings_group,
  callback = function()
    local mark = vim.api.nvim_buf_get_mark(0, '"')
    local lcount = vim.api.nvim_buf_line_count(0)
    if mark[1] > 0 and mark[1] <= lcount then
      pcall(vim.api.nvim_win_set_cursor, 0, mark)
    end
  end,
}) -- }}}

-- yank highlight (replaces smartyank.nvim)
vim.api.nvim_create_autocmd("TextYankPost", {
  group = special_settings_group,
  callback = function()
    vim.hl.hl_op({ higroup = "IncSearch", timeout = 200 })
  end,
})

-- vim: fdm=marker fdl=0
