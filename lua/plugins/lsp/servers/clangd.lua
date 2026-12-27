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

local function get_default_drivers(binaries)
  if vim.env["CLANGD_DRIVERS"] then
    return vim.env["CLANGD_DRIVERS"]
  end
  local path_list = {}
  for _, binary in ipairs(binaries) do
    local path = vim.fn.exepath(binary)
    if path ~= "" then
      table.insert(path_list, path)
    end
  end
  return table.concat(path_list, ",")
end

local luv = vim.uv
local cpu = luv.available_parallelism()
local large_cpp_filetypes = {
  c = true,
  ["c.doxygen"] = true,
  cpp = true,
  ["cpp.doxygen"] = true,
  objc = true,
  objcpp = true,
  cuda = true,
}

local function is_large_cpp_buffer(buf)
  local filetype = vim.bo[buf].filetype
  if not large_cpp_filetypes[filetype] then
    return false
  end

  local ok, stat = pcall(vim.uv.fs_stat, vim.api.nvim_buf_get_name(buf))
  if ok and stat and stat.size and stat.size > 256 * 1024 then
    return true
  end

  return vim.api.nvim_buf_line_count(buf) > 5000
end

local function get_clangd_cmd()
  local cmd = {
    "clangd",
    "-j=" .. math.max(1, math.floor(cpu / 2)),
    "--background-index",
    "--pch-storage=memory",
    "--function-arg-placeholders",
    "--clang-tidy",
    "--header-insertion=never",
    "--completion-style=detailed",
    "--enable-config",
    "--fallback-style=google",
    "--limit-references=1000",
    "--limit-results=100",
    "--log=error",
  }
  if not require("venux.utils.util").is_mac then
    table.insert(cmd, "--malloc-trim")
    local drivers = get_default_drivers({ "clang++", "clang", "gcc", "g++" })
    if drivers ~= "" then
      table.insert(cmd, "--query-driver=" .. drivers)
    end
  elseif vim.env["CLANGD_DRIVERS"] and vim.env["CLANGD_DRIVERS"] ~= "" then
    table.insert(cmd, "--query-driver=" .. vim.env["CLANGD_DRIVERS"])
  end
  return cmd
end

--- Implements the off-spec textDocument/switchSourceHeader method.
--- @param buf integer
local function switch_source_header(client, buf)
  client:request("textDocument/switchSourceHeader", vim.lsp.util.make_text_document_params(buf), function(err, result)
    if err then
      vim.notify(err.message, vim.log.levels.ERROR)
      return
    end
    if not result then
      vim.notify("Corresponding file could not be determined", vim.log.levels.WARN)
      return
    end
    vim.cmd.edit(vim.uri_to_fname(result))
  end)
end

return {
  cmd = get_clangd_cmd(),
  -- disable proto type
  filetypes = { "c", "c.doxygen", "cpp", "cpp.doxygen", "objc", "objcpp", "cuda" },
  init_options = {
    clangdFileStatus = true,
    usePlaceholders = true,
    completeUnimported = true,
  },
  on_attach = function(client, buf)
    if is_large_cpp_buffer(buf) then
      vim.lsp.semantic_tokens.enable(false, { bufnr = buf })
    end

    vim.api.nvim_buf_create_user_command(buf, "ClangdSwitchSourceHeader", function()
      switch_source_header(client, buf)
    end, {
      bar = true,
      desc = "clangd: Switch Between Source and Header File",
    })
    vim.keymap.set("n", "grs", "<Cmd>ClangdSwitchSourceHeader<CR>", {
      buf = buf,
      desc = "clangd: Switch Between Source and Header File",
    })

    vim.api.nvim_create_autocmd("LspDetach", {
      group = vim.api.nvim_create_augroup("conf_lsp_attach_detach", { clear = false }),
      buf = buf,
      callback = function(args)
        if args.data.client_id == client.id then
          pcall(vim.keymap.del, "n", "grs", { buf = buf })
          pcall(vim.api.nvim_buf_del_user_command, buf, "ClangdSwitchSourceHeader")
          return true -- Delete this autocmd.
        end
      end,
    })
  end,
}
