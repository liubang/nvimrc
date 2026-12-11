local ROOT = vim.fn.getcwd()

local function syntax_at(buf, row, col)
  vim.api.nvim_set_current_buf(buf)
  return vim.fn.synIDattr(vim.fn.synID(row, col, 1), "name")
end

describe("ragel syntax", function()
  it("detects common Ragel file extensions", function()
    dofile(ROOT .. "/after/ftdetect/init.lua")

    assert.are.same("ragel", vim.filetype.match({ filename = "lexer.rl" }))
    assert.are.same("ragel", vim.filetype.match({ filename = "parser.ragel" }))
  end)

  it("loads Ragel grammar highlighting over the inferred host language", function()
    vim.cmd("syntax enable")

    local buf = vim.api.nvim_create_buf(false, true)
    vim.api.nvim_buf_set_name(buf, ROOT .. "/parser.go.rl")
    vim.api.nvim_buf_set_lines(buf, 0, -1, false, {
      "package parser",
      "%%{",
      "machine lexer;",
      "action emit { count++ }",
      "main := [a-z]+ >emit;",
      "word := /[a-z]+/i;",
      "}%%",
      "%% write data;",
      "func parse() {}",
    })
    vim.bo[buf].filetype = "ragel"

    local ok, err = pcall(function()
      assert.are.same("ragel", vim.b[buf].current_syntax)
      assert.are.same("go", vim.b[buf].ragel_host_syntax)
      assert.are.same("goPackage", syntax_at(buf, 1, 1))
      assert.are.same("ragelMachine", syntax_at(buf, 3, 1))
      assert.are.same("ragelName", syntax_at(buf, 3, 9))
      assert.are.same("ragelDefinition", syntax_at(buf, 5, 1))
      assert.are.same("ragelRegex", syntax_at(buf, 6, 9))
      assert.are.same("goDeclaration", syntax_at(buf, 9, 1))
    end)

    vim.api.nvim_buf_delete(buf, { force = true })
    if not ok then
      error(err, 0)
    end
  end)
end)
