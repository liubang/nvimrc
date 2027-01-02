local function load_spec(path)
  return dofile(vim.fn.getcwd() .. "/" .. path)
end

local function find_plugin(specs, name)
  for _, spec in ipairs(specs) do
    if spec[1] == name then
      return spec
    end
  end
  error("Plugin not found: " .. name)
end

local function with_modules(modules, fn)
  local previous = {}
  for name, module in pairs(modules) do
    previous[name] = package.loaded[name]
    package.loaded[name] = module
  end
  local ok, err = pcall(fn)
  for name in pairs(modules) do
    package.loaded[name] = previous[name]
  end
  if not ok then
    error(err)
  end
end

describe("plugin regressions", function()
  it("uses supported lazy-loading triggers and option keys", function()
    local blink = load_spec("lua/plugins/blink.lua")
    assert.are.same({ "BufReadPre", "BufNewFile", "InsertEnter", "CmdlineEnter" }, blink.event)
    assert.are.same("default", blink.opts.snippets.preset)
    assert.is_true(blink.opts.completion.list.selection.preselect)
    assert.is_false(blink.opts.completion.documentation.auto_show)
    assert.is_false(blink.opts.signature.enabled)
    assert.is_false(vim.tbl_contains(blink.opts.sources.default, "lazydev"))
    assert.is_true(vim.tbl_contains(blink.opts.sources.per_filetype.lua, "lazydev"))

    local coerce = load_spec("lua/plugins/coerce.lua")
    assert.are.same("7.*", coerce.version)
    assert.is_nil(coerce.dependencies)
    for _, key in ipairs(coerce.keys) do
      assert.are_not.same("gs", key[1])
      assert.is_nil(key[1]:match("^gc"))
    end

    local conform = load_spec("lua/plugins/conform.lua")
    assert.are.same({ "BufWritePre" }, conform.event)
    assert.are.same({ "ConformInfo" }, conform.cmd)

    local lint = load_spec("lua/plugins/lint.lua")
    assert.is_nil(lint.event)
    assert.are.same({ "bzl", "yaml" }, lint.ft)

    local gitsigns = load_spec("lua/plugins/gitsigns-nvim.lua")
    assert.are.same({ "BufReadPost", "BufNewFile" }, gitsigns.event)

    local highlight_colors = load_spec("lua/plugins/nvim-highlight-colors.lua")
    assert.is_nil(highlight_colors.event)
    assert.are.same("HighlightColors", highlight_colors.cmd)
    assert.is_true(vim.tbl_contains(highlight_colors.ft, "css"))
    assert.is_false(vim.tbl_contains(highlight_colors.ft, "python"))

    local mini_specs = load_spec("lua/plugins/mini.lua")
    local mini_tabline = find_plugin(mini_specs, "nvim-mini/mini.tabline")
    assert.are.same({ "BufReadPost", "BufAdd", "BufNewFile" }, mini_tabline.event)

    local mini_pairs = find_plugin(mini_specs, "nvim-mini/mini.pairs")
    assert.are.same({ "BufReadPost", "BufNewFile", "InsertEnter" }, mini_pairs.event)

    local lualine = load_spec("lua/plugins/lualine-nvim.lua")
    assert.is_true(vim.tbl_contains(lualine.event, "TermOpen"))
    local lualine_opts = lualine.opts()
    assert.are.same("b:gitsigns_head", lualine_opts.sections.lualine_b[1][1])
    assert.is_function(lualine_opts.sections.lualine_b[2].source)
    assert.are.same({ "toggleterm" }, lualine_opts.extensions[1].filetypes)
    vim.b.gitsigns_status_dict = { added = 3, changed = 2, removed = 1 }
    local diff_stats = lualine_opts.sections.lualine_b[2].source()
    vim.b.gitsigns_status_dict = nil
    assert.are.same({ added = 3, modified = 2, removed = 1 }, diff_stats)

    local matchup = load_spec("lua/plugins/vim-matchup.lua")
    assert.is_function(matchup.init)
    assert.is_nil(matchup.config)

    local neogen = load_spec("lua/plugins/neogen.lua")
    assert.are.same("nvim", neogen.opts.snippet_engine)

    local core_specs = load_spec("lua/plugins/core.lua")
    for _, spec in ipairs(core_specs) do
      assert.are_not.same("nvim-lua/plenary.nvim", spec[1])
    end

    local vimtex = load_spec("lua/plugins/vimtex.lua")[1]
    assert.is_false(vimtex.lazy)
    assert.is_nil(vimtex.ft)
    vimtex.init()
    assert.are.same(0, vim.g.vimtex_matchparen_enabled)
    assert.are.same(0, vim.g.vimtex_imaps_enabled)
    assert.are.same({ _ = "-xelatex" }, vim.g.vimtex_compiler_latexmk_engines)
    assert.are.same("build", vim.g.vimtex_compiler_latexmk.aux_dir)
    assert.are.same("build", vim.g.vimtex_compiler_latexmk.out_dir)

    local toggleterm = load_spec("lua/plugins/toggleterm.lua")
    assert.are.same({ "ToggleTerm", "TermExec", "TermSelect" }, toggleterm.cmd)

    local folio = load_spec("lua/plugins/markdown.lua")
    assert.is_true(vim.tbl_contains(folio.cmd, "FolioCloseAll"))

    local grug = load_spec("lua/plugins/grug-far.lua")
    assert.is_nil(grug.opts)

    local outline = load_spec("lua/plugins/outline.lua")
    assert.are.same({ position = "right", width = 25 }, outline.opts.outline_window)
    assert.is_nil(outline.opts.position)
    assert.is_nil(outline.opts.width)

    local venn = load_spec("lua/plugins/venn-nvim.lua")
    assert.are.same("DrawBoxToggle", venn.cmd)
    assert.is_nil(venn.init)
  end)

  it("uses only gruvbox-material configuration variables", function()
    local gruvbox = find_plugin(load_spec("lua/plugins/colorscheme.lua"), "sainnhe/gruvbox-material")
    local names = {
      "gruvbox_material_transparent_background",
      "gruvbox_transp_bg",
      "gruvbox_filetype_hi_groups",
      "gruvbox_plugin_hi_groups",
    }
    local previous = {}
    for _, name in ipairs(names) do
      previous[name] = vim.g[name]
      vim.g[name] = nil
    end

    local original_colorscheme = vim.cmd.colorscheme
    vim.cmd.colorscheme = function() end
    local ok, err = pcall(gruvbox.config)
    vim.cmd.colorscheme = original_colorscheme

    local values = {}
    for _, name in ipairs(names) do
      values[name] = vim.g[name]
      vim.g[name] = previous[name]
    end
    pcall(vim.api.nvim_del_user_command, "Gruvbox")
    if not ok then
      error(err)
    end

    assert.are.same(1, values.gruvbox_material_transparent_background)
    assert.is_nil(values.gruvbox_transp_bg)
    assert.is_nil(values.gruvbox_filetype_hi_groups)
    assert.is_nil(values.gruvbox_plugin_hi_groups)
  end)

  it("writes generated docs to the configuration root", function()
    local saved_path
    local previous_doc = package.loaded["venux.utils.doc"]
    package.loaded["venux.utils.doc"] = nil

    with_modules({
      ["lazy.docs"] = {
        plugins = function()
          return { content = "" }
        end,
        save = function(_, path)
          saved_path = path
        end,
      },
      ["lazy.util"] = { foreach = function() end },
      ["lazy.core.plugin"] = {
        Spec = {
          new = function()
            return { plugins = {} }
          end,
        },
      },
    }, function()
      vim.g.mapleader = " "
      require("venux.utils.doc").update()
    end)

    package.loaded["venux.utils.doc"] = previous_doc
    assert.are.same(vim.fn.getcwd() .. "/README.md", saved_path)
  end)

  it("initializes every configured LSP server", function()
    local previous_defaults = package.loaded["plugins.lsp.defaults"]
    local previous_servers = package.loaded["plugins.lsp.servers"]
    local previous_preload = {}
    local custom_servers = {
      "clangd",
      "gopls",
      "basedpyright",
      "ruff",
      "jsonls",
      "lua_ls",
      "yamlls",
      "texlab",
      "lemminx",
      "flux_ls",
      "rust_analyzer",
    }

    package.loaded["plugins.lsp.defaults"] = {
      enable = function()
        return true, "runtime"
      end,
    }
    package.loaded["plugins.lsp.servers"] = nil
    for _, server in ipairs(custom_servers) do
      local name = "plugins.lsp.servers." .. server
      previous_preload[name] = package.preload[name]
      package.preload[name] = function()
        return {}
      end
    end

    local ok, result = pcall(function()
      local servers = require("plugins.lsp.servers")
      servers.setup()
      return servers.status()
    end)

    package.loaded["plugins.lsp.defaults"] = previous_defaults
    package.loaded["plugins.lsp.servers"] = previous_servers
    for name, preload in pairs(previous_preload) do
      package.preload[name] = preload
    end
    if not ok then
      error(result)
    end

    assert.are.same(21, vim.tbl_count(result))
    assert.are.same({ available = true, command = "runtime" }, result.tombi)
  end)

  it("keeps the lockfile aligned with generated plugin specs", function()
    local lockfile = vim.json.decode(table.concat(vim.fn.readfile(vim.fn.getcwd() .. "/lazy-lock.json"), "\n"))
    local in_plugins = false
    local missing = {}
    for _, line in ipairs(vim.fn.readfile(vim.fn.getcwd() .. "/README.md")) do
      if line == "<!-- plugins:start -->" then
        in_plugins = true
      elseif line == "<!-- plugins:end -->" then
        break
      elseif in_plugins then
        local name = line:match("^%- %[([^%]]+)%]")
        if name and not lockfile[name] then
          missing[#missing + 1] = name
        end
      end
    end

    assert.are.same({}, missing)
  end)

  it("does not run external linters on every InsertLeave", function()
    local original_create_autocmd = vim.api.nvim_create_autocmd
    local events
    vim.api.nvim_create_autocmd = function(received_events)
      events = received_events
      return 1
    end

    local ok, err = pcall(function()
      with_modules({
        lint = {
          linters_by_ft = {},
          try_lint = function() end,
        },
      }, function()
        load_spec("lua/plugins/lint.lua").config()
      end)
    end)
    vim.api.nvim_create_autocmd = original_create_autocmd
    if not ok then
      error(err)
    end

    assert.are.same({ "BufReadPost", "BufWritePost" }, events)
  end)

  it("keeps the default gitignore filetype detection", function()
    load_spec("after/ftdetect/init.lua")
    assert.are_not.same("gitconfig", vim.filetype.match({ filename = ".gitignore" }))
  end)

  it("checks the lua-language-server executable", function()
    local original_health = vim.health
    local original_executable = vim.fn.executable
    local checked = {}
    vim.health = { start = function() end, ok = function() end, warn = function() end, error = function() end }
    vim.fn.executable = function(bin)
      checked[bin] = true
      return 1
    end
    local ok, err = pcall(function()
      load_spec("lua/venux/health.lua").check()
    end)
    vim.health = original_health
    vim.fn.executable = original_executable
    if not ok then
      error(err)
    end
    assert.is_true(checked["lua-language-server"])
    assert.is_nil(checked.lua_ls)
  end)

  it("uses the standard Mason registry and installs jdtls for nvim-jdtls", function()
    local lsp = load_spec("lua/plugins/lsp/init.lua")
    local mason = find_plugin(lsp, "mason-org/mason.nvim")
    local mason_lspconfig = find_plugin(lsp, "mason-org/mason-lspconfig.nvim")
    local lspconfig = find_plugin(lsp, "neovim/nvim-lspconfig")

    assert.are.same({ "github:mason-org/mason-registry" }, mason.opts.registries)
    assert.is_function(mason.init)
    assert.is_nil(lspconfig.dependencies)
    assert.is_false(mason_lspconfig.opts.automatic_enable)
    assert.are.same({
      "clangd",
      "gopls",
      "lua_ls",
      "basedpyright",
      "ruff",
      "jsonls",
      "yamlls",
      "vtsls",
      "eslint",
      "bashls",
      "texlab",
      "tombi",
      "neocmake",
      "protols",
      "docker_language_server",
      "jdtls",
    }, mason_lspconfig.opts.ensure_installed)
  end)

  it("starts LemMinX exclusively from its uber jar", function()
    local lemminx
    with_modules({ ["plugins.java.utils"] = { java_bin = "java" } }, function()
      lemminx = load_spec("lua/plugins/lsp/servers/lemminx.lua")
    end)
    assert.are.same(3, #lemminx.cmd)
    assert.are.same("java", lemminx.cmd[1])
    assert.are.same("-jar", lemminx.cmd[2])
    assert.is_truthy(lemminx.cmd[3]:match("/lemminx/org%.eclipse%.lemminx%-uber%.jar$"))
  end)

  it("uses FLUX_LS_BIN for the custom Flux language server", function()
    local previous = vim.env.FLUX_LS_BIN
    vim.env.FLUX_LS_BIN = "/tmp/custom-flux-ls"
    local flux = load_spec("lua/plugins/lsp/servers/flux_ls.lua")
    vim.env.FLUX_LS_BIN = previous

    assert.are.same({ "/tmp/custom-flux-ls" }, flux.cmd)
  end)

  it("reapplies Snacks dashboard highlights after ColorScheme", function()
    local snacks = {
      setup = function() end,
      picker = { select = function() end },
    }
    local original_select = vim.ui.select
    with_modules({ snacks = snacks }, function()
      local spec = load_spec("lua/plugins/snacks.lua")
      spec.config(nil, {})
      vim.api.nvim_set_hl(0, "SnacksDashboardHeader", {})
      vim.api.nvim_set_hl(0, "SnacksDashboardKey", {})
      vim.api.nvim_exec_autocmds("ColorScheme", { pattern = "Regression" })

      local header = vim.api.nvim_get_hl(0, { name = "SnacksDashboardHeader", link = true })
      local key = vim.api.nvim_get_hl(0, { name = "SnacksDashboardKey", link = true })
      assert.are.same("Keyword", header.link)
      assert.are.same("Identifier", key.link)

      spec.config(nil, {})
      local autocmds = vim.api.nvim_get_autocmds({
        group = "VenuxSnacksDashboardHighlights",
        event = "ColorScheme",
      })
      assert.are.same(1, #autocmds)
    end)
    vim.ui.select = original_select
  end)

  it("removes mini.comment and reapplies mini.cursorword highlights after ColorScheme", function()
    local snacks = load_spec("lua/plugins/snacks.lua")
    assert.is_false(snacks.opts.words.enabled)

    local mini = load_spec("lua/plugins/mini.lua")
    for _, spec in ipairs(mini) do
      assert.are_not.same("nvim-mini/mini.comment", spec[1])
    end

    local cursorword = { setup = function() end }
    with_modules({ ["mini.cursorword"] = cursorword }, function()
      local spec = find_plugin(mini, "nvim-mini/mini.cursorword")
      spec.config()
      vim.api.nvim_set_hl(0, "MiniCursorword", {})
      vim.api.nvim_exec_autocmds("ColorScheme", { pattern = "Regression" })

      local hl = vim.api.nvim_get_hl(0, { name = "MiniCursorword" })
      assert.are.same(0x3b3b3b, hl.bg)

      spec.config()
      local autocmds = vim.api.nvim_get_autocmds({
        group = "VenuxMiniCursorwordHighlights",
        event = "ColorScheme",
      })
      assert.are.same(1, #autocmds)
    end)
  end)

  it("does not accumulate mini.files write handlers", function()
    local synchronize_calls = 0
    local mini_files = {
      setup = function() end,
      synchronize = function()
        synchronize_calls = synchronize_calls + 1
      end,
    }

    with_modules({ ["mini.files"] = mini_files }, function()
      local spec = find_plugin(load_spec("lua/plugins/mini.lua"), "nvim-mini/mini.files")
      spec.config(nil, {})
      local buf = vim.api.nvim_create_buf(false, true)
      local function fire(pattern)
        vim.api.nvim_exec_autocmds("User", {
          pattern = pattern,
          data = { buf_id = buf },
        })
      end
      local function write_handlers()
        return vim.api.nvim_get_autocmds({ event = "BufWriteCmd", buffer = buf })
      end

      fire("MiniFilesBufferCreate")
      assert.is_true(vim.wait(1000, function()
        return #write_handlers() == 1
      end))
      for _ = 1, 3 do
        fire("MiniFilesBufferUpdate")
        fire("MiniFilesBufferCreate")
      end
      vim.wait(20)

      assert.are.same(1, #write_handlers())
      assert.are.same("acwrite", vim.bo[buf].buftype)
      local has_split_map = vim.api.nvim_buf_call(buf, function()
        return vim.fn.maparg("<C-s>", "n", false, true).buffer == 1
      end)
      assert.is_true(has_split_map)
      assert.are.same(0, #vim.api.nvim_get_autocmds({
        event = "User",
        pattern = "MiniFilesActionRename",
      }))

      vim.api.nvim_exec_autocmds("BufWriteCmd", { buffer = buf })
      assert.are.same(1, synchronize_calls)
      vim.api.nvim_buf_delete(buf, { force = true })
    end)
  end)

  it("restores virtualedit and existing buffer-local maps after Venn toggles", function()
    local venn = { set_line = function() end, set_arrow = function() end }
    with_modules({ venn = venn }, function()
      local spec = load_spec("lua/plugins/venn-nvim.lua")
      spec.config()
      local buf = vim.api.nvim_create_buf(false, true)
      vim.api.nvim_set_current_buf(buf)
      vim.opt_local.virtualedit = "block"

      local original_h = function() end
      vim.keymap.set("n", "H", original_h, { buffer = buf, desc = "Original H" })
      vim.keymap.set("x", "f", ":echo 'original f'<CR>", { buffer = buf, nowait = true })

      for _ = 1, 2 do
        vim.cmd("DrawBoxToggle")
        assert.is_true(vim.b[buf].venn_enabled)
        assert.are.same("all", vim.wo.virtualedit)
        assert.is_truthy(vim.fn.maparg("H", "n", false, true).rhs:match("VBox"))

        vim.cmd("DrawBoxToggle")
        assert.is_nil(vim.b[buf].venn_enabled)
        assert.are.same("block", vim.wo.virtualedit)
        local h = vim.fn.maparg("H", "n", false, true)
        assert.are.same(1, h.buffer)
        assert.is_true(h.callback == original_h)
        assert.are.same("Original H", h.desc)
        local f = vim.fn.maparg("f", "x", false, true)
        assert.are.same(":echo 'original f'<CR>", f.rhs)
        assert.are.same(1, f.nowait)
        assert.are_not.same(1, vim.fn.maparg("K", "n", false, true).buffer)
      end

      vim.keymap.del("n", "H", { buffer = buf })
      vim.keymap.del("x", "f", { buffer = buf })
      vim.opt_local.virtualedit = ""
      vim.api.nvim_buf_delete(buf, { force = true })
    end)
  end)

  it("restores Venn virtualedit in the window where it was enabled", function()
    local venn = { set_line = function() end, set_arrow = function() end }
    with_modules({ venn = venn }, function()
      local spec = load_spec("lua/plugins/venn-nvim.lua")
      spec.config()
      local buf = vim.api.nvim_create_buf(false, true)
      vim.api.nvim_set_current_buf(buf)
      local first = vim.api.nvim_get_current_win()
      vim.opt_local.virtualedit = "block"

      vim.cmd("DrawBoxToggle")
      local second = vim.api.nvim_open_win(buf, true, { split = "right" })
      assert.are.same("all", vim.wo[second].virtualedit)
      vim.cmd("DrawBoxToggle")

      assert.are.same("block", vim.wo[first].virtualedit)
      assert.are.same("block", vim.wo[second].virtualedit)
      assert.is_nil(vim.b[buf].venn_enabled)

      vim.api.nvim_win_close(second, true)
      vim.api.nvim_buf_delete(buf, { force = true })
    end)
  end)
end)
