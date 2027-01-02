describe("treesitter regressions", function()
  local buffers
  local original_buffer
  local original_foldexpr
  local original_foldmethod
  local original_get_lang
  local original_query_get
  local original_select
  local original_start

  local function new_buffer(lines)
    local buf = vim.api.nvim_create_buf(true, true)
    table.insert(buffers, buf)
    vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines or { "local value = 1" })
    return buf
  end

  local function large_lines()
    local lines = {}
    for i = 1, 5001 do
      lines[i] = "line " .. i
    end
    return lines
  end

  local function display(buf)
    vim.cmd("buffer " .. buf)
  end

  before_each(function()
    buffers = {}
    original_buffer = vim.api.nvim_get_current_buf()
    original_foldmethod = vim.wo.foldmethod
    original_foldexpr = vim.wo.foldexpr
    original_get_lang = vim.treesitter.language.get_lang
    original_query_get = vim.treesitter.query.get
    original_select = vim.treesitter.select
    original_start = vim.treesitter.start
    vim.g.mapleader = " "
    require("venux.treesitter").setup()
  end)

  after_each(function()
    vim.treesitter.language.get_lang = original_get_lang
    vim.treesitter.query.get = original_query_get
    vim.treesitter.select = original_select
    vim.treesitter.start = original_start
    if vim.api.nvim_buf_is_valid(original_buffer) then
      vim.api.nvim_set_current_buf(original_buffer)
    end
    for _, buf in ipairs(buffers) do
      if vim.api.nvim_buf_is_valid(buf) then
        vim.api.nvim_buf_delete(buf, { force = true })
      end
    end
    vim.wo.foldmethod = original_foldmethod
    vim.wo.foldexpr = original_foldexpr
  end)

  it("initializes folds when a background-loaded buffer is displayed", function()
    local buf = new_buffer()
    vim.bo[buf].filetype = "lua"
    vim.api.nvim_exec_autocmds("BufReadPost", { buffer = buf })
    assert.are.same({}, vim.fn.win_findbuf(buf))

    vim.wo.foldmethod = "manual"
    vim.wo.foldexpr = "0"
    display(buf)

    assert.are.same("expr", vim.wo.foldmethod)
    assert.are.same("v:lua.vim.treesitter.foldexpr()", vim.wo.foldexpr)
  end)

  it("uses indent folds for large files", function()
    local buf = new_buffer(large_lines())
    vim.bo[buf].filetype = "lua"

    display(buf)

    assert.are.same("indent", vim.wo.foldmethod)
    assert.are.same("", vim.wo.foldexpr)
  end)

  it("leaves folds managed by snacks.bigfile unchanged", function()
    local buf = new_buffer()
    vim.bo[buf].filetype = "bigfile"
    vim.wo.foldmethod = "manual"
    vim.wo.foldexpr = "0"

    display(buf)

    assert.are.same("manual", vim.wo.foldmethod)
    assert.are.same("0", vim.wo.foldexpr)
  end)

  it("preserves marker folds and diff mode folds", function()
    local buf = new_buffer()
    vim.bo[buf].filetype = "lua"
    vim.wo.foldmethod = "marker"
    vim.wo.foldexpr = "0"

    display(buf)

    assert.are.same("marker", vim.wo.foldmethod)
    assert.are.same("0", vim.wo.foldexpr)

    vim.wo.foldmethod = "diff"
    vim.wo.diff = true
    vim.api.nvim_exec_autocmds("BufWinEnter", { buffer = buf })
    assert.are.same("diff", vim.wo.foldmethod)
    vim.wo.diff = false
  end)

  it("delegates selection mappings to the built-in parent and child API", function()
    local calls = {}
    vim.treesitter.select = function(target, count)
      table.insert(calls, { target, count })
    end

    vim.fn.maparg("<Leader>i", "n", false, true).callback()
    vim.fn.maparg("<Leader>i", "x", false, true).callback()
    vim.fn.maparg("<Leader>I", "x", false, true).callback()

    assert.are.same({
      { "parent", 1 },
      { "parent", 1 },
      { "child", 1 },
    }, calls)
  end)

  it("starts treesitter highlighting only when a valid highlights query exists", function()
    local started = {}
    local queries = {
      bash = { valid = true },
      broken = function()
        error("query error")
      end,
    }

    vim.treesitter.language.get_lang = function(ft)
      if ft == "unknownft" then
        return nil
      end
      return ft
    end
    vim.treesitter.query.get = function(lang, name)
      assert.are.same("highlights", name)
      local entry = queries[lang]
      if type(entry) == "function" then
        return entry()
      end
      return entry
    end
    vim.treesitter.start = function(buf, lang)
      table.insert(started, { buf = buf, lang = lang })
    end

    local bash_buf = new_buffer({ "#!/usr/bin/env bash", "echo hi" })
    vim.bo[bash_buf].filetype = "bash"

    local missing_buf = new_buffer({ "plain text" })
    vim.bo[missing_buf].filetype = "missing"

    local broken_buf = new_buffer({ "broken" })
    vim.bo[broken_buf].filetype = "broken"

    local unknown_buf = new_buffer({ "unknown" })
    vim.bo[unknown_buf].filetype = "unknownft"

    assert.are.same({
      { buf = bash_buf, lang = "bash" },
    }, started)
  end)

  it("uses official nvim-treesitter main branch with explicit parser list", function()
    local spec = dofile(vim.fn.getcwd() .. "/lua/plugins/treesitter.lua")

    assert.are.same("nvim-treesitter/nvim-treesitter", spec[1])
    assert.are.same("main", spec.branch)
    assert.is_false(spec.lazy)
    assert.are.same(":TSUpdate", spec.build)
    assert.are.same({
      "bash",
      "zsh",
      "go",
      "rust",
      "python",
      "java",
      "json",
      "proto",
      "gomod",
      "gosum",
      "gowork",
      "sql",
      "regex",
      "tlaplus",
    }, spec.opts.ensure_installed)
  end)
end)
