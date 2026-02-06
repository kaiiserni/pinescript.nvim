if vim.fn.has("nvim-0.9.0") ~= 1 then
  vim.api.nvim_err_writeln("pinescript.nvim requires Neovim >= 0.9.0")
  return
end

if vim.g.loaded_pinescript then
  return
end
vim.g.loaded_pinescript = 1

if vim.g.pinescript_auto_setup then
  vim.defer_fn(function()
    require("pinescript").setup(vim.g.pinescript_auto_setup)
  end, 0)
end
