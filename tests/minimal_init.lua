local root = vim.fn.fnamemodify(debug.getinfo(1, "S").source:sub(2), ":h:h")
vim.opt.runtimepath:prepend(root)

local plenary = vim.env.PLENARY_PATH
if not plenary or plenary == "" then
  for _, path in ipairs({
    "/tmp/plenary.nvim",
    vim.fn.stdpath("data") .. "/lazy/plenary.nvim",
  }) do
    if vim.uv.fs_stat(path) then
      plenary = path
      break
    end
  end
end

if plenary and plenary ~= "" then
  vim.opt.runtimepath:prepend(plenary)
end
