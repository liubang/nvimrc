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

vim.api.nvim_create_user_command("Filepath", function() -- {{{
  ---@diagnostic disable-next-line: param-type-mismatch
  vim.notify(vim.fn.expand("%:p"), vim.log.levels.INFO, {
    title = "Filename",
    timeout = 3000,
  })
end, { nargs = 0 }) -- }}}

vim.api.nvim_create_user_command("YankFilename", function() -- {{{
  local name = vim.fn.expand("%:t")
  vim.fn.setreg('"', name)
  pcall(vim.fn.setreg, "+", name)
end, { nargs = 0 }) -- }}}

vim.api.nvim_create_user_command("YankFilepath", function() -- {{{
  local path = vim.fn.expand("%:p")
  vim.fn.setreg('"', path)
  pcall(vim.fn.setreg, "+", path)
end, { nargs = 0 }) -- }}}

vim.api.nvim_create_user_command("CopyRight", function() -- {{{
  require("venux.utils.comment").copy_right_apache()
end, { nargs = 0 }) -- }}}

vim.api.nvim_create_user_command("AddFileHeader", function() -- {{{
  require("venux.utils.comment").add_fileheader()
end, { nargs = 0 }) -- }}}

vim.api.nvim_create_user_command("TrimWhiteSpace", function() -- {{{
  require("venux.utils.util").trim_whitespace()
end, { nargs = 0 }) -- }}}

vim.api.nvim_create_user_command("DocUpdate", function() -- {{{
  require("venux.utils.doc").update()
end, { nargs = 0 }) -- }}}

vim.api.nvim_create_user_command("Tasks", function() -- {{{
  require("snacks.tasks").tasks()
end, { nargs = 0 }) -- }}}

vim.api.nvim_create_user_command("BazelBuild", function() -- {{{
  require("snacks.bazel").build()
end, { nargs = 0 }) -- }}}

vim.api.nvim_create_user_command("BazelRun", function() -- {{{
  require("snacks.bazel").run()
end, { nargs = 0 }) -- }}}

vim.api.nvim_create_user_command("BazelTests", function() -- {{{
  require("snacks.bazel").test()
end, { nargs = 0 }) -- }}}

vim.api.nvim_create_user_command("KeyFinder", function() -- {{{
  require("venux.utils.keyfinder").open()
end, { nargs = 0 }) -- }}}

vim.api.nvim_create_user_command("LspStatus", function()
  local ok, servers = pcall(require, "plugins.lsp.servers")
  if not ok then
    vim.notify(("Failed to inspect LSP servers: %s"):format(servers), vim.log.levels.ERROR)
    return
  end

  if servers.refresh then
    servers.refresh()
  end
  local status = servers.status()
  if vim.tbl_isempty(status) then
    vim.notify(
      "LSP servers initialize on the first source file. Open a file and run :LspStatus again.",
      vim.log.levels.WARN
    )
    return
  end

  local names = vim.tbl_keys(status)
  table.sort(names)
  local lines = {}
  for _, server in ipairs(names) do
    local item = status[server]
    lines[#lines + 1] = ("%s %-28s %s"):format(item.available and "OK  " or "MISS", server, item.command)
  end
  vim.notify(table.concat(lines, "\n"), vim.log.levels.INFO, {
    title = "LSP Servers",
    timeout = 8000,
  })
end, { desc = "Show configured LSP servers and executable status" })

-- vim: fdm=marker fdl=0
