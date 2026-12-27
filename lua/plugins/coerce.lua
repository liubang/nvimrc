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

return {
  "gregorias/coerce.nvim",
  version = "7.*",
  keys = {
    { "cr", mode = "n", desc = "Coerce word" },
    { "co", mode = "n", desc = "Coerce word (no LSP)" },
    { "gC", mode = "n", desc = "Coerce motion" },
    { "gC", mode = "x", desc = "Coerce selection" },
  },
  opts = {},
}
