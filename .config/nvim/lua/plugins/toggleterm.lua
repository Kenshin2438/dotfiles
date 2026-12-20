local float_ratio = 0.85

return {
  {
    "akinsho/toggleterm.nvim",
    event = "VeryLazy",
    cmd = "ToggleTerm",
    opts = {
      open_mapping = [[<c-\>]],
      shell = "nu",
      direction = "float",
      shade_terminals = false,
      float_opts = {
        border = "curved",
        width = function()
          return math.floor(vim.o.columns * float_ratio)
        end,
        height = function()
          return math.floor(vim.o.lines * float_ratio)
        end,
      },
    },
  },
}
