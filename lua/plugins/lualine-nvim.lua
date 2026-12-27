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

return {
  "nvim-lualine/lualine.nvim", -- {{{
  event = { "BufReadPost", "BufAdd", "BufNewFile", "TermOpen" },
  opts = function()
    local function diff_source()
      local gitsigns = vim.b.gitsigns_status_dict
      if gitsigns then
        return {
          added = gitsigns.added,
          modified = gitsigns.changed,
          removed = gitsigns.removed,
        }
      end
    end

    local function toggleterm_title()
      local id = vim.b.toggle_number
      local ok, terms = pcall(require, "toggleterm.terminal")
      if ok and id then
        local term = terms.get(id)
        if term then
          local name = term.display_name
          if not name or name == "" then
            local cmd = type(term.cmd) == "string" and term.cmd or vim.o.shell
            local bin = vim.split(vim.trim(cmd), "%s+")[1] or "shell"
            name = vim.fn.fnamemodify(bin, ":t")
          end
          return string.format("#%d %s", id, name)
        end
      end
      return id and ("#" .. tostring(id)) or "Terminal"
    end

    local fileformat = {
      "fileformat",
      icons_enabled = true,
      symbols = {
        unix = " UNIX",
        dos = " WIN",
        mac = " OSX",
      },
    }

    return {
      options = {
        theme = "auto",
        globalstatus = true,
        icons_enabled = true,
        component_separators = "",
        section_separators = "",
        always_divide_middle = true,
      },
      sections = {
        lualine_a = { require("venux.utils.util").mode_format },
        lualine_b = {
          { "b:gitsigns_head", icon = "\u{e725}" },
          { "diff", source = diff_source },
          { "diagnostics", colored = true },
        },
        lualine_c = {
          {
            "filename",
            path = 1,
            file_status = true,
            shorting_target = 40,
            symbols = {
              modified = " \u{f040}",
              readonly = " \u{f023}",
              unnamed = "[No Name]",
            },
            cond = function()
              local f = vim.api.nvim_buf_get_name(0)
              return f:sub(1, 6) ~= "jdt://"
            end,
          },
          {
            require("venux.utils.util").file_size_format,
            cond = function()
              return vim.bo.filetype ~= "Outline"
            end,
          },
          {
            function()
              return require("nvim-navic").get_location()
            end,
            cond = function()
              return package.loaded["nvim-navic"] ~= nil and require("nvim-navic").is_available()
            end,
          },
        },
        lualine_x = {
          require("venux.utils.util").lineinfo,
          {
            require("venux.utils.util").lsp_clients_format,
            cond = function()
              return next(vim.lsp.get_clients({ bufnr = 0 })) ~= nil
            end,
          },
        },
        lualine_y = {
          -- { "filetype", icon_only = true, colored = true },
          { "encoding" },
        },
        lualine_z = {
          fileformat,
        },
      },
      inactive_sections = {
        lualine_a = {},
        lualine_b = {},
        lualine_c = { "filename" },
        lualine_x = { "location" },
        lualine_y = {},
        lualine_z = {},
      },
      extensions = {
        {
          filetypes = { "toggleterm" },
          sections = {
            lualine_a = { require("venux.utils.util").mode_format },
            lualine_b = { toggleterm_title },
            lualine_y = { { "encoding" } },
            lualine_z = { fileformat },
          },
        },
      },
    }
  end,
  config = function(_, opts)
    local lualine = require("lualine")
    lualine.setup(opts)
    vim.api.nvim_create_autocmd("User", {
      group = vim.api.nvim_create_augroup("VenuxLualineGitSigns", { clear = true }),
      pattern = "GitSignsUpdate",
      callback = function(ev)
        if ev.data and ev.data.buffer and ev.data.buffer ~= vim.api.nvim_get_current_buf() then
          return
        end
        lualine.refresh({ place = { "statusline" }, force = true })
      end,
    })
  end,
  -- }}}
}
