local M = {}

function M.check()
  vim.health.start("pinescript.nvim")

  if vim.fn.has("nvim-0.9.0") == 1 then
    vim.health.ok("Neovim >= 0.9.0")
  else
    vim.health.error("Neovim >= 0.9.0 required")
  end

  if vim.fn.executable("cc") == 1 or vim.fn.executable("gcc") == 1 then
    vim.health.ok("C compiler available (required for parser compilation)")
  else
    vim.health.error("No C compiler found (cc or gcc required to compile parser)")
  end

  local parser_ok = pcall(vim.treesitter.language.inspect, "pinescript")
  if parser_ok then
    vim.health.ok("Pine tree-sitter parser is installed")
  else
    vim.health.warn("Pine tree-sitter parser not compiled yet (auto-compiles on first .pine file)")
  end

  local lsp_ok = pcall(require, "lspconfig")
  if lsp_ok then
    vim.health.ok("nvim-lspconfig is installed")
  else
    vim.health.warn("nvim-lspconfig not found (required for LSP features)")
  end

  if vim.fn.executable("cargo") == 1 then
    vim.health.ok("cargo is available (required for building LSP)")
  else
    vim.health.warn("cargo not found (Rust >= 1.85 required to build LSP server)")
  end

  local lsp = require("pinescript.lsp")
  if lsp.is_installed() then
    vim.health.ok("LSP server is installed at: " .. lsp.get_binary_path())
  else
    vim.health.info("LSP server not installed (will auto-build on first .pine file)")
  end
end

return M
