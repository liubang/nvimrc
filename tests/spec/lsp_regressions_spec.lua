local function load_server(name)
  return dofile(vim.fn.getcwd() .. "/lua/plugins/lsp/servers/" .. name .. ".lua")
end

describe("LSP defaults regressions", function()
  local calls
  local captured_configs
  local defaults
  local enabled_servers
  local original_config
  local original_enable
  local original_on_attach
  local upstream_configs

  before_each(function()
    package.loaded["plugins.lsp.defaults"] = nil
    defaults = require("plugins.lsp.defaults")
    original_config = vim.lsp.config
    original_enable = vim.lsp.enable
    original_on_attach = defaults.on_attach
    calls = {}
    captured_configs = {}
    enabled_servers = {}
    upstream_configs = {}

    vim.lsp.config = setmetatable({}, {
      __index = function(_, server)
        return upstream_configs[server]
      end,
      __call = function(_, server, opts)
        captured_configs[server] = opts
      end,
    })
    vim.lsp.enable = function(server)
      enabled_servers[server] = true
    end
    defaults.on_attach = function(_, bufnr)
      table.insert(calls, "common:" .. bufnr)
    end
  end)

  after_each(function()
    defaults.on_attach = original_on_attach
    vim.lsp.config = original_config
    vim.lsp.enable = original_enable
    package.loaded["plugins.lsp.defaults"] = nil
  end)

  it("runs upstream and server on_attach callbacks in order without double-wrapping", function()
    local client = {}
    upstream_configs.demo = {
      on_attach = function(received_client, bufnr)
        assert.are.equal(client, received_client)
        table.insert(calls, "upstream:" .. bufnr)
      end,
    }

    local server_on_attach = function(received_client, bufnr)
      assert.are.equal(client, received_client)
      table.insert(calls, "server:" .. bufnr)
    end

    defaults.enable("demo", { on_attach = server_on_attach })
    assert.is_true(enabled_servers.demo)
    captured_configs.demo.on_attach(client, 7)
    assert.are.same({ "upstream:7", "server:7" }, calls)

    -- Re-enabling with upstream already wrapped should not duplicate upstream calls
    calls = {}
    upstream_configs.demo = captured_configs.demo
    defaults.enable("demo", { on_attach = server_on_attach })
    captured_configs.demo.on_attach(client, 8)
    assert.are.same({ "server:8" }, calls)
  end)

  it("registers shared mappings via LspAttach and skips redundant config writes", function()
    defaults.setup()
    local autocmds = vim.api.nvim_get_autocmds({ group = "VenuxLspAttach", event = "LspAttach" })
    assert.are.same(1, #autocmds)
    assert.are.same({
      flags = {
        debounce_text_changes = 150,
        allow_incremental_sync = true,
      },
    }, captured_configs["*"])

    defaults.enable("without_callbacks")
    assert.is_true(enabled_servers.without_callbacks)
    assert.is_nil(captured_configs.without_callbacks)

    defaults.enable("server_only", {
      on_attach = function()
        table.insert(calls, "server")
      end,
    })
    captured_configs.server_only.on_attach({}, 3)
    assert.are.same({ "server" }, calls)
  end)

  it("skips LSP servers whose executable is unavailable", function()
    local original_executable = vim.fn.executable
    vim.fn.executable = function()
      return 0
    end

    local enabled, command = defaults.enable("missing-server", {
      cmd = { "missing-server" },
    })
    vim.fn.executable = original_executable

    assert.is_false(enabled)
    assert.are.same("missing-server", command)
    assert.is_nil(enabled_servers["missing-server"])
  end)

  it("registers documented extended LSP mappings", function()
    defaults.on_attach = original_on_attach
    vim.g.mapleader = " "
    local buf = vim.api.nvim_create_buf(false, true)
    defaults.on_attach({}, buf)

    local workspace_symbols = vim.api.nvim_buf_call(buf, function()
      return vim.fn.maparg(" gw", "n", false, true)
    end)
    local incoming_calls = vim.api.nvim_buf_call(buf, function()
      return vim.fn.maparg(" gc", "n", false, true)
    end)
    local inlay_hints = vim.api.nvim_buf_call(buf, function()
      return vim.fn.maparg(" uh", "n", false, true)
    end)
    local code_action_n = vim.api.nvim_buf_call(buf, function()
      return vim.fn.maparg(" ca", "n", false, true)
    end)
    local code_action_x = vim.api.nvim_buf_call(buf, function()
      return vim.fn.maparg(" ca", "x", false, true)
    end)

    assert.are.same("LSP workspace symbols", workspace_symbols.desc)
    assert.are.same("LSP incoming calls", incoming_calls.desc)
    assert.are.same("Toggle inlay hints", inlay_hints.desc)
    assert.are.same("LSP code actions", code_action_n.desc)
    assert.are.same("LSP code actions", code_action_x.desc)
    vim.api.nvim_buf_delete(buf, { force = true })
  end)
end)

describe("LSP server settings regressions", function()
  it("uses current basedpyright ignore and organize-imports keys", function()
    local basedpyright = load_server("basedpyright").settings.basedpyright

    assert.are.same({ "**/*.pyi" }, basedpyright.analysis.ignore)
    assert.is_nil(basedpyright.analysis.ignorePatterns)
    assert.is_true(basedpyright.disableOrganizeImports)
    assert.is_nil(basedpyright.analysis.disableOrganizeImports)
  end)

  it("removes obsolete gopls keys and supports go.work files", function()
    local config = load_server("gopls")
    local gopls = config.settings.gopls

    assert.is_true(vim.tbl_contains(config.filetypes, "gowork"))
    assert.is_nil(gopls.analyses)
    assert.is_nil(gopls.codelenses.gc_details)
    assert.is_nil(gopls.codelenses.run_vulncheck_exp)
    assert.is_nil(gopls.completeUnimported)
    assert.is_nil(gopls.completionDocumentation)
    assert.is_true(vim.tbl_contains(gopls.directoryFilters, "-bazel-bin"))
    assert.is_true(vim.tbl_contains(gopls.directoryFilters, "-node_modules"))
  end)

  it("resolves gopls local module per root without mutating shared settings", function()
    local base = vim.fn.tempname()
    local mod_a = base .. "/a"
    local mod_b = base .. "/b"
    vim.fn.mkdir(mod_a, "p")
    vim.fn.mkdir(mod_b, "p")
    vim.fn.writefile({ "module example.com/alpha" }, mod_a .. "/go.mod")
    vim.fn.writefile({ "module example.com/beta" }, mod_b .. "/go.mod")

    local config = load_server("gopls")
    local first = { root_dir = mod_a, settings = config.settings }
    local second = { root_dir = mod_b, settings = config.settings }
    config.before_init({}, first)
    config.before_init({}, second)

    vim.fn.delete(base, "rf")

    assert.are.same("example.com/alpha", first.settings.gopls["local"])
    assert.are.same("example.com/beta", second.settings.gopls["local"])
    assert.is_nil(config.settings.gopls["local"])
  end)

  it("loads schemastore lazily in jsonls and yamlls before_init", function()
    local original_schemastore = package.loaded["schemastore"]
    local json_calls, yaml_calls = 0, 0
    package.loaded["schemastore"] = {
      json = {
        schemas = function()
          json_calls = json_calls + 1
          return { { name = "json-schema" } }
        end,
      },
      yaml = {
        schemas = function()
          yaml_calls = yaml_calls + 1
          return { ["https://example.test/schema.json"] = "*.yaml" }
        end,
      },
    }

    local ok, err = pcall(function()
      local jsonls = load_server("jsonls")
      local yamlls = load_server("yamlls")
      assert.are.same(0, json_calls)
      assert.are.same(0, yaml_calls)
      assert.is_nil(jsonls.settings.json.schemas)
      assert.is_nil(yamlls.settings.yaml.schemas)

      local json_client_cfg = { settings = jsonls.settings }
      local yaml_client_cfg = { settings = yamlls.settings }
      jsonls.before_init({}, json_client_cfg)
      yamlls.before_init({}, yaml_client_cfg)

      assert.are.same(1, json_calls)
      assert.are.same(1, yaml_calls)
      assert.are.same({ { name = "json-schema" } }, json_client_cfg.settings.json.schemas)
      assert.are.same({ ["https://example.test/schema.json"] = "*.yaml" }, yaml_client_cfg.settings.yaml.schemas)
      assert.are.same({ enable = false, url = "" }, yamlls.settings.yaml.schemaStore)
      assert.is_nil(jsonls.settings.json.schemas)
      assert.is_nil(yamlls.settings.yaml.schemas)
    end)

    package.loaded["schemastore"] = original_schemastore
    if not ok then
      error(err, 0)
    end
  end)

  it("enables clangd for doxygen C and C++ buffers and tunes completion limits", function()
    local prev_drivers = vim.env.CLANGD_DRIVERS
    vim.env.CLANGD_DRIVERS = "/opt/custom/clang++"
    local config = load_server("clangd")
    vim.env.CLANGD_DRIVERS = prev_drivers

    assert.are.same({ "c", "c.doxygen", "cpp", "cpp.doxygen", "objc", "objcpp", "cuda" }, config.filetypes)
    assert.is_true(vim.tbl_contains(config.cmd, "--limit-results=100"))
    assert.is_true(vim.tbl_contains(config.cmd, "--query-driver=/opt/custom/clang++"))
    assert.is_nil(config.capabilities)
  end)

  it("configures ruff to defer hover and rust_analyzer for large workspaces", function()
    local ruff = load_server("ruff")
    local client = { server_capabilities = { hoverProvider = true } }
    ruff.on_attach(client)
    assert.is_false(client.server_capabilities.hoverProvider)

    local rust = load_server("rust_analyzer").settings["rust-analyzer"]
    assert.are.same({ command = "clippy", extraArgs = { "--no-deps" } }, rust.check)
    assert.is_true(vim.tbl_contains(rust.files.excludeDirs, "target"))
    assert.is_true(vim.tbl_contains(rust.files.excludeDirs, "node_modules"))

    local texlab = load_server("texlab").settings.texlab
    assert.is_false(texlab.build.onSave)
    assert.are.same("build", texlab.auxDirectory)
  end)
end)

describe("jdtls regressions", function()
  local java_config
  local jutils
  local original_java_config
  local original_maven_settings
  local original_runtimes
  local tempdirs

  before_each(function()
    original_java_config = package.loaded["plugins.java.config"]
    package.loaded["plugins.java.config"] = nil
    jutils = require("plugins.java.utils")
    original_maven_settings = jutils.maven_settings
    original_runtimes = jutils.runtimes
    jutils.maven_settings = function()
      return ""
    end
    jutils.runtimes = function()
      return {}
    end
    java_config = require("plugins.java.config")
    tempdirs = {}
  end)

  after_each(function()
    jutils.maven_settings = original_maven_settings
    jutils.runtimes = original_runtimes
    package.loaded["plugins.java.config"] = original_java_config
    for _, dir in ipairs(tempdirs) do
      vim.fn.delete(dir, "rf")
    end
  end)

  local function make_roots()
    local base = vim.fn.tempname()
    table.insert(tempdirs, base)
    local roots = {
      with_formatter = base .. "/with_formatter",
      without_formatter = base .. "/without_formatter",
      other_formatter = base .. "/other_formatter",
    }
    for _, root in pairs(roots) do
      vim.fn.mkdir(root, "p")
    end
    vim.fn.writefile({ "<profiles />" }, roots.with_formatter .. "/eclipse-formatter.xml")
    vim.fn.writefile({ "<profiles />" }, roots.other_formatter .. "/eclipse-formatter.xml")
    return roots
  end

  local function formatter_at(root)
    return {
      url = root .. "/eclipse-formatter.xml",
      profile = "Eclipse",
    }
  end

  it("uses current jdtls keys and performance tuning", function()
    local cfg = java_config.jdtls_config()
    local java = cfg.settings.java

    assert.is_true(java.codeGeneration.hashCodeEquals.useInstanceof)
    assert.is_nil(java.codeGeneration.hashCodeEquals.useInstanceOf)
    assert.are.equal("none", java.implementationCodeLens)
    assert.is_nil(java.implementationsCodeLens)
    assert.is_nil(java.codeLens)
    assert.is_nil(java.semanticHighlighting)
    assert.are.equal("fernflowerContentProvider", java.contentProvider.preferred)

    -- Performance & large-codebase safeguards
    assert.are.equal(150, cfg.flags.debounce_text_changes)
    assert.is_true(cfg.flags.allow_incremental_sync)
    assert.is_false(cfg.capabilities.workspace.didChangeWatchedFiles.dynamicRegistration)
    assert.are.equal(50, java.completion.maxResults)
    assert.are.equal("off", java.completion.guessMethodArguments)
    assert.is_false(java.completion.chain.enabled)
    assert.is_false(java.foldingRange.enabled)
    assert.is_false(java.selectionRange.enabled)
    assert.is_true(vim.tbl_contains(java.import.exclusions, "**/build/**"))
    assert.is_true(vim.tbl_contains(java.import.exclusions, "**/.gradle/**"))
  end)

  it("configures read-only cascaded OSGi area and adaptive Xmx for jdtls", function()
    local prev_xmx = vim.env.JDTLS_XMX
    vim.env.JDTLS_XMX = "8g"
    local orig_home = jutils.jdtls_home
    local orig_launcher = jutils.jdtls_launcher
    local orig_cfg_dir = jutils.jdtls_config_dir
    local orig_lombok = jutils.lombok_jar
    jutils.jdtls_home = function()
      return "/opt/jdtls"
    end
    jutils.jdtls_launcher = function()
      return "/opt/jdtls/plugins/org.eclipse.equinox.launcher_1.0.jar"
    end
    jutils.jdtls_config_dir = function()
      return "/opt/jdtls/config_mac_arm"
    end
    jutils.lombok_jar = function()
      return "/opt/jdtls/lombok.jar"
    end

    local ok, err = pcall(function()
      local cmd = java_config.jdtls_config({ root_dir = "/tmp/demo" }).cmd
      assert.is_true(vim.tbl_contains(cmd, "-Dosgi.sharedConfiguration.area=/opt/jdtls/config_mac_arm"))
      assert.is_true(vim.tbl_contains(cmd, "-Dosgi.sharedConfiguration.area.readOnly=true"))
      assert.is_true(vim.tbl_contains(cmd, "-Dosgi.configuration.cascaded=true"))
      assert.is_true(vim.tbl_contains(cmd, "-Xmx8g"))
      assert.is_true(vim.tbl_contains(cmd, "-Dsun.zip.disableMemoryMapping=true"))
      assert.is_true(vim.tbl_contains(cmd, "-javaagent:/opt/jdtls/lombok.jar"))
      assert.is_true(vim.tbl_contains(cmd, jutils.jdtls_cache_config_dir()))
      assert.is_false(vim.tbl_contains(cmd, "/opt/jdtls/config_mac_arm"))
    end)

    vim.env.JDTLS_XMX = prev_xmx
    jutils.jdtls_home = orig_home
    jutils.jdtls_launcher = orig_launcher
    jutils.jdtls_config_dir = orig_cfg_dir
    jutils.lombok_jar = orig_lombok
    if not ok then
      error(err, 0)
    end
  end)

  it("resolves formatter settings per root before initialization without sharing state", function()
    local roots = make_roots()
    local config = java_config.jdtls_config()
    local first = { root_dir = roots.with_formatter, settings = config.settings }
    local second = { root_dir = roots.without_formatter, settings = config.settings }
    local third = { root_dir = roots.other_formatter, settings = config.settings }

    assert.is_function(config.before_init)
    assert.is_nil(config.settings.java.format.settings)
    config.before_init({}, first)
    config.before_init({}, second)
    config.before_init({}, third)

    assert.are.same(formatter_at(roots.with_formatter), first.settings.java.format.settings)
    assert.are.same({}, second.settings.java.format.settings)
    assert.are.same(formatter_at(roots.other_formatter), third.settings.java.format.settings)
    assert.is_true(first.settings.java.format.enabled)
    assert.is_nil(config.settings.java.format.settings)
  end)

  it("keeps the no-argument fmt_config cwd fallback", function()
    local roots = make_roots()
    local previous_cwd = vim.uv.cwd()
    local resolved_cwd
    local ok, result = pcall(function()
      vim.cmd("cd " .. vim.fn.fnameescape(roots.with_formatter))
      resolved_cwd = vim.uv.cwd()
      return jutils.fmt_config()
    end)
    vim.cmd("cd " .. vim.fn.fnameescape(previous_cwd))

    assert.is_true(ok, tostring(result))
    assert.are.same(formatter_at(resolved_cwd), result)
    assert.are.same({}, jutils.fmt_config(roots.without_formatter))
  end)

  it("does not expose Java debug mappings and binds working nvim-jdtls commands", function()
    local original_jdtls = package.loaded["jdtls"]
    package.loaded["jdtls"] = {
      organize_imports = function() end,
      super_implementation = function() end,
      extract_variable = function() end,
      extract_constant = function() end,
      extract_method = function() end,
    }

    local ok, err = pcall(function()
      local config = java_config.jdtls_config()
      local buf = vim.api.nvim_create_buf(false, true)
      config.on_attach({ server_capabilities = {} }, buf)

      local debug_method = vim.api.nvim_buf_call(buf, function()
        return vim.fn.maparg(" jT", "n", false, true)
      end)
      local debug_all = vim.api.nvim_buf_call(buf, function()
        return vim.fn.maparg(" jA", "n", false, true)
      end)
      local run_method = vim.api.nvim_buf_call(buf, function()
        return vim.fn.maparg(" jt", "n", false, true)
      end)
      local compile_ws = vim.api.nvim_buf_call(buf, function()
        return vim.fn.maparg(" jb", "n", false, true)
      end)
      local wipe_ws = vim.api.nvim_buf_call(buf, function()
        return vim.fn.maparg(" jc", "n", false, true)
      end)

      assert.are.same({}, debug_method)
      assert.are.same({}, debug_all)
      assert.are.same("Java test current method", run_method.desc)
      assert.are.same("<Cmd>JdtCompile<CR>", compile_ws.rhs)
      assert.are.same("<Cmd>JdtWipeDataAndRestart<CR>", wipe_ws.rhs)
      vim.api.nvim_buf_delete(buf, { force = true })
    end)

    package.loaded["jdtls"] = original_jdtls
    if not ok then
      error(err, 0)
    end
  end)

  it("handles workspace/executeClientCommand void and async commands with vim.NIL", function()
    local config = java_config.jdtls_config()
    local handler = config.handlers and config.handlers["workspace/executeClientCommand"]
    assert.is_function(handler)

    local original_commands = vim.lsp.commands
    local original_get_client = vim.lsp.get_client_by_id
    vim.lsp.commands = {
      ["test.void"] = function()
        -- Mimic spring_boot's void `vscode-spring-boot.ls.start` command.
      end,
      ["test.async_void"] = function()
        local co = coroutine.running()
        vim.defer_fn(function()
          coroutine.resume(co)
        end, 10)
        coroutine.yield()
      end,
      ["test.value"] = function()
        return { ok = true }
      end,
      ["test.false"] = function()
        return false
      end,
      ["test.explicit_err"] = function()
        return nil, vim.lsp.rpc_response_error(vim.lsp.protocol.ErrorCodes.InvalidParams, "bad arg")
      end,
      ["test.client_override"] = function()
        return "global"
      end,
      ["test.fail"] = function()
        error("boom")
      end,
    }
    vim.lsp.get_client_by_id = function()
      return {
        commands = {
          ["test.client_override"] = function()
            return "client"
          end,
        },
      }
    end

    local ok, err = pcall(function()
      local function invoke(command)
        -- Mirror vim.lsp.rpc: run the handler inside a resumable coroutine and
        -- read its return values once the coroutine finishes (after any yield).
        local res, rpc_err, done
        local co = coroutine.create(function()
          res, rpc_err = handler(nil, { command = command, arguments = {} }, { client_id = 1 })
          done = true
        end)
        assert.is_true(coroutine.resume(co))
        vim.wait(1000, function()
          return done == true
        end, 10)
        assert.is_true(done)
        return res, rpc_err
      end

      local void_result, void_err = invoke("test.void")
      assert.are.equal(vim.NIL, void_result)
      assert.is_nil(void_err)

      local async_result, async_err = invoke("test.async_void")
      assert.are.equal(vim.NIL, async_result)
      assert.is_nil(async_err)

      local value_result, value_err = invoke("test.value")
      assert.are.same({ ok = true }, value_result)
      assert.is_nil(value_err)

      local false_result, false_err = invoke("test.false")
      assert.is_false(false_result)
      assert.is_nil(false_err)

      local explicit_result, explicit_err = invoke("test.explicit_err")
      assert.is_nil(explicit_result)
      assert.are.equal(vim.lsp.protocol.ErrorCodes.InvalidParams, explicit_err.code)

      local nil_cmd_result, nil_cmd_err = invoke(nil)
      assert.is_nil(nil_cmd_result)
      assert.are.equal(vim.lsp.protocol.ErrorCodes.MethodNotFound, nil_cmd_err.code)

      local override_result, override_err = invoke("test.client_override")
      assert.are.equal("client", override_result)
      assert.is_nil(override_err)

      local missing_result, missing_err = invoke("test.missing")
      assert.is_nil(missing_result)
      assert.are.equal(vim.lsp.protocol.ErrorCodes.MethodNotFound, missing_err.code)

      local fail_result, fail_err = invoke("test.fail")
      assert.is_nil(fail_result)
      assert.are.equal(vim.lsp.protocol.ErrorCodes.InternalError, fail_err.code)
      assert.truthy(fail_err.message:find("boom", 1, true))
    end)

    vim.lsp.commands = original_commands
    vim.lsp.get_client_by_id = original_get_client
    if not ok then
      error(err, 0)
    end
  end)
end)
