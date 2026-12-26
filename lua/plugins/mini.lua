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
  {
    "nvim-mini/mini.icons",
    opts = {
      file = {
        [".keep"] = { glyph = "󰊢", hl = "MiniIconsGrey" },
      },
    },
    specs = { { "nvim-tree/nvim-web-devicons", enabled = false, optional = true } },
    init = function()
      package.preload["nvim-web-devicons"] = function()
        require("mini.icons").mock_nvim_web_devicons()
        return package.loaded["nvim-web-devicons"]
      end
    end,
  },
  {
    "nvim-mini/mini.cursorword",
    event = { "BufReadPost", "BufAdd", "BufNewFile" },
    config = function()
      require("mini.cursorword").setup({
        delay = 100,
      })
      local function set_cursorword_highlights()
        vim.api.nvim_set_hl(0, "MiniCursorword", { fg = nil, bg = "#3b3b3b" })
        vim.api.nvim_set_hl(0, "MiniCursorwordCurrent", { fg = nil, bg = nil })
      end
      set_cursorword_highlights()
      vim.api.nvim_create_autocmd("ColorScheme", {
        group = vim.api.nvim_create_augroup("VenuxMiniCursorwordHighlights", { clear = true }),
        callback = set_cursorword_highlights,
      })
    end,
  },
  {
    "nvim-mini/mini.comment",
    keys = {
      { "gc", mode = { "n", "x" }, desc = "Toggle line comment" },
      { "gcc", mode = "n", desc = "Toggle line comment" },
    },
    opts = {
      options = {
        -- Function to compute custom 'commentstring' (optional)
        custom_commentstring = nil,
        -- Whether to ignore blank lines when commenting
        ignore_blank_line = false,
        -- Whether to ignore blank lines in actions and textobject
        start_of_line = false,
        -- Whether to force single space inner padding for comment parts
        pad_comment_parts = true,
      },
      mappings = {
        -- Toggle comment (like `gcip` - comment inner paragraph) for both
        -- Normal and Visual modes
        comment = "gc",
        -- Toggle comment on current line
        comment_line = "gcc",
        -- Toggle comment on visual selection
        comment_visual = "gc",
        -- Define 'comment' textobject (like `dgc` - delete whole comment block)
        -- Works also in Visual mode if mapping differs from `comment_visual`
        textobject = "gc",
      },
    },
  },

  {
    "nvim-mini/mini.align", -- {{{
    keys = {
      { "ga", mode = { "n", "x" } },
      { "gA", mode = { "n", "x" } },
    },
    opts = {
      mappings = {
        start = "ga",
        start_with_preview = "gA",
      },
      -- Default options controlling alignment process
      options = {
        split_pattern = "",
        justify_side = "left",
        merge_delimiter = "",
      },
      -- Default steps performing alignment (if `nil`, default is used)
      steps = {
        pre_split = {},
        split = nil,
        pre_justify = {},
        justify = nil,
        pre_merge = {},
        merge = nil,
      },
    },
    -- }}}
  },

  {
    "nvim-mini/mini.surround", -- {{{
    keys = function(plugin, keys)
      -- Populate the keys based on the user's options
      local opts = require("lazy.core.plugin").values(plugin, "opts", false)
      local mappings = {
        { opts.mappings.add, desc = "Add surrounding", mode = { "n", "v" } },
        { opts.mappings.delete, desc = "Delete surrounding" },
        { opts.mappings.find, desc = "Find right surrounding" },
        { opts.mappings.find_left, desc = "Find left surrounding" },
        { opts.mappings.highlight, desc = "Highlight surrounding" },
        { opts.mappings.replace, desc = "Replace surrounding" },
        { opts.mappings.update_n_lines, desc = "Update `MiniSurround.config.n_lines`" },
      }
      return vim.list_extend(mappings, keys)
    end,
    opts = {
      n_lines = 40,
      highlight_duration = 1000,
      mappings = {
        add = "gsa", -- Add surrounding in Normal and Visual modes
        delete = "gsd", -- Delete surrounding
        find = "gsf", -- Find surrounding (to the right)
        find_left = "gsF", -- Find surrounding (to the left)
        highlight = "gsh", -- Highlight surrounding
        replace = "gsr", -- Replace surrounding
        update_n_lines = "gsn", -- Update `n_lines`
      },
    },
    -- }}}
  },
  {
    "nvim-mini/mini.files",
    version = "*",
    opts = {
      -- Module mappings created only inside explorer.
      -- Use `''` (empty string) to not create one.
      mappings = {
        close = "q",
        go_in = "",
        go_in_plus = "l",
        go_out = "",
        go_out_plus = "h",
        mark_goto = "'",
        mark_set = "m",
        reset = "<BS>",
        reveal_cwd = "@",
        show_help = "?",
        synchronize = "=",
        trim_left = "<",
        trim_right = ">",
      },
      -- General options
      options = {
        permanent_delete = true,
        use_as_default_explorer = false,
      },
      -- Customization of explorer windows
      windows = {
        preview = false,
        width_focus = 30,
        width_nofocus = 18,
      },
    },
    config = function(_, opts)
      local mini_files = require("mini.files")
      mini_files.setup(opts)
      local map_split = function(buf, lhs, direction, close_on_file)
        local rhs = function()
          local new_target_window
          local cur_target_window = mini_files.get_explorer_state().target_window
          if cur_target_window ~= nil then
            vim.api.nvim_win_call(cur_target_window, function()
              vim.cmd("belowright " .. direction .. " split")
              new_target_window = vim.api.nvim_get_current_win()
            end)
            mini_files.set_target_window(new_target_window)
            mini_files.go_in({ close_on_file = close_on_file })
          end
        end
        local desc = "Open in " .. direction .. " split"
        if close_on_file then
          desc = desc .. " and close"
        end
        vim.keymap.set("n", lhs, rhs, { buffer = buf, desc = desc })
      end

      local group = vim.api.nvim_create_augroup("VenuxMiniFiles", { clear = true })
      vim.api.nvim_create_autocmd("User", {
        group = group,
        pattern = "MiniFilesBufferCreate",
        callback = function(args)
          local buf = args.data.buf_id
          map_split(buf, "<C-s>", "horizontal", true)
          map_split(buf, "<C-v>", "vertical", true)
        end,
      })

      -- use :w to save filesystem change
      vim.api.nvim_create_autocmd("User", {
        group = group,
        pattern = "MiniFilesBufferCreate",
        callback = function(ev)
          local buf = ev.data.buf_id
          vim.schedule(function()
            if not vim.api.nvim_buf_is_valid(buf) then
              return
            end
            vim.api.nvim_set_option_value("buftype", "acwrite", { buf = buf })
            vim.api.nvim_buf_set_name(buf, "MiniFiles_" .. buf)
            vim.api.nvim_clear_autocmds({ group = group, event = "BufWriteCmd", buffer = buf })
            vim.api.nvim_create_autocmd("BufWriteCmd", {
              group = group,
              buffer = buf,
              callback = mini_files.synchronize,
            })
          end)
        end,
      })
    end,
    keys = {
      {
        "-",
        function()
          MiniFiles.open(vim.fn.expand("%:p:h"), false)
        end,
        desc = "Open mini.files (parent directory)",
      },
      {
        "<leader>ft",
        function()
          if not MiniFiles.close() then
            local path = vim.api.nvim_buf_get_name(0)
            if path == "" or vim.fn.filereadable(path) == 0 then
              path = vim.uv.cwd()
            end
            MiniFiles.open(path, true)
          end
        end,
        desc = "Toggle mini.files (Directory of Current File)",
      },
      {
        "<leader>fT",
        function()
          if not MiniFiles.close() then
            MiniFiles.open(vim.uv.cwd(), true)
          end
        end,
        desc = "Toggle mini.files (cwd)",
      },
    },
  },

  {
    "nvim-mini/mini.pairs",
    event = "InsertEnter",
    opts = {
      modes = { insert = true, command = false, terminal = false },
      mappings = {
        [">"] = { action = "close", pair = "<>", neigh_pattern = "^[^\\]" },
      },
    },
    config = function(_, opts)
      require("mini.pairs").setup(opts)
      vim.api.nvim_create_autocmd("FileType", {
        group = vim.api.nvim_create_augroup("VenuxMiniPairsDisable", { clear = true }),
        pattern = { "text", "markdown" },
        callback = function(ev)
          vim.b[ev.buf].minipairs_disable = true
        end,
      })
    end,
  },

  {
    "nvim-mini/mini.tabline",
    event = { "BufReadPre", "BufAdd", "BufNewFile" },
    opts = {},
  },
}
