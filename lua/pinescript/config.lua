local M = {}

M.defaults = {
  lsp = {
    enabled = true,
    auto_install = true,
    path = nil,
  },
  treesitter = {
    enabled = true,
    auto_install = true,
  },
}

function M.setup(opts)
  return vim.tbl_deep_extend("force", M.defaults, opts or {})
end

return M
