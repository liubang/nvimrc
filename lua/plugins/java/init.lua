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

local root_markers = {
  { "mvnw", "gradlew", "settings.gradle", "settings.gradle.kts", ".git" },
  { "pom.xml", "build.gradle", "build.gradle.kts" },
}

return {
  {
    "JavaHello/spring-boot.nvim",
    ft = { "java", "yaml", "jproperties" },
    config = function()
      local jutils = require("plugins.java.utils")
      local spring_boot = require("spring_boot")
      local ls_path = spring_boot.get_boot_ls(jutils.spring_boot_ls_path())
      if not ls_path then
        return
      end
      local jars_dir = jutils.spring_boot_jars_dir(ls_path)
      local jars = jars_dir and spring_boot.get_jars(jars_dir) or spring_boot.get_jars()
      spring_boot.setup({
        ls_path = ls_path,
        jars = #jars > 0 and jars or nil,
        java_cmd = jutils.java_bin,
        log_level = "error",
        jvm_args = { "-Dsun.zip.disableMemoryMapping=true" },
        project_filter = jutils.is_spring_boot_project,
        server = {
          flags = {
            debounce_text_changes = 150,
          },
        },
      })
    end,
  },
  {
    "mfussenegger/nvim-jdtls",
    ft = { "java" },
    dependencies = {
      "JavaHello/spring-boot.nvim",
    },
    config = function()
      local jdtls = require("jdtls")
      local cfg = require("plugins.java.config")
      local jutils = require("plugins.java.utils")

      local function attach_jdtls(bufnr)
        local bufname = vim.api.nvim_buf_get_name(bufnr)
        local root_dir = vim.fs.root(bufnr, root_markers) or (bufname ~= "" and vim.fs.dirname(bufname)) or vim.uv.cwd()

        local extra_bundles = {}
        if jutils.is_spring_boot_project(root_dir) then
          local ok, spring_boot = pcall(require, "spring_boot")
          if ok and spring_boot.java_extensions then
            vim.list_extend(extra_bundles, spring_boot.java_extensions())
          end
        end

        local config = cfg.jdtls_config({
          root_dir = root_dir,
          bundles = extra_bundles,
        })
        if not config.cmd then
          vim.notify("jdtls not found. Install it via :MasonInstall jdtls or set JDTLS_HOME.", vim.log.levels.WARN)
          return
        end

        jdtls.start_or_attach(config)
      end

      local group = vim.api.nvim_create_augroup("VenuxJdtlsAttach", { clear = true })
      vim.api.nvim_create_autocmd("FileType", {
        group = group,
        pattern = "java",
        callback = function(ev)
          attach_jdtls(ev.buf)
        end,
      })

      -- Allow refreshing Maven/Gradle project config directly from build files.
      vim.api.nvim_create_autocmd("BufReadPost", {
        group = group,
        pattern = { "pom.xml", "build.gradle", "build.gradle.kts" },
        callback = function(ev)
          vim.keymap.set("n", "<leader>ju", function()
            if #vim.lsp.get_clients({ name = "jdtls" }) == 0 then
              vim.notify("No active jdtls client to update", vim.log.levels.WARN)
              return
            end
            jdtls.update_project_config()
          end, { buf = ev.buf, silent = true, desc = "Java update build config" })
        end,
      })

      if vim.bo.filetype == "java" then
        attach_jdtls(vim.api.nvim_get_current_buf())
      end
    end,
  },
}
