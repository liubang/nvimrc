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
local ExecutionEnvironment = {
  J2SE_1_5 = "J2SE-1.5",
  JavaSE_1_6 = "JavaSE-1.6",
  JavaSE_1_7 = "JavaSE-1.7",
  JavaSE_1_8 = "JavaSE-1.8",
  JavaSE_9 = "JavaSE-9",
  JavaSE_10 = "JavaSE-10",
  JavaSE_11 = "JavaSE-11",
  JavaSE_12 = "JavaSE-12",
  JavaSE_13 = "JavaSE-13",
  JavaSE_14 = "JavaSE-14",
  JavaSE_15 = "JavaSE-15",
  JavaSE_16 = "JavaSE-16",
  JavaSE_17 = "JavaSE-17",
  JavaSE_18 = "JavaSE-18",
  JavaSE_19 = "JavaSE-19",
  JAVASE_20 = "JavaSE-20",
  JAVASE_21 = "JavaSE-21",
  JAVASE_22 = "JavaSE-22",
  JAVASE_23 = "JavaSE-23",
  JAVASE_24 = "JavaSE-24",
  JAVASE_25 = "JavaSE-25",
}

local function get_java_ver_home(v, dv)
  return vim.env["JAVA_" .. v .. "_HOME"] or dv
end

M.runtimes = function()
  local result = {}
  for _, value in pairs(ExecutionEnvironment) do
    local version = vim.fn.split(value, "-")[2]
    if string.match(version, "%.") then
      version = vim.split(version, "%.")[2]
    end
    local java_home = get_java_ver_home(version)
    local default_jdk = false
    if java_home_valid(java_home) then
      local java_sources = java_home .. "/lib/src.zip"
      if ExecutionEnvironment.JavaSE_17 == value then
        default_jdk = true
      end
      table.insert(result, {
        name = value,
        path = java_home,
        sources = java_sources,
        default = default_jdk,
      })
    end
  end
  if #result == 0 then
    vim.notify("Please config Java runtimes (JAVA_17_HOME...)")
  end
  return result
end

return M
