local M = {}

local LSP_REPO = "https://github.com/zelosleone/pinescript-vsc-server-rust"
local LSP_NAME = "pinescript-vsc-server-rust"

function M.get_install_dir()
  return vim.fn.stdpath("data") .. "/pinescript.nvim/lsp"
end

function M.get_binary_path()
  local install_dir = M.get_install_dir()
  local binary = install_dir .. "/" .. LSP_NAME .. "/target/release/" .. LSP_NAME
  if vim.fn.has("win32") == 1 then
    binary = binary .. ".exe"
  end
  return binary
end

function M.is_installed()
  local binary = M.get_binary_path()
  return vim.fn.executable(binary) == 1
end

function M.install(callback)
  if vim.fn.executable("cargo") ~= 1 then
    vim.notify("[pinescript.nvim] cargo not found (Rust >= 1.85 required for LSP)", vim.log.levels.WARN)
    if callback then
      callback(false)
    end
    return
  end

  local install_dir = M.get_install_dir()
  local repo_dir = install_dir .. "/" .. LSP_NAME

  vim.fn.mkdir(install_dir, "p")

  if vim.fn.isdirectory(repo_dir) == 1 then
    vim.notify("[pinescript.nvim] LSP repo exists, rebuilding...", vim.log.levels.INFO)
    M._build(repo_dir, callback)
    return
  end

  vim.notify("[pinescript.nvim] Cloning LSP server repository...", vim.log.levels.INFO)

  vim.fn.jobstart({ "git", "clone", "--depth", "1", LSP_REPO, repo_dir }, {
    on_exit = function(_, code)
      if code ~= 0 then
        vim.schedule(function()
          vim.notify("[pinescript.nvim] Failed to clone LSP repository", vim.log.levels.ERROR)
          if callback then
            callback(false)
          end
        end)
        return
      end
      M._build(repo_dir, callback)
    end,
  })
end

function M._build(repo_dir, callback)
  vim.notify("[pinescript.nvim] Building LSP server (this may take a minute)...", vim.log.levels.INFO)

  local stderr_chunks = {}
  vim.fn.jobstart({ "cargo", "build", "--release" }, {
    cwd = repo_dir,
    stderr_buffered = true,
    on_stderr = function(_, data)
      if data then
        vim.list_extend(stderr_chunks, data)
      end
    end,
    on_exit = function(_, code)
      vim.schedule(function()
        if code ~= 0 then
          local err = table.concat(stderr_chunks, "\n")
          local hint = ""
          if err:find("E0658") then
            hint = " (Rust >= 1.85 required, run: rustup update stable)"
          end
          vim.notify("[pinescript.nvim] Failed to build LSP server" .. hint, vim.log.levels.ERROR)
          if callback then
            callback(false)
          end
          return
        end
        vim.notify("[pinescript.nvim] LSP server installed successfully!", vim.log.levels.INFO)
        if callback then
          callback(true)
        end
      end)
    end,
  })
end

function M.setup(config)
  if not config.lsp.enabled then
    return
  end

  local lspconfig_ok, lspconfig = pcall(require, "lspconfig")
  if not lspconfig_ok then
    return
  end

  local configs = require("lspconfig.configs")
  local util = require("lspconfig.util")

  local binary_path = config.lsp.path or M.get_binary_path()

  if not configs.pinescript then
    configs.pinescript = {
      default_config = {
        cmd = { binary_path },
        filetypes = { "pine" },
        root_dir = function(fname)
          return util.root_pattern(".git")(fname) or util.path.dirname(fname)
        end,
        single_file_support = true,
        settings = {},
      },
    }
  end

  if M.is_installed() or config.lsp.path then
    lspconfig.pinescript.setup({})
  elseif config.lsp.auto_install then
    M.install(function(success)
      if success then
        vim.schedule(function()
          lspconfig.pinescript.setup({})
          for _, buf in ipairs(vim.api.nvim_list_bufs()) do
            if vim.bo[buf].filetype == "pine" then
              vim.api.nvim_buf_call(buf, function()
                vim.cmd("LspStart pinescript")
              end)
            end
          end
        end)
      end
    end)
  end
end

return M
