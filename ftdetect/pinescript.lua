vim.filetype.add({
  extension = {
    pine = "pine",
    pinescript = "pine",
  },
  pattern = {
    [".*"] = {
      function(path, bufnr)
        local first_line = vim.api.nvim_buf_get_lines(bufnr, 0, 1, false)[1] or ""
        if first_line:match("^//@version=") then
          return "pine"
        end
      end,
      { priority = -math.huge },
    },
  },
})
