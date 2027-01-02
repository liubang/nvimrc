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

local configured = false
local composed_callbacks = setmetatable({}, { __mode = "k" })

local function compose_on_attach(upstream_on_attach, server_on_attach)
  if not server_on_attach then
    return upstream_on_attach
  end
  if not upstream_on_attach or composed_callbacks[upstream_on_attach] then
    return server_on_attach
  end
  local wrapped = function(client, bufnr)
    upstream_on_attach(client, bufnr)
    server_on_attach(client, bufnr)
  end
  composed_callbacks[wrapped] = true
  return wrapped
end

function M.on_attach(_, bufnr)
  local bufopts = { noremap = true, silent = true, buf = bufnr }
  local function map(lhs, rhs, desc, mode)
    vim.keymap.set(mode or "n", lhs, rhs, vim.tbl_extend("force", bufopts, { desc = desc }))
  end

  -- stylua: ignore start
  map("<Leader>gd", function() Snacks.picker.lsp_definitions() end, "LSP definitions")
  map("<Leader>gD", function() Snacks.picker.lsp_declarations() end, "LSP declarations")
  map("<Leader>gi", function() Snacks.picker.lsp_implementations() end, "LSP implementations")
  map("<Leader>gr", function() Snacks.picker.lsp_references() end, "LSP references")
  map("<Leader>gy", function() Snacks.picker.lsp_type_definitions() end, "LSP type definitions")
  map("<Leader>gw", function() Snacks.picker.lsp_workspace_symbols() end, "LSP workspace symbols")
  map("<Leader>go", function() Snacks.picker.lsp_symbols() end, "LSP document symbols")
  map("<Leader>gc", function() Snacks.picker.lsp_incoming_calls() end, "LSP incoming calls")
  map("<Leader>gC", function() Snacks.picker.lsp_outgoing_calls() end, "LSP outgoing calls")
  map("<Leader>rn", vim.lsp.buf.rename, "LSP rename")
  map("<Leader>ca", vim.lsp.buf.code_action, "LSP code actions", { "n", "x" })
  map("<Leader>ee", function() vim.diagnostic.open_float({ scope = "line" }) end, "Line diagnostics")
  map("<Leader>es", function() Snacks.picker.diagnostics_buffer() end, "Buffer diagnostics")
  map("<Leader>eS", function() Snacks.picker.diagnostics() end, "Workspace diagnostics")
  map("<C-k>", function() vim.lsp.buf.hover({ max_height = 20, max_width = 140, border = "rounded" }) end, "Hover documentation")
  map("<C-h>", function() vim.lsp.buf.signature_help({ max_height = 20, max_width = 140, border = "rounded" }) end, "Signature help")
  map("<Leader>uh", function()
    local enabled = vim.lsp.inlay_hint.is_enabled({ bufnr = bufnr })
    vim.lsp.inlay_hint.enable(not enabled, { bufnr = bufnr })
  end, "Toggle inlay hints")
  -- stylua: ignore end
end

function M.extend(server_opts, upstream_on_attach)
  server_opts = server_opts and vim.deepcopy(server_opts) or {}
  server_opts.on_attach = compose_on_attach(upstream_on_attach, server_opts.on_attach)
  return server_opts
end

function M.command(server, server_opts)
  local command = (server_opts or {}).cmd
  if not command then
    local upstream = vim.lsp.config[server]
    command = upstream and upstream.cmd or nil
  end
  if type(command) == "table" then
    return command[1]
  end
  if type(command) == "string" then
    return command
  end
end

function M.enable(server, server_opts)
  local command = M.command(server, server_opts)
  if command and vim.fn.executable(command) ~= 1 then
    return false, command
  end

  if server_opts and next(server_opts) ~= nil then
    local upstream = vim.lsp.config[server]
    local upstream_on_attach = upstream and upstream.on_attach or nil
    vim.lsp.config(server, M.extend(server_opts, upstream_on_attach))
  end
  vim.lsp.enable(server)
  return true, command
end

function M.setup()
  if configured then
    return
  end
  configured = true

  vim.lsp.config("*", {
    flags = {
      debounce_text_changes = 150,
      allow_incremental_sync = true,
    },
  })

  vim.api.nvim_create_autocmd("LspAttach", {
    group = vim.api.nvim_create_augroup("VenuxLspAttach", { clear = true }),
    callback = function(args)
      local client = vim.lsp.get_client_by_id(args.data.client_id)
      M.on_attach(client, args.buf)
    end,
  })

  vim.diagnostic.config({
    source = true,
    signs = true,
    virtual_text = false,
    severity_sort = true,
    update_in_insert = false,
    underline = false,
    float = {
      spacing = 4,
      border = "rounded",
      focusable = true,
      header = { " Diagnostics ", "Title" },
      max_width = 80,
      prefix = " ",
      scope = "line",
      source = true,
      suffix = " ",
    },
  })
end

return M
