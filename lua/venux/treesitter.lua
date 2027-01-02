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
-- Created: 2026/05/16 19:32

-- Neovim 0.12+ built-in treesitter configuration.
-- Handles large file protection, fold, and incremental selection.

local M = {}

-- 大文件判断阈值
local MAX_FILESIZE = 256 * 1024 -- 256 KB
local MAX_LINES = 5000

---@param buf integer
---@return boolean
local function is_large_file(buf)
  local ok, stat = pcall(vim.uv.fs_stat, vim.api.nvim_buf_get_name(buf))
  if ok and stat and stat.size and stat.size > MAX_FILESIZE then
    return true
  end
  return vim.api.nvim_buf_line_count(buf) > MAX_LINES
end

local SKIP_FOLD_FILETYPES = {
  bigfile = true,
  Outline = true,
  ["grug-far"] = true,
  snacks_dashboard = true,
  snacks_picker_input = true,
  snacks_picker_list = true,
  snacks_picker_preview = true,
}

local SKIP_FOLD_BUFTYPES = {
  acwrite = true,
  help = true,
  prompt = true,
  quickfix = true,
  terminal = true,
}

-- Fold 设置：小文件使用 treesitter foldexpr，大文件用 indent
---@param buf integer
local function set_fold(buf)
  if SKIP_FOLD_FILETYPES[vim.bo[buf].filetype] or SKIP_FOLD_BUFTYPES[vim.bo[buf].buftype] then
    return
  end

  local wins = vim.fn.win_findbuf(buf)
  if #wins == 0 then
    return
  end

  local large_file = is_large_file(buf)
  local foldmethod = large_file and "indent" or "expr"
  local foldexpr = large_file and "" or "v:lua.vim.treesitter.foldexpr()"
  for _, win in ipairs(wins) do
    local current_method = vim.wo[win].foldmethod
    if not vim.wo[win].diff and current_method ~= "marker" and current_method ~= "diff" then
      vim.api.nvim_set_option_value("foldmethod", foldmethod, { win = win })
      vim.api.nvim_set_option_value("foldexpr", foldexpr, { win = win })
    end
  end
end

-- Treesitter 高亮与大文件降级：小文件自动启用内置高亮，大文件停止高亮并回退 indent fold
local function setup_highlight_and_large_file()
  vim.api.nvim_create_autocmd("FileType", {
    group = vim.api.nvim_create_augroup("TreesitterLargeFile", { clear = true }),
    callback = function(ev)
      local buf = ev.buf
      if SKIP_FOLD_FILETYPES[vim.bo[buf].filetype] or SKIP_FOLD_BUFTYPES[vim.bo[buf].buftype] then
        return
      end
      if is_large_file(buf) then
        vim.treesitter.stop(buf)
        set_fold(buf)
        return
      end
      -- Only start Treesitter highlighting when a valid highlights query exists;
      -- otherwise keep Vim's built-in syntax highlighting instead of rendering uncolored text.
      local lang = vim.treesitter.language.get_lang(vim.bo[buf].filetype)
      if not lang then
        return
      end
      local ok_q, query = pcall(vim.treesitter.query.get, lang, "highlights")
      if ok_q and query then
        pcall(vim.treesitter.start, buf, lang)
      end
    end,
  })
end

local function setup_fold()
  vim.api.nvim_create_autocmd({ "BufWinEnter", "BufReadPost", "BufNewFile" }, {
    group = vim.api.nvim_create_augroup("TreesitterFold", { clear = true }),
    callback = function(ev)
      set_fold(ev.buf)
    end,
  })
end

-- 使用 Neovim 0.12 内置实现维护基于 treesitter 节点的增量选择
local function setup_incremental_selection()
  local function select(target)
    return function()
      vim.treesitter.select(target, vim.v.count1)
    end
  end

  local select_parent = select("parent")
  vim.keymap.set("n", "<Leader>i", select_parent, { desc = "Treesitter Increment Selection" })
  vim.keymap.set("x", "<Leader>i", select_parent, { desc = "Treesitter Increment Selection" })
  vim.keymap.set("x", "<Leader>I", select("child"), { desc = "Treesitter Decrement Selection" })
end

--- 初始化内置 treesitter 相关配置
function M.setup()
  vim.treesitter.language.register("sql", "hql")
  vim.treesitter.language.register("sql", "tql")
  vim.treesitter.language.register("tlaplus", "tla")
  setup_highlight_and_large_file()
  setup_fold()
  setup_incremental_selection()
end

return M
