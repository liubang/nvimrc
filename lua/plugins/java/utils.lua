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

local M = {}

local function java_home_valid(home)
  if not home or home == "" then
    return false
  end
  return vim.uv.fs_stat(home .. "/bin/java") ~= nil
end

--- Resolve the JDK 25 home used to run jdtls / lemminx / java tooling.
--- Prefer JAVA_25_HOME; if it is unset or points to a removed install,
--- fall back to mise's current temurin-25 install (dynamic, no hardcoded path).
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
