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

local M = {}

---Prepare an exited one-shot runner terminal for log inspection:
---leave terminal mode when focused and bind `q` in Normal mode to close it.
---@param term table|nil
function M.on_runner_exit(term)
  if not term or not term.bufnr then
    return
  end
  local buf = term.bufnr
  vim.schedule(function()
    if not vim.api.nvim_buf_is_valid(buf) then
      return
    end
    if vim.api.nvim_get_current_buf() == buf and vim.api.nvim_get_mode().mode == "t" then
      vim.cmd.stopinsert()
    end
    vim.keymap.set("n", "q", function()
      if term.close then
        pcall(term.close, term)
      else
        pcall(vim.cmd, "close")
      end
      if vim.api.nvim_buf_is_valid(buf) then
        pcall(vim.api.nvim_buf_delete, buf, { force = true })
      end
    end, {
      buf = buf,
      silent = true,
      desc = "Close runner terminal",
    })
  end)
end

---Open a one-shot command in a hidden horizontal toggleterm runner.
---@param cmd string
---@param cwd? string
---@param opts? { close_on_exit?: boolean, silent?: boolean, on_exit?: fun(term: table, job_id: integer, exit_code: integer, event_name: string) }
---@return table
function M.run(cmd, cwd, opts)
  opts = opts or {}
  local Terminal = require("toggleterm.terminal").Terminal
  local close_on_exit = opts.close_on_exit == true
  local user_on_exit = opts.on_exit
  local term = Terminal:new({
    cmd = cmd,
    dir = cwd,
    direction = "horizontal",
    hidden = true,
    close_on_exit = close_on_exit,
    on_exit = function(t, job_id, exit_code, event_name)
      if not close_on_exit then
        M.on_runner_exit(t)
      end
      if user_on_exit then
        user_on_exit(t, job_id, exit_code, event_name)
      end
    end,
  })
  if opts.silent then
    term:spawn()
  else
    term:open()
  end
  return term
end

return M
