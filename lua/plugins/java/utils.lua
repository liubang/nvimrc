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

local util = require("venux.utils.util")

local M = {}

local function java_home_valid(home)
  if not home or home == "" then
    return false
  end
  return vim.uv.fs_stat(home .. "/bin/java") ~= nil
end

--- Resolve the JDK 25 home used to run jdtls / lemminx / spring-boot-ls.
--- Prefer JAVA_25_HOME; fall back to PATH java (if JDK 25) or mise temurin-25.
local function resolve_java_home()
  local env_home = os.getenv("JAVA_25_HOME")
  if java_home_valid(env_home) then
    return env_home
  end

  local java_path = vim.fn.exepath("java")
  if java_path ~= "" then
    local real_java = vim.uv.fs_realpath(java_path) or java_path
    local candidate = vim.fs.dirname(vim.fs.dirname(real_java))
    if candidate:find("25", 1, true) and java_home_valid(candidate) then
      return candidate
    end
  end

  if vim.fn.executable("mise") == 1 then
    local ok, out = pcall(vim.fn.systemlist, { "mise", "where", "java@temurin-25" })
    if ok and vim.v.shell_error == 0 and out and out[1] and java_home_valid(out[1]) then
      return out[1]
    end
  end

  return nil
end

local resolved_java_home
local java_home_resolved = false

local function get_java_home()
  if not java_home_resolved then
    resolved_java_home = resolve_java_home()
    java_home_resolved = true
  end
  return resolved_java_home
end

setmetatable(M, {
  __index = function(_, key)
    if key == "java_home" then
      return get_java_home()
    end
    if key == "java_bin" then
      local home = get_java_home()
      return home and (home .. "/bin/java") or "java"
    end
  end,
})

local function first_existing(patterns)
  for _, pattern in ipairs(patterns) do
    local matches = vim.fn.glob(pattern, true, true)
    if #matches > 0 then
      table.sort(matches)
      return matches[#matches]
    end
  end
  return nil
end

--- Locate the jdtls installation directory (prefer Mason, fall back to nvim-java cache).
---@return string|nil
M.jdtls_home = function()
  local data = vim.fn.stdpath("data")
  local candidates = {
    vim.env.JDTLS_HOME or "",
    data .. "/mason/packages/jdtls",
    data .. "/nvim-java/packages/jdtls/*",
  }
  for _, pattern in ipairs(candidates) do
    if pattern ~= "" then
      local dir = first_existing({ pattern })
      if dir and vim.uv.fs_stat(dir .. "/plugins") then
        return dir
      end
    end
  end
  return nil
end

--- Locate the jdtls equinox launcher jar.
---@param jdtls_dir string
---@return string|nil
M.jdtls_launcher = function(jdtls_dir)
  if not jdtls_dir or jdtls_dir == "" then
    return nil
  end
  return first_existing({ jdtls_dir .. "/plugins/org.eclipse.equinox.launcher_*.jar" })
end

--- Locate the platform-specific jdtls config directory.
---@param jdtls_dir string
---@return string|nil
M.jdtls_config_dir = function(jdtls_dir)
  if not jdtls_dir or jdtls_dir == "" then
    return nil
  end
  local suffixes = {}
  if util.is_mac then
    suffixes = util.is_arm and { "config_mac_arm", "config_mac" } or { "config_mac" }
  elseif util.is_linux then
    suffixes = util.is_arm and { "config_linux_arm", "config_linux" } or { "config_linux" }
  else
    suffixes = { "config_win" }
  end
  for _, suffix in ipairs(suffixes) do
    local dir = jdtls_dir .. "/" .. suffix
    if vim.uv.fs_stat(dir) then
      return dir
    end
  end
  return nil
end

--- Locate lombok.jar (prefer LOMBOK_JAR env, then Mason jdtls, then nvim-java cache).
---@param jdtls_dir? string
---@return string|nil
M.lombok_jar = function(jdtls_dir)
  local data = vim.fn.stdpath("data")
  local patterns = {}
  if vim.env.LOMBOK_JAR and vim.env.LOMBOK_JAR ~= "" then
    patterns[#patterns + 1] = vim.env.LOMBOK_JAR
  end
  if jdtls_dir and jdtls_dir ~= "" then
    patterns[#patterns + 1] = jdtls_dir .. "/lombok.jar"
  end
  patterns[#patterns + 1] = data .. "/mason/packages/jdtls/lombok.jar"
  patterns[#patterns + 1] = data .. "/mason/share/jdtls/lombok.jar"
  patterns[#patterns + 1] = data .. "/nvim-java/packages/lombok/*/lombok*.jar"
  return first_existing(patterns)
end

--- Locate Fernflower / vscode-java-decompiler jars if installed via Mason.
---@return string[]
M.decompiler_jars = function()
  local data = vim.fn.stdpath("data")
  local jars = vim.fn.glob(data .. "/mason/packages/vscode-java-decompiler/server/*.jar", true, true)
  table.sort(jars)
  return jars
end

--- Locate the Spring Boot language-server directory or jar.
---@return string|nil
M.spring_boot_ls_path = function()
  local data = vim.fn.stdpath("data")
  local home = vim.uv.os_homedir() or ""
  local patterns = {}
  if vim.env.SPRING_BOOT_LS_PATH and vim.env.SPRING_BOOT_LS_PATH ~= "" then
    patterns[#patterns + 1] = vim.env.SPRING_BOOT_LS_PATH
  end
  patterns[#patterns + 1] = data .. "/mason/share/vscode-spring-boot-tools/language-server.jar"
  patterns[#patterns + 1] = data .. "/mason/packages/vscode-spring-boot-tools/extension/language-server"
  patterns[#patterns + 1] = data .. "/nvim-java/packages/spring-boot-tools/*/extension/language-server"
  if home ~= "" then
    patterns[#patterns + 1] = home .. "/.vscode/extensions/vmware.vscode-spring-boot-*/language-server"
    patterns[#patterns + 1] = home .. "/.vscode-insiders/extensions/vmware.vscode-spring-boot-*/language-server"
  end
  return first_existing(patterns)
end

--- Locate the directory containing Spring Boot JDTLS extension jars.
---@param ls_path? string
---@return string|nil
M.spring_boot_jars_dir = function(ls_path)
  local data = vim.fn.stdpath("data")
  local patterns = {}
  if ls_path and ls_path ~= "" then
    local sibling_jars = vim.fs.dirname(ls_path) .. "/jars"
    if vim.uv.fs_stat(sibling_jars) then
      return sibling_jars
    end
  end
  patterns[#patterns + 1] = data .. "/mason/share/vscode-spring-boot-tools/jdtls"
  patterns[#patterns + 1] = data .. "/mason/share/vscode-spring-boot-tools/jars"
  patterns[#patterns + 1] = data .. "/nvim-java/packages/spring-boot-tools/*/extension/jars"
  return first_existing(patterns)
end

local spring_boot_cache = {}

--- Check whether a file or root directory belongs to a Spring Boot project.
--- Walks upward through all ancestor build files to handle multi-module monorepos.
---@param start_path string
---@return boolean
M.is_spring_boot_project = function(start_path)
  if not start_path or start_path == "" then
    return false
  end
  local dir = vim.uv.fs_stat(start_path)
  local search_dir = (dir and dir.type == "directory") and start_path or vim.fs.dirname(start_path)
  if not search_dir or search_dir == "" then
    return false
  end
  if spring_boot_cache[search_dir] ~= nil then
    return spring_boot_cache[search_dir]
  end

  local build_files = { "pom.xml", "build.gradle", "build.gradle.kts" }
  local found = vim.fs.find(build_files, {
    path = search_dir,
    upward = true,
    stop = vim.uv.os_homedir(),
    type = "file",
    limit = math.huge,
  })
  local is_spring = false
  for _, file in ipairs(found) do
    local f = io.open(file, "r")
    if f then
      local content = f:read("*a")
      f:close()
      if content ~= nil and content:find("spring%-boot") ~= nil then
        is_spring = true
        break
      end
    end
  end

  spring_boot_cache[search_dir] = is_spring
  return is_spring
end

--- Compute a stable per-project workspace directory under stdpath("cache")/jdtls.
---@param root_dir string
---@return string
M.workspace_dir = function(root_dir)
  local normalized = vim.fs.normalize(root_dir or vim.uv.cwd() or "default")
  local name = vim.fn.fnamemodify(normalized, ":t")
  local hash = vim.fn.sha256(normalized):sub(1, 8)
  return vim.fs.joinpath(vim.fn.stdpath("cache"), "jdtls", "workspace", name .. "-" .. hash)
end

--- Writable per-user OSGi config directory paired with read-only sharedConfiguration.area.
---@return string
M.jdtls_cache_config_dir = function()
  return vim.fs.joinpath(vim.fn.stdpath("cache"), "jdtls", "config")
end

--- Choose jdtls max heap size based on JDTLS_XMX env or host memory.
---@return string
M.jdtls_xmx = function()
  local override = vim.env.JDTLS_XMX
  if override and override ~= "" then
    return override
  end
  local total = vim.uv.get_total_memory and vim.uv.get_total_memory() or 0
  local gib = total / (1024 * 1024 * 1024)
  if gib >= 30 then
    return "6g"
  end
  if gib >= 14 then
    return "4g"
  end
  return "2g"
end

M.maven_settings = function()
  if vim.fn.filereadable(vim.fn.expand("~/.m2/settings.xml")) == 1 then
    return vim.fn.expand("~/.m2/settings.xml")
  end
  return ""
end

M.fmt_config = function(root_dir)
  local root = root_dir
  if root == nil then
    root = vim.uv.cwd()
  end
  if not root or root == "" then
    return {}
  end

  local fmt_path = root .. "/eclipse-formatter.xml"
  local has_fmt = vim.uv.fs_stat(fmt_path)
  if has_fmt then
    return {
      url = fmt_path,
      profile = "Eclipse",
    }
  end
  return {}
end

-- see https://github.com/eclipse/eclipse.jdt.ls/wiki/Running-the-JAVA-LS-server-from-the-command-line#initialize-request
local ordered_envs = {
  "J2SE-1.5",
  "JavaSE-1.6",
  "JavaSE-1.7",
  "JavaSE-1.8",
  "JavaSE-9",
  "JavaSE-10",
  "JavaSE-11",
  "JavaSE-12",
  "JavaSE-13",
  "JavaSE-14",
  "JavaSE-15",
  "JavaSE-16",
  "JavaSE-17",
  "JavaSE-18",
  "JavaSE-19",
  "JavaSE-20",
  "JavaSE-21",
  "JavaSE-22",
  "JavaSE-23",
  "JavaSE-24",
  "JavaSE-25",
}

local function get_java_ver_home(v, dv)
  return vim.env["JAVA_" .. v .. "_HOME"] or dv
end

local function pick_default_runtime(result, active_home)
  if active_home then
    for _, entry in ipairs(result) do
      if entry.path == active_home then
        entry.default = true
        return
      end
    end
  end
  for _, preferred in ipairs({ "JavaSE-25", "JavaSE-21", "JavaSE-17" }) do
    for _, entry in ipairs(result) do
      if entry.name == preferred then
        entry.default = true
        return
      end
    end
  end
  result[#result].default = true
end

M.runtimes = function()
  local result = {}
  for _, value in ipairs(ordered_envs) do
    local version = vim.fn.split(value, "-")[2]
    if string.match(version, "%.") then
      version = vim.split(version, "%.")[2]
    end
    local java_home = get_java_ver_home(version)
    if java_home_valid(java_home) then
      local entry = {
        name = value,
        path = java_home,
        default = false,
      }
      local java_sources = java_home .. "/lib/src.zip"
      if vim.uv.fs_stat(java_sources) ~= nil then
        entry.sources = java_sources
      end
      table.insert(result, entry)
    end
  end
  if #result == 0 then
    vim.notify("Please config Java runtimes (JAVA_17_HOME...)")
  else
    pick_default_runtime(result, M.java_home)
  end
  return result
end

return M
