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

local jutils = require("plugins.java.utils")

local M = {}

local function on_attach(client, bufnr) --- {{{
  -- Prefer Treesitter highlighting for lower latency during editing.
  client.server_capabilities.semanticTokensProvider = nil

  local jdtls = require("jdtls")
  local runner = require("plugins.java.runner")
  local opts = { buf = bufnr, silent = true }
  local function map(mode, lhs, rhs, desc)
    vim.keymap.set(mode, lhs, rhs, vim.tbl_extend("force", opts, { desc = desc }))
  end

  -- stylua: ignore start
  map("n", "<leader>jb", "<Cmd>JdtCompile<CR>", "Java compile workspace")
  map("n", "<leader>jc", "<Cmd>JdtWipeDataAndRestart<CR>", "Java clean workspace cache and restart")
  map("n", "<leader>ju", "<Cmd>JdtUpdateConfig<CR>", "Java update build config")
  map("n", "<leader>jo", jdtls.organize_imports, "Java organize imports")
  map("n", "<leader>js", jdtls.super_implementation, "Java super implementation")
  map("n", "<leader>jv", jdtls.extract_variable, "Java extract variable")
  map("x", "<leader>jv", function() jdtls.extract_variable(true) end, "Java extract variable")
  map("n", "<leader>jK", jdtls.extract_constant, "Java extract constant")
  map("x", "<leader>jK", function() jdtls.extract_constant(true) end, "Java extract constant")
  map("x", "<leader>jm", function() jdtls.extract_method(true) end, "Java extract method")
  map("n", "<leader>jr", runner.run_main, "Java run main / Spring Boot")
  map("n", "<leader>jt", function() runner.run_test("method") end, "Java test current method")
  map("n", "<leader>jC", function() runner.run_test("class") end, "Java test current class")
  map("n", "<leader>ja", function() runner.run_test("all") end, "Java run all tests")
  -- stylua: ignore end
end --- }}}

local function before_init(_, config)
  local settings = vim.deepcopy(config.settings or {})
  settings.java = settings.java or {}
  settings.java.format = settings.java.format or {}
  settings.java.format.settings = jutils.fmt_config(config.root_dir)
  config.settings = settings
end

---@param root_dir? string
---@return string[]|nil
local function build_cmd(root_dir)
  local jdtls_dir = jutils.jdtls_home()
  if not jdtls_dir then
    return nil
  end
  local launcher = jutils.jdtls_launcher(jdtls_dir)
  local config_dir = jutils.jdtls_config_dir(jdtls_dir)
  if not launcher or not config_dir then
    return nil
  end

  local cmd = {
    jutils.java_bin,
    "-Declipse.application=org.eclipse.jdt.ls.core.id1",
    "-Dosgi.bundles.defaultStartLevel=4",
    "-Declipse.product=org.eclipse.jdt.ls.core.product",
    "-Dosgi.checkConfiguration=true",
    "-Dosgi.sharedConfiguration.area=" .. config_dir,
    "-Dosgi.sharedConfiguration.area.readOnly=true",
    "-Dosgi.configuration.cascaded=true",
    "-Dlog.level=ERROR",
    "-Xms1g",
    "-Xmx" .. jutils.jdtls_xmx(),
    "-XX:+UseZGC",
    "-XX:+UseStringDeduplication",
    "-Dsun.zip.disableMemoryMapping=true",
    "--add-modules=ALL-SYSTEM",
    "--add-opens",
    "java.base/java.util=ALL-UNNAMED",
    "--add-opens",
    "java.base/java.lang=ALL-UNNAMED",
  }

  local lombok = jutils.lombok_jar(jdtls_dir)
  if lombok then
    cmd[#cmd + 1] = "-javaagent:" .. lombok
  end

  vim.list_extend(cmd, {
    "-jar",
    launcher,
    "-configuration",
    jutils.jdtls_cache_config_dir(),
    "-data",
    jutils.workspace_dir(root_dir),
  })
  return cmd
end

---@param extra_bundles? string[]
---@return string[]
local function collect_bundles(extra_bundles)
  local bundles = {}
  vim.list_extend(bundles, jutils.decompiler_jars())
  if extra_bundles then
    vim.list_extend(bundles, extra_bundles)
  end
  return bundles
end

local function get_capabilities()
  local ok, blink = pcall(require, "blink.cmp")
  local caps = (ok and blink.get_lsp_capabilities) and blink.get_lsp_capabilities()
    or vim.lsp.protocol.make_client_capabilities()
  caps = vim.deepcopy(caps)
  -- Disable Neovim's recursive libuv file watcher for jdtls to avoid watcher
  -- storms during git branch switches and Maven/Gradle builds on large repos.
  caps.workspace = caps.workspace or {}
  caps.workspace.didChangeWatchedFiles = { dynamicRegistration = false }
  return caps
end

--- Handle `workspace/executeClientCommand` on the jdtls client.
--- nvim-jdtls's global handler returns `nil` for void commands such as
--- spring-boot.nvim's `vscode-spring-boot.ls.start`, which Neovim rejects because
--- a server request must receive either a result (`vim.NIL` for null) or an error.
---@param _ any
---@param params? { command?: string, arguments?: any[] }
---@param ctx { client_id: integer }
---@return any? result
---@return lsp.ResponseError? err
local function execute_client_command(_, params, ctx)
  local command = params and params.command or nil
  local client = vim.lsp.get_client_by_id(ctx.client_id) or {}
  local client_commands = client.commands or {}
  local global_commands = vim.lsp.commands or {}
  local fn = command and (client_commands[command] or global_commands[command]) or nil
  if not fn then
    return nil,
      vim.lsp.rpc_response_error(
        vim.lsp.protocol.ErrorCodes.MethodNotFound,
        "Command " .. tostring(command) .. " not supported on client"
      )
  end

  local ok, result, cmd_err = pcall(fn, params.arguments, ctx)
  if not ok then
    return nil, vim.lsp.rpc_response_error(vim.lsp.protocol.ErrorCodes.InternalError, tostring(result))
  end
  if cmd_err ~= nil then
    return nil, cmd_err
  end
  return result == nil and vim.NIL or result
end

---@param opts? { root_dir?: string, bundles?: string[], extended_capabilities?: table }
M.jdtls_config = function(opts)
  opts = opts or {}
  local extended = opts.extended_capabilities
  if not extended then
    local ok, jdtls = pcall(require, "jdtls")
    if ok and jdtls.extendedClientCapabilities then
      extended = vim.deepcopy(jdtls.extendedClientCapabilities)
      extended.resolveAdditionalTextEditsSupport = true
    end
  end

  return {
    cmd = build_cmd(opts.root_dir),
    root_dir = opts.root_dir,
    capabilities = get_capabilities(),
    flags = {
      debounce_text_changes = 150,
      allow_incremental_sync = true,
    },
    before_init = before_init,
    on_attach = on_attach,
    handlers = {
      ["workspace/executeClientCommand"] = execute_client_command,
    },
    init_options = {
      bundles = collect_bundles(opts.bundles),
      extendedClientCapabilities = extended,
    },
    settings = {
      java = {
        format = { enabled = true },
        autobuild = { enabled = true },
        maxConcurrentBuilds = 4,
        project = { encoding = "UTF-8" },
        foldingRange = { enabled = false },
        selectionRange = { enabled = false },
        inlayHints = { parameterNames = { enabled = "literals" } },
        referencesCodeLens = { enabled = false }, -- 引用计数
        implementationCodeLens = "none",
        eclipse = { downloadSources = false },
        maven = { downloadSources = false, updateSnapshots = false },
        signatureHelp = { enabled = false, description = { enabled = false } },
        contentProvider = { preferred = "fernflowerContentProvider" },
        saveActions = { organizeImports = false },
        sources = { organizeImports = { starThreshold = 9999, staticStarThreshold = 9999 } },
        configuration = {
          maven = { userSettings = jutils.maven_settings() },
          runtimes = jutils.runtimes(),
        },
        codeGeneration = {
          toString = {
            template = "${object.className}{${member.name()}=${member.value}, ${otherMembers}}",
          },
          hashCodeEquals = {
            useJava7Objects = false,
            useInstanceof = true,
          },
          useBlocks = true,
          addFinalForNewDeclaration = "fields",
        },
        import = {
          gradle = { enabled = true },
          maven = { enabled = true },
          exclusions = {
            "**/.git/**",
            "**/.gradle/**",
            "**/.idea/**",
            "**/.settings/**",
            "**/.metadata/**",
            "**/build/**",
            "**/target/**",
            "**/node_modules/**",
            "**/archetype-resources/**",
            "**/META-INF/maven/**",
          },
        },
        templates = {
          typeComment = {
            "/**",
            " * ${type_name}.",
            " *",
            " * @author ${user}",
            " */",
          },
        },
        completion = {
          maxResults = 50,
          guessMethodArguments = "off",
          chain = { enabled = false },
          favoriteStaticMembers = {
            "org.junit.Assert.*",
            "org.junit.Assume.*",
            "org.junit.jupiter.api.Assertions.*",
            "org.junit.jupiter.api.Assumptions.*",
            "org.junit.jupiter.api.DynamicContainer.*",
            "org.junit.jupiter.api.DynamicTest.*",
            "org.assertj.core.api.Assertions.assertThat",
            "org.assertj.core.api.Assertions.assertThatThrownBy",
            "org.assertj.core.api.Assertions.assertThatExceptionOfType",
            "org.assertj.core.api.Assertions.catchThrowable",
            "java.util.Objects.requireNonNull",
            "java.util.Objects.requireNonNullElse",
            "org.mockito.Mockito.*",
          },
          filteredTypes = {
            "com.sun.*",
            "io.micrometer.shaded.*",
            "java.awt.*",
            "org.graalvm.*",
            "jdk.*",
            "sun.*",
          },
          importOrder = {
            "java",
            "javax",
            "org",
            "com",
          },
        },
      },
    },
  }
end

return M

-- vim: fdm=marker fdl=0
