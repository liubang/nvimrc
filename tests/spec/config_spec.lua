describe("configuration modules", function()
  it("loads self-contained modules", function()
    assert.is_table(require("snacks.bazel"))
    assert.is_table(require("snacks.tasks"))
    assert.is_table(require("venux.utils.fold"))
    assert.is_table(require("venux.utils.terminal"))
    assert.is_table(require("venux.utils.util"))
  end)

  it("keeps terminal output after commands exit", function()
    local spec = dofile(vim.fn.getcwd() .. "/lua/plugins/toggleterm.lua")
    assert.is_false(spec.opts.close_on_exit)
  end)

  it("registers LspStatus before the first source file is opened", function()
    dofile(vim.fn.getcwd() .. "/lua/venux/commands.lua")
    assert.are.same(2, vim.fn.exists(":LspStatus"))

    local original = package.loaded["plugins.lsp.servers"]
    local original_notify = vim.notify
    local notification
    package.loaded["plugins.lsp.servers"] = {
      status = function()
        return {}
      end,
    }
    vim.notify = function(message)
      notification = message
    end
    local ok, err = pcall(vim.cmd, "LspStatus")
    package.loaded["plugins.lsp.servers"] = original
    vim.notify = original_notify
    if not ok then
      error(err)
    end

    assert.is_truthy(notification:find("first source file", 1, true))
  end)

  it("only enables save formatting for selected filetypes", function()
    local spec = dofile(vim.fn.getcwd() .. "/lua/plugins/conform.lua")
    local lua_buf = vim.api.nvim_create_buf(false, true)
    local go_buf = vim.api.nvim_create_buf(false, true)
    local python_buf = vim.api.nvim_create_buf(false, true)
    local javascript_buf = vim.api.nvim_create_buf(false, true)
    vim.bo[lua_buf].filetype = "lua"
    vim.bo[go_buf].filetype = "go"
    vim.bo[python_buf].filetype = "python"
    vim.bo[javascript_buf].filetype = "javascript"

    local lua_opts = spec.opts.format_on_save(lua_buf)
    local go_opts = spec.opts.format_on_save(go_buf)
    local python_opts = spec.opts.format_on_save(python_buf)

    assert.are.same(500, lua_opts.timeout_ms)
    assert.are.same("fallback", lua_opts.lsp_format)
    assert.are.same(1000, go_opts.timeout_ms)
    assert.are.same("last", go_opts.lsp_format)
    assert.are.same({ "goimports" }, spec.opts.formatters_by_ft.go)
    assert.are.same(1000, python_opts.timeout_ms)
    assert.are.same("fallback", python_opts.lsp_format)
    assert.are.same(
      { "ruff_organize_imports", "ruff_format", stop_after_first = false },
      spec.opts.formatters_by_ft.python
    )
    assert.is_nil(spec.opts.format_on_save(javascript_buf))

    vim.b[lua_buf].disable_autoformat = true
    assert.is_nil(spec.opts.format_on_save(lua_buf))
    vim.b[lua_buf].disable_autoformat = nil

    local large_go_buf = vim.api.nvim_create_buf(false, true)
    vim.bo[large_go_buf].filetype = "go"
    local many_lines = {}
    for i = 1, 5005 do
      many_lines[i] = "// line"
    end
    vim.api.nvim_buf_set_lines(large_go_buf, 0, -1, false, many_lines)
    assert.is_nil(spec.opts.format_on_save(large_go_buf))
    vim.api.nvim_buf_delete(large_go_buf, { force = true })

    vim.api.nvim_buf_delete(lua_buf, { force = true })
    vim.api.nvim_buf_delete(go_buf, { force = true })
    vim.api.nvim_buf_delete(python_buf, { force = true })
    vim.api.nvim_buf_delete(javascript_buf, { force = true })
  end)

  it("registers treesitter selection without shadowing visual block or venn", function()
    vim.g.mapleader = " "
    require("venux.treesitter").setup()

    assert.is_not_nil(vim.fn.maparg("<Leader>i", "n", false, true).callback)
    assert.is_not_nil(vim.fn.maparg("<Leader>i", "x", false, true).callback)
    assert.is_not_nil(vim.fn.maparg("<Leader>I", "x", false, true).callback)
    assert.are.same({}, vim.fn.maparg("<C-v>", "n", false, true))
    assert.are.same({}, vim.fn.maparg("<Leader>v", "n", false, true))

    local venn = dofile(vim.fn.getcwd() .. "/lua/plugins/venn-nvim.lua")
    assert.are.same("<leader>vv", venn.keys[1][1])
  end)
end)
