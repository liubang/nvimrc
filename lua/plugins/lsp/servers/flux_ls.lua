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
-- Created: 2026/05/18 01:12

local command = vim.env.FLUX_LS_BIN
if not command or command == "" then
  command = vim.fn.exepath("flux-ls")
end
if not command or command == "" then
  command = vim.fn.expand("~/workspace/liubang/playground/bazel-bin/cpp/pl/flux/contrib/lsp/flux-ls")
end

return {
  cmd = { command },
  filetypes = { "flux" },
  root_markers = { ".git" },
}
