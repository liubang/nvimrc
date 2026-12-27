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

local uname = vim.uv.os_uname()
math.randomseed(os.time())

local M = {}
M.is_win = uname.sysname == "Windows_NT"
M.is_mac = uname.sysname == "Darwin"
M.is_linux = uname.sysname == "Linux"

M.is_x86 = uname.machine == "x86_64"
M.is_arm = uname.machine == "arm64" or uname.machine == "aarch64"

M.open = function(file)
  vim.ui.open(file)
end

M.uuid = function() --{{{
  local template = "xxxxxxxx-xxxx-4xxx-yxxx-xxxxxxxxxxxx"
  local out
  local function subs(c)
    local v = (((c == "x") and math.random(0, 15)) or math.random(8, 11))
    return string.format("%x", v)
  end
  out = template:gsub("[xy]", subs)
  return out
end --}}}

local charset = {} -- Random String {{{
for i = 48, 57 do
  table.insert(charset, string.char(i))
end
for i = 65, 90 do
  table.insert(charset, string.char(i))
end
for i = 97, 122 do
  table.insert(charset, string.char(i))
end
M.random_string = function(length)
  local result = {}
  for _ = 1, length do
    result[#result + 1] = charset[math.random(1, #charset)]
  end
  return table.concat(result)
end --}}}

---Runs the command in shell.
---@param command string
---@return string[]
M.shell = function(command) --{{{
  local shell, flag = "sh", "-c"
  if M.is_win then
    shell = vim.env.COMSPEC or "cmd.exe"
    flag = "/c"
  end
  local result = vim.system({ shell, flag, command }, { text = true }):wait()
  if result.code ~= 0 or not result.stdout then
    return {}
  end
  return vim.split(result.stdout, "\n", { trimempty = true })
end --}}}

M.sep = function() -- {{{
  if M.is_win then
    return "\\"
  end
  return "/"
end -- }}}

M.rel_path = function(folder) -- {{{
  local mod = "%:p"
  if folder then
    mod = "%:p:h"
  end
  local fpath = vim.fn.expand(mod)
  local workfolders = vim.lsp.buf.list_workspace_folders()
  if vim.fn.empty(workfolders) == 0 then
    fpath = "." .. fpath:sub(#workfolders[1] + 1)
  else
    fpath = vim.fn.fnamemodify(vim.fn.expand(mod), ":p:.")
  end
  if fpath:sub(#fpath) == M.sep() then
    fpath = fpath:sub(1, #fpath - 1)
  end
  return fpath
end -- }}}

M.trim_whitespace = function() -- {{{
  if not vim.bo.modifiable or vim.bo.binary or vim.bo.filetype == "diff" then
    return
  end
  local ok, val = pcall(vim.api.nvim_buf_get_var, 0, "DISABLE_TRIM_WHITESPACES")
  if ok and val then
    return
  end
  local cursor = vim.api.nvim_win_get_cursor(0)
  vim.cmd([[keeppatterns %s/\s\+$//e]])
  vim.cmd([[silent! %s#\($\n\s*\)\+\%$##]])
  local row = math.min(cursor[1], vim.api.nvim_buf_line_count(0))
  local line = vim.api.nvim_buf_get_lines(0, row - 1, row, true)[1] or ""
  local col = math.min(cursor[2], math.max(#line - 1, 0))
  vim.api.nvim_win_set_cursor(0, { row, col })
end -- }}}

M.rtrim = function(s) -- {{{
  local n = #s
  while n > 0 and s:find("^%s", n) do
    n = n - 1
  end
  return s:sub(1, n)
end -- }}}

M.ltrim = function(s) -- {{{
  return (s:gsub("^%s*", ""))
end -- }}}

M.trim = function(s) -- {{{
  return (s:gsub("^%s*(.-)%s*$", "%1"))
end -- }}}

local file_size_suffixes = { "B", "KB", "MB", "GB" }

local function resolve_buf(buf)
  return type(buf) == "number" and buf or 0
end

function M.update_file_size(buf) -- {{{
  buf = resolve_buf(buf)
  local file = vim.api.nvim_buf_get_name(buf)
  if file == "" then
    vim.b[buf].venux_file_size = ""
    return ""
  end

  local stat = vim.uv.fs_stat(file)
  local size = stat and stat.size or 0
  if size <= 0 then
    vim.b[buf].venux_file_size = ""
    return ""
  end

  local i = 1
  while size > 1024 and i < #file_size_suffixes do
    size = size / 1024
    i = i + 1
  end

  local format = i == 1 and "[%d%s]" or "[%.1f%s]"
  local formatted = string.format(format, size, file_size_suffixes[i])
  vim.b[buf].venux_file_size = formatted
  return formatted
end -- }}}

function M.file_size_format(buf) -- {{{
  buf = resolve_buf(buf)
  local cached = vim.b[buf].venux_file_size
  if cached ~= nil then
    return cached
  end
  return M.update_file_size(buf)
end -- }}}

function M.lineinfo() -- {{{
  local line = vim.fn.line(".")
  local column = vim.fn.col(".")
  return string.format("%d:%d %s", line, column, "[%p%%]")
end -- }}}

-- stylua: ignore
local lsp_names = { --{{{
  clangd                 = "CC",
  gopls                  = "Go",
  rust_analyzer          = "Rust",
  lua_ls                 = "Lua",
  intelephense           = "PHP",
  thriftls               = "Thrift",
  pyright                = "Py",
  basedpyright           = "Py",
  ruff                   = "Ruff",
  bashls                 = "Bash",
  docker_language_server = "Docker",
  ts_ls                  = "TS",
  vtsls                  = "TS",
  eslint                 = "ESLint",
  protols                = "Proto",
  neocmake               = "CMake",
  flux_ls                = "Flux",
  jsonls                 = "JSON",
  sqls                   = "SQL",
  texlab                 = "LaTeX",
  tombi                  = "TOML",
  html                   = "HTML",
  vimls                  = "Vim",
  yamlls                 = "YAML",
  cssls                  = "CSS",
  emmet_ls               = "EMMET",
  jdtls                  = "Java",
  bzl                    = "bzl",
  ["spring-boot"]        = "Spring",
  nginx_language_server  = "Nginx",
}
--}}}

function M.lsp_clients_format() -- {{{
  local clients = {}
  for _, client in pairs(vim.lsp.get_clients({ bufnr = 0 })) do
    local name = lsp_names[client.name] or client.name
    clients[#clients + 1] = name
  end
  -- nf-md-lan_connect + nf-md-plus_circle_multiple_outline
  return "󰌘  " .. table.concat(clients, " 󰐘  ")
end -- }}}

function M.mode_format() -- {{{
  -- nf-dev-vim
  if vim.b.venn_enabled == true then
    -- show drawing box
    return "󰇟 " .. require("lualine.utils.mode").get_mode()
  else
    return " " .. require("lualine.utils.mode").get_mode()
  end
end -- }}}

return M

-- vim: fdm=marker fdl=0
