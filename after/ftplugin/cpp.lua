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

local function get_class_name()
  local bufnr = vim.api.nvim_get_current_buf()
  local expr = vim.treesitter.get_node()
  while expr do
    if expr:type() == "class_specifier" or expr:type() == "struct_specifier" then
      break
    end
    expr = expr:parent()
  end
  if not expr then
    return ""
  end
  local name_nodes = expr:field("name")
  local name_node = name_nodes and name_nodes[1]
  if not name_node then
    return ""
  end
  return vim.treesitter.get_node_text(name_node, bufnr)
end

local function insert_copy_move(action, label)
  local cn = get_class_name()
  if cn == "" then
    vim.notify("Cursor is not inside a named C++ class or struct", vim.log.levels.WARN)
    return
  end
  local row = vim.api.nvim_win_get_cursor(0)[1]
  local indent = vim.api.nvim_buf_get_lines(0, row - 1, row, false)[1]:match("^(%s*)") or ""
  local lines = {
    indent .. "// " .. label .. " copy and move",
    indent .. cn .. "(const " .. cn .. "&) = " .. action .. ";",
    indent .. cn .. "(" .. cn .. "&&) = " .. action .. ";",
    indent .. cn .. "& operator=(const " .. cn .. "&) = " .. action .. ";",
    indent .. cn .. "& operator=(" .. cn .. "&&) = " .. action .. ";",
  }
  vim.api.nvim_buf_set_lines(0, row, row, false, lines)
end

vim.api.nvim_buf_create_user_command(0, "CppDisableCopyMove", function()
  insert_copy_move("delete", "disable")
end, { desc = "Insert deleted C++ copy/move constructors and assignment operators" })

vim.api.nvim_buf_create_user_command(0, "CppDefaultCopyMove", function()
  insert_copy_move("default", "default")
end, { desc = "Insert defaulted C++ copy/move constructors and assignment operators" })
