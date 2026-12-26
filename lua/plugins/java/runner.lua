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

-- Lightweight CLI test & main runner for Java (Maven / Gradle) via toggleterm.
-- Avoids nvim-dap overhead while keeping single-method, class, and module runs one keypress away.

local jutils = require("plugins.java.utils")

local M = {}

---@param buf integer
---@return string|nil
local function get_package_name(buf)
  local lines = vim.api.nvim_buf_get_lines(buf, 0, 50, false)
  for _, line in ipairs(lines) do
    local pkg = line:match("^%s*package%s+([%w_.]+)%s*;")
    if pkg then
      return pkg
    end
  end
  return nil
end

---@param buf integer
---@return string|nil class_name, string|nil method_name
local function get_enclosing_symbols(buf)
  local ok, node = pcall(vim.treesitter.get_node, { bufnr = buf })
  if not ok or not node then
    return vim.fn.fnamemodify(vim.api.nvim_buf_get_name(buf), ":t:r"), nil
  end

  local classes = {}
  local method_name
  while node do
    local ntype = node:type()
    if not method_name and ntype == "method_declaration" then
      local name_nodes = node:field("name")
      if name_nodes and name_nodes[1] then
        method_name = vim.treesitter.get_node_text(name_nodes[1], buf)
      end
    elseif ntype == "class_declaration" or ntype == "record_declaration" then
      local name_nodes = node:field("name")
      if name_nodes and name_nodes[1] then
        table.insert(classes, 1, vim.treesitter.get_node_text(name_nodes[1], buf))
      end
    end
    node = node:parent()
  end

  local class_name = #classes > 0 and table.concat(classes, "$")
    or vim.fn.fnamemodify(vim.api.nvim_buf_get_name(buf), ":t:r")
  return class_name, method_name
end

---@param buf integer
---@return "maven"|"gradle"|nil tool, string|nil workdir, string|nil executable
local function detect_build_tool(buf)
  local bufpath = vim.api.nvim_buf_get_name(buf)
  local start = bufpath ~= "" and vim.fs.dirname(bufpath) or vim.uv.cwd()

  local pom = vim.fs.find("pom.xml", { path = start, upward = true, stop = vim.uv.os_homedir(), type = "file" })[1]
  if pom then
    local module_dir = vim.fs.dirname(pom)
    local mvnw = vim.fs.find("mvnw", { path = module_dir, upward = true, stop = vim.uv.os_homedir(), type = "file" })[1]
    local exe = (mvnw and vim.fn.executable(mvnw) == 1) and mvnw or "mvn"
    return "maven", module_dir, exe
  end

  local gradle = vim.fs.find(
    { "build.gradle", "build.gradle.kts" },
    { path = start, upward = true, stop = vim.uv.os_homedir(), type = "file" }
  )[1]
  if gradle then
    local module_dir = vim.fs.dirname(gradle)
    local gradlew =
      vim.fs.find("gradlew", { path = module_dir, upward = true, stop = vim.uv.os_homedir(), type = "file" })[1]
    local exe = (gradlew and vim.fn.executable(gradlew) == 1) and gradlew or "gradle"
    return "gradle", module_dir, exe
  end

  return nil, nil, nil
end

---@param cmd string
---@param cwd string
local function run_in_toggleterm(cmd, cwd)
  vim.cmd("silent! wall")
  local Terminal = require("toggleterm.terminal").Terminal
  Terminal:new({
    cmd = cmd,
    dir = cwd,
    direction = "horizontal",
    hidden = true,
    close_on_exit = false,
  }):open()
end

---@param scope "method"|"class"|"all"
function M.run_test(scope)
  local buf = vim.api.nvim_get_current_buf()
  local tool, workdir, exe = detect_build_tool(buf)
  if not tool or not workdir or not exe then
    vim.notify("No Maven (pom.xml) or Gradle (build.gradle) project found", vim.log.levels.ERROR)
    return
  end

  local pkg = get_package_name(buf)
  local class_name, method_name = get_enclosing_symbols(buf)
  local fqcn = (pkg and class_name) and (pkg .. "." .. class_name) or class_name

  if scope == "method" and not method_name then
    vim.notify("Cursor is not inside a Java test method", vim.log.levels.WARN)
    return
  end
  if (scope == "method" or scope == "class") and (not fqcn or fqcn == "") then
    vim.notify("Could not determine Java test class name", vim.log.levels.WARN)
    return
  end

  local cmd
  if tool == "maven" then
    if scope == "all" then
      cmd = string.format("%s test", vim.fn.shellescape(exe))
    elseif scope == "class" then
      cmd = string.format("%s test -Dtest=%s -DfailIfNoTests=false", vim.fn.shellescape(exe), vim.fn.shellescape(fqcn))
    else
      cmd = string.format(
        "%s test -Dtest=%s -DfailIfNoTests=false",
        vim.fn.shellescape(exe),
        vim.fn.shellescape(fqcn .. "#" .. method_name)
      )
    end
  else
    if scope == "all" then
      cmd = string.format("%s test", vim.fn.shellescape(exe))
    elseif scope == "class" then
      cmd = string.format("%s test --tests %s", vim.fn.shellescape(exe), vim.fn.shellescape(fqcn))
    else
      cmd = string.format("%s test --tests %s", vim.fn.shellescape(exe), vim.fn.shellescape(fqcn .. "." .. method_name))
    end
  end

  run_in_toggleterm(cmd, workdir)
end

function M.run_main()
  local buf = vim.api.nvim_get_current_buf()
  local tool, workdir, exe = detect_build_tool(buf)
  if not tool or not workdir or not exe then
    vim.notify("No Maven (pom.xml) or Gradle (build.gradle) project found", vim.log.levels.ERROR)
    return
  end

  local is_spring = jutils.is_spring_boot_project(workdir)
  local pkg = get_package_name(buf)
  local class_name = get_enclosing_symbols(buf)
  local fqcn = (pkg and class_name) and (pkg .. "." .. class_name) or class_name

  local cmd
  if tool == "maven" then
    if is_spring then
      cmd = string.format("%s spring-boot:run", vim.fn.shellescape(exe))
    elseif fqcn and fqcn ~= "" then
      cmd = string.format("%s compile exec:java -Dexec.mainClass=%s", vim.fn.shellescape(exe), vim.fn.shellescape(fqcn))
    else
      vim.notify("Could not determine Java main class name", vim.log.levels.WARN)
      return
    end
  else
    cmd = string.format("%s %s", vim.fn.shellescape(exe), is_spring and "bootRun" or "run")
  end

  run_in_toggleterm(cmd, workdir)
end

return M
