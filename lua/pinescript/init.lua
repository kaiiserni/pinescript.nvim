local M = {}

M.version = {
  major = 0,
  minor = 1,
  patch = 0,
}

M.state = {
  config = nil,
  initialized = false,
}

function M.setup(opts)
  if M.state.initialized then
    return
  end

  local config_module = require("pinescript.config")
  M.state.config = config_module.setup(opts)

  require("pinescript.treesitter").setup(M.state.config)
  require("pinescript.lsp").setup(M.state.config)

  M.state.initialized = true
end

function M.get_lsp_path()
  return require("pinescript.lsp").get_binary_path()
end

function M.ensure_lsp(callback)
  local lsp = require("pinescript.lsp")
  if lsp.is_installed() then
    if callback then
      callback(true)
    end
    return true
  end
  lsp.install(callback)
  return false
end

function M.is_lsp_installed()
  return require("pinescript.lsp").is_installed()
end

function M.is_treesitter_installed()
  return require("pinescript.treesitter").is_installed()
end

return M
