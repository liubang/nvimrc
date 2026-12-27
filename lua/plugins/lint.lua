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
-- Created: 2026/06/14 16:58

return {
  "mfussenegger/nvim-lint",
  ft = { "bzl", "yaml" },
  config = function()
    local lint = require("lint")
    lint.linters_by_ft = {
      bzl = { "buildifier" },
      yaml = { "actionlint" },
    }

    local function lint_buffer(buf)
      local ft = vim.bo[buf].filetype
      if ft == "yaml" then
        local path = vim.fs.normalize(vim.api.nvim_buf_get_name(buf))
        if not path:find("/.github/workflows/", 1, true) then
          return
        end
      elseif ft ~= "bzl" then
        return
      end
      lint.try_lint()
    end

    vim.api.nvim_create_autocmd({ "BufReadPost", "BufWritePost" }, {
      group = vim.api.nvim_create_augroup("NvimLint", { clear = true }),
      callback = function(event)
        lint_buffer(event.buf)
      end,
    })

    lint_buffer(vim.api.nvim_get_current_buf())
  end,
}
