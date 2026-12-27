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

local M = {}
local health = vim.health

--- Check a single executable and report ok/error.
---@param bin string  executable name
---@param name string  human-readable name
---@param advice string  install hint when missing
---@param severity? "error"|"warn"  default "error"
local function check_executable(bin, name, advice, severity)
  severity = severity or "error"
  if vim.fn.executable(bin) == 1 then
    health.ok(string.format("%s is installed", name))
  else
    health[severity](string.format("Please install %s, %s", name, advice))
  end
end

--- Check a group of executables under a shared heading.
---@param title string
---@param items {bin:string,name:string,advice:string,severity?:string}[]
local function check_group(title, items)
  health.start(title)
  for _, it in ipairs(items) do
    check_executable(it.bin, it.name, it.advice, it.severity)
  end
end

M.check = function()
  -- ── Core ──────────────────────────────────────────────────────────
  check_group("Checking core requirements", {
    { bin = "rg", name = "ripgrep", advice = "Refer to https://github.com/BurntSushi/ripgrep#installation" },
    { bin = "git", name = "git", advice = "Refer to https://git-scm.com/downloads" },
    { bin = "curl", name = "curl", advice = "Refer to https://curl.se/download.html", severity = "warn" },
  })

  -- ── LSP servers and language tools ────────────────────────────────
  check_group("Checking LSP servers", {
    { bin = "clangd", name = "clangd", advice = "Install via mason (:Mason) or system package", severity = "warn" },
    { bin = "gopls", name = "gopls", advice = "Run `go install golang.org/x/tools/gopls@latest`", severity = "warn" },
    {
      bin = "lua-language-server",
      name = "lua-language-server",
      advice = "Install via mason (:Mason)",
      severity = "warn",
    },
    {
      bin = "basedpyright-langserver",
      name = "basedpyright",
      advice = "Install via mason (:Mason)",
      severity = "warn",
    },
    { bin = "ruff", name = "Ruff", advice = "Install via mason (:Mason)", severity = "warn" },
    {
      bin = "vscode-json-language-server",
      name = "JSON language server",
      advice = "Install via mason (:Mason)",
      severity = "warn",
    },
    {
      bin = "yaml-language-server",
      name = "YAML language server",
      advice = "Install via mason (:Mason)",
      severity = "warn",
    },
    {
      bin = "vtsls",
      name = "vtsls (TypeScript language server)",
      advice = "Install via mason (:Mason)",
      severity = "warn",
    },
    {
      bin = "bash-language-server",
      name = "Bash language server",
      advice = "Install via mason (:Mason)",
      severity = "warn",
    },
    {
      bin = "vscode-eslint-language-server",
      name = "ESLint language server",
      advice = "Install via mason (:Mason)",
      severity = "warn",
    },
    { bin = "texlab", name = "texlab", advice = "Install via mason (:Mason)", severity = "warn" },
    { bin = "tombi", name = "tombi", advice = "Install via mason (:Mason)", severity = "warn" },
    { bin = "neocmakelsp", name = "neocmake", advice = "Install via mason (:Mason)", severity = "warn" },
    { bin = "protols", name = "protols", advice = "Install via mason (:Mason)", severity = "warn" },
    {
      bin = "docker-language-server",
      name = "docker-language-server",
      advice = "Install via mason (:Mason)",
      severity = "warn",
    },
    {
      bin = "rust-analyzer",
      name = "rust-analyzer",
      advice = "Install via `rustup component add rust-analyzer`",
      severity = "warn",
    },
    { bin = "thriftls", name = "thriftls", advice = "Install thriftls in PATH", severity = "warn" },
    { bin = "intelephense", name = "intelephense", advice = "Install via mason (:Mason) or npm", severity = "warn" },
    {
      bin = "nginx-language-server",
      name = "nginx-language-server",
      advice = "Install nginx-language-server in PATH",
      severity = "warn",
    },
    { bin = "jdtls", name = "jdtls", advice = "Install via mason (:MasonInstall jdtls)", severity = "warn" },
  })

  -- ── Formatters (conform.nvim) ─────────────────────────────────────
  check_group("Checking formatters", {
    {
      bin = "stylua",
      name = "StyLua",
      advice = "Refer to https://github.com/JohnnyMorganz/StyLua#installation",
      severity = "warn",
    },
    {
      bin = "goimports",
      name = "goimports",
      advice = "Run `go install golang.org/x/tools/cmd/goimports@latest`",
      severity = "warn",
    },
    {
      bin = "gofumpt",
      name = "gofumpt",
      advice = "Run `go install mvdan.cc/gofumpt@latest`",
      severity = "warn",
    },
    {
      bin = "shfmt",
      name = "shfmt",
      advice = "Refer to https://github.com/mvdan/sh#shfmt",
      severity = "warn",
    },
    { bin = "prettier", name = "prettier", advice = "Run `npm install -g prettier`", severity = "warn" },
    {
      bin = "buildifier",
      name = "buildifier",
      advice = "Refer to https://github.com/bazelbuild/buildtools",
      severity = "warn",
    },
    {
      bin = "sql-formatter",
      name = "sql-formatter",
      advice = "Run `npm install -g sql-formatter`",
      severity = "warn",
    },
    {
      bin = "asmfmt",
      name = "asmfmt",
      advice = "Refer to https://github.com/klauspost/asmfmt",
      severity = "warn",
    },
  })

  -- ── Linters (nvim-lint) ───────────────────────────────────────────
  check_group("Checking linters", {
    {
      bin = "buildifier",
      name = "buildifier (lint)",
      advice = "Refer to https://github.com/bazelbuild/buildtools",
      severity = "warn",
    },
    {
      bin = "actionlint",
      name = "actionlint",
      advice = "Refer to https://github.com/rhysd/actionlint",
      severity = "warn",
    },
  })

  -- ── Build / task tools ────────────────────────────────────────────
  check_group("Checking build & task tools", {
    { bin = "bazel", name = "bazel", advice = "Refer to https://bazel.build/install", severity = "warn" },
    { bin = "make", name = "make", advice = "Install via system package manager", severity = "warn" },
  })

  -- ── Language-specific toolchains ──────────────────────────────────
  check_group("Checking language toolchains", {
    {
      bin = "java",
      name = "java",
      advice = "Set JAVA_17_HOME / JAVA_21_HOME / JAVA_25_HOME",
      severity = "warn",
    },
    { bin = "go", name = "go", advice = "Refer to https://go.dev/doc/install", severity = "warn" },
    { bin = "node", name = "node", advice = "Refer to https://nodejs.org/", severity = "warn" },
    { bin = "python3", name = "python3", advice = "Refer to https://www.python.org/", severity = "warn" },
    { bin = "latexmk", name = "latexmk", advice = "Install texlive or mactex", severity = "warn" },
    {
      bin = "tree-sitter",
      name = "tree-sitter CLI",
      advice = "Refer to https://github.com/tree-sitter/tree-sitter",
      severity = "warn",
    },
  })

  -- ── Java tooling (nvim-jdtls / Lombok / Spring Boot) ──────────────
  health.start("Checking Java tooling")
  local ok_java, jutils = pcall(require, "plugins.java.utils")
  if ok_java then
    local jdtls_home = jutils.jdtls_home()
    if jdtls_home then
      health.ok("jdtls home: " .. jdtls_home)
    else
      health.warn("jdtls package not found; install via :MasonInstall jdtls or set JDTLS_HOME")
    end

    local lombok = jutils.lombok_jar(jdtls_home)
    if lombok then
      health.ok("lombok.jar: " .. lombok)
    else
      health.warn("lombok.jar not found; install jdtls via Mason or set LOMBOK_JAR")
    end

    local decompilers = jutils.decompiler_jars()
    if #decompilers > 0 then
      health.ok(("vscode-java-decompiler: %d jars"):format(#decompilers))
    else
      health.warn("vscode-java-decompiler not found; install via :MasonInstall vscode-java-decompiler")
    end

    local sb_ls = jutils.spring_boot_ls_path()
    if sb_ls then
      health.ok("spring-boot-tools: " .. sb_ls)
    else
      health.warn("spring-boot-tools not found; install via :MasonInstall vscode-spring-boot-tools")
    end
  end
end

return M

-- vim: fdm=marker fdl=0
