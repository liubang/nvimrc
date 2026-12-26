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
  -- MixedCase/PascalCase:   gsm/gsp
  -- camelCase:              gsc
  -- snake_case:             gs_
  -- UPPER_CASE:             gsu/gsU
  -- Title Case:             gst
  -- Sentence case:          gss
  -- space case:             gs<space>
  -- dash-case/kebab-case:   gs-/gsk
  -- Title-Dash/Title-Kebab: gsK
  -- dot.case:               gs.
  "arthurxavierx/vim-caser",
  keys = {
    { "gsm", mode = { "n", "x" } },
    { "gsp", mode = { "n", "x" } },
    { "gsc", mode = { "n", "x" } },
    { "gs_", mode = { "n", "x" } },
    { "gsu", mode = { "n", "x" } },
    { "gsU", mode = { "n", "x" } },
    { "gst", mode = { "n", "x" } },
    { "gss", mode = { "n", "x" } },
    { "gs<Space>", mode = { "n", "x" } },
    { "gs-", mode = { "n", "x" } },
    { "gsk", mode = { "n", "x" } },
    { "gsK", mode = { "n", "x" } },
    { "gs.", mode = { "n", "x" } },
  },
}
