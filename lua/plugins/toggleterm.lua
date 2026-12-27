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

local last_active_id = 1

local function short_term_name(term)
  if term.display_name and term.display_name ~= "" then
    return term.display_name
  end
  local cmd = type(term.cmd) == "string" and term.cmd or vim.o.shell
  local bin = vim.split(vim.trim(cmd), "%s+")[1] or "shell"
  return vim.fn.fnamemodify(bin, ":t")
end

local function refresh_bars()
  vim.cmd.redrawstatus()
  if package.loaded["lualine"] then
    vim.schedule(function()
      require("lualine").refresh({ place = { "statusline" }, force = true })
    end)
  end
end

local function close_other_horizontal(keep_id)
  local terms = require("toggleterm.terminal")
  for _, t in ipairs(terms.get_all()) do
    if t.id ~= keep_id and t:is_open() and not t:is_float() then
      t:close()
    end
  end
end

local function open_term(id)
  local terms = require("toggleterm.terminal")
  close_other_horizontal(id)
  local term = terms.get_or_create_term(id, nil, "horizontal")
  last_active_id = term.id
  if term:is_open() then
    term:focus()
  else
    term:open()
  end
end

local function toggle_term(count)
  local terms = require("toggleterm.terminal")
  if count and count > 0 then
    local target = terms.get(count)
    if target and target:is_open() and vim.b.toggle_number == count then
      last_active_id = count
      target:close()
    else
      open_term(count)
    end
    return
  end

  local open_terms = {}
  for _, t in ipairs(terms.get_all()) do
    if t:is_open() and not t:is_float() then
      open_terms[#open_terms + 1] = t
    end
  end

  if #open_terms > 0 then
    if vim.b.toggle_number then
      last_active_id = vim.b.toggle_number
    else
      last_active_id = open_terms[1].id
    end
    for _, t in ipairs(open_terms) do
      t:close()
    end
    return
  end

  open_term(last_active_id or 1)
end

local function new_term()
  local terms = require("toggleterm.terminal")
  local used = {}
  for _, t in ipairs(terms.get_all(true)) do
    used[t.id] = true
  end
  local id = 1
  while used[id] do
    id = id + 1
  end
  open_term(id)
end

local function cycle_term(step)
  local terms = require("toggleterm.terminal")
  local all = terms.get_all()
  if #all == 0 then
    open_term(1)
    return
  end
  if #all == 1 then
    open_term(all[1].id)
    return
  end

  local current_id = vim.b.toggle_number or last_active_id
  local idx = 1
  for i, t in ipairs(all) do
    if t.id == current_id then
      idx = i
      break
    end
  end
  local next_idx = ((idx - 1 + step) % #all) + 1
  open_term(all[next_idx].id)
end

local function rename_term()
  local terms = require("toggleterm.terminal")
  local id = vim.b.toggle_number or last_active_id
  local term = terms.get(id)
  if not term then
    local all = terms.get_all()
    term = all[1]
  end
  if not term then
    vim.notify("No active terminal to rename", vim.log.levels.WARN)
    return
  end
  vim.ui.input({ prompt = ("Rename terminal #%d: "):format(term.id), default = short_term_name(term) }, function(name)
    if name == nil then
      return
    end
    local trimmed = vim.trim(name)
    term.display_name = trimmed ~= "" and trimmed or nil
    refresh_bars()
  end)
end

local function set_winbar_highlights()
  local normal = vim.api.nvim_get_hl(0, { name = "Normal", link = false })
  local active = vim.api.nvim_get_hl(0, { name = "Function", link = false })
  local inactive = vim.api.nvim_get_hl(0, { name = "Comment", link = false })
  local bg = normal.bg

  vim.api.nvim_set_hl(0, "VenuxTermWinBar", { fg = inactive.fg, bg = bg })
  vim.api.nvim_set_hl(0, "VenuxTermWinBarActive", { fg = active.fg, bg = bg, bold = true })
  vim.api.nvim_set_hl(0, "VenuxTermWinBarInactive", { fg = inactive.fg, bg = bg })
end

local function apply_winbar(win, id)
  local current = vim.wo[win].winhighlight or ""
  local entries = {}
  for item in current:gmatch("[^,]+") do
    if not item:match("^WinBar:") and not item:match("^WinBarNC:") then
      entries[#entries + 1] = item
    end
  end
  entries[#entries + 1] = "WinBar:VenuxTermWinBar"
  entries[#entries + 1] = "WinBarNC:VenuxTermWinBar"
  vim.api.nvim_set_option_value("winhighlight", table.concat(entries, ","), { win = win })
  vim.api.nvim_set_option_value("winbar", ("%%{%%v:lua.VenuxToggleTermWinbar(%d)%%}"):format(id), { win = win })
end

return {
  "akinsho/toggleterm.nvim",
  version = "*",
  cmd = { "ToggleTerm", "TermExec", "TermSelect" },
  -- stylua: ignore
  keys = {
    { "<C-t>", function() toggle_term(vim.v.count) end, desc = "Toggle terminal" },
    { "<Leader>tc", new_term, desc = "New terminal tab" },
    { "<Leader>tn", function() cycle_term(1) end, desc = "Next terminal tab" },
    { "<Leader>tp", function() cycle_term(-1) end, desc = "Previous terminal tab" },
    { "<Leader>tR", rename_term, desc = "Rename current terminal" },
  },
  opts = {
    size = function()
      return math.floor(vim.o.lines * 0.55)
    end,
    direction = "horizontal",
    start_in_insert = true,
    insert_mappings = true,
    persist_mode = false,
    close_on_exit = false,
    auto_scroll = true,
    shade_terminals = false,
    winbar = { enabled = false },
    on_open = function(term)
      if not (term.is_float and term:is_float()) then
        last_active_id = term.id
      end
      if term.bufnr and vim.api.nvim_buf_is_valid(term.bufnr) then
        vim.keymap.set("t", "<C-t>", function()
          vim.cmd.stopinsert()
          toggle_term(0)
        end, {
          buf = term.bufnr,
          desc = "Toggle terminal",
        })
      end
      if term.window and vim.api.nvim_win_is_valid(term.window) then
        vim.api.nvim_set_option_value("number", false, { win = term.window })
        vim.api.nvim_set_option_value("relativenumber", false, { win = term.window })
        vim.api.nvim_set_option_value("signcolumn", "no", { win = term.window })
        vim.api.nvim_set_option_value("foldcolumn", "0", { win = term.window })
        if not (term.is_float and term:is_float()) then
          apply_winbar(term.window, term.id)
        end
      end
      refresh_bars()
    end,
  },
  config = function(_, opts)
    set_winbar_highlights()
    vim.api.nvim_create_autocmd("ColorScheme", {
      group = vim.api.nvim_create_augroup("VenuxToggleTermHighlights", { clear = true }),
      callback = set_winbar_highlights,
    })

    function _G.VenuxToggleTermClick(id)
      open_term(id)
    end

    function _G.VenuxToggleTermWinbar(active_id)
      local terms = require("toggleterm.terminal").get_all()
      local parts = {}
      for _, t in ipairs(terms) do
        local active = t.id == active_id
        local hl = active and "VenuxTermWinBarActive" or "VenuxTermWinBarInactive"
        local dot = active and "●" or "○"
        local name = short_term_name(t):gsub("%%", "%%%%")
        parts[#parts + 1] =
          string.format("%%%d@v:lua.VenuxToggleTermClick@%%#%s#%s %d:%s%%*%%X", t.id, hl, dot, t.id, name)
      end
      return " " .. table.concat(parts, "   ")
    end

    require("toggleterm").setup(opts)
  end,
}
