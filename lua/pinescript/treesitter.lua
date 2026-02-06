local M = {}

local PARSER_NAME = "pinescript"

local function get_plugin_root()
  local source = debug.getinfo(1, "S").source:sub(2)
  return vim.fn.fnamemodify(source, ":h:h:h")
end

local function get_parser_install_dir()
  local dirs = vim.api.nvim_get_runtime_file("parser", true)
  for _, dir in ipairs(dirs) do
    if vim.fn.isdirectory(dir) == 1 and vim.fn.filewritable(dir) == 2 then
      return dir
    end
  end
  local fallback = vim.fn.stdpath("data") .. "/parser"
  vim.fn.mkdir(fallback, "p")
  return fallback
end

local function get_so_path()
  return get_parser_install_dir() .. "/" .. PARSER_NAME .. ".so"
end

function M.compile()
  local cc = vim.fn.executable("cc") == 1 and "cc" or (vim.fn.executable("gcc") == 1 and "gcc" or nil)
  if not cc then
    vim.notify("[pinescript.nvim] No C compiler found (cc or gcc required)", vim.log.levels.ERROR)
    return
  end

  local plugin_root = get_plugin_root()
  local src_dir = plugin_root .. "/grammar/src"
  local so_path = get_so_path()

  local cmd = string.format(
    "%s -shared -o %s -fPIC -I%s %s/parser.c %s/scanner.c -O2",
    cc, vim.fn.shellescape(so_path), vim.fn.shellescape(src_dir),
    vim.fn.shellescape(src_dir), vim.fn.shellescape(src_dir)
  )

  vim.notify("[pinescript.nvim] Compiling Pine tree-sitter parser...", vim.log.levels.INFO)

  local stderr_chunks = {}
  vim.fn.jobstart({ "sh", "-c", cmd }, {
    stderr_buffered = true,
    on_stderr = function(_, data)
      if data then
        vim.list_extend(stderr_chunks, data)
      end
    end,
    on_exit = function(_, code)
      vim.schedule(function()
        if code ~= 0 then
          local err = table.concat(stderr_chunks, "\n"):gsub("^%s+", ""):gsub("%s+$", "")
          vim.notify("[pinescript.nvim] Failed to compile parser: " .. err, vim.log.levels.ERROR)
          return
        end
        vim.notify("[pinescript.nvim] Parser compiled successfully", vim.log.levels.INFO)
      end)
    end,
  })
end

function M.setup(config)
  if not config.treesitter.enabled then
    return
  end

  vim.treesitter.language.register(PARSER_NAME, "pine")

  if config.treesitter.auto_install then
    vim.defer_fn(function()
      M.ensure_installed()
    end, 100)
  end
end

function M.ensure_installed()
  if M.is_installed() then
    return true
  end
  M.compile()
  return false
end

function M.is_installed()
  local ok = pcall(vim.treesitter.language.inspect, PARSER_NAME)
  return ok
end

return M
