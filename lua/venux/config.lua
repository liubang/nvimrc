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

return {
  lsp = {
    diagnostic = {
      -- stylua: ignore
      icons= {
        Error = " ",
        Warn  = " ",
        Info  = " ",
        Hint  = " ",
      },
    },
  },
  -- stylua: ignore
  kinds = {
    Function      = "󰘧 ",
    Array         = " ",
    Boolean       = " ",
    Class         = " ",
    Color         = " ",
    Constant      = "󰏿 ",
    Constructor   = " ",
    Enum          = "󰯷 ",
    EnumMember    = " ",
    Event         = "󱩠 ",
    Field         = "󰐣 ",
    File          = " ",
    Folder        = " ",
    Interface     = " ",
    Key           = " ",
    Keyword       = "󰰉 ",
    Method        = " ",
    Module        = " ",
    Namespace     = " ",
    Null          = "ﳠ ",
    Number        = "󱌨 ",
    Object        = " ",
    Operator      = "󱓉 ",
    Package       = "󰠰 ",
    Property      = "󰰘 ",
    Reference     = "󰌹 ",
    Snippet       = " ",
    String        = "󱌮 ",
    Struct        = " ",
    Text          = " ",
    TypeParameter = " ",
    Unit          = "󰰧 ",
    Value         = "󰰪 ",
    Variable      = "󰤷 ",
  },
}
