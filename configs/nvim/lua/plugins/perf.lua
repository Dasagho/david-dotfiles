return {
  {
    "windwp/nvim-ts-autotag",
    opts = {
      per_filetype = {
        javascript = { enable_rename = false },
        typescript = { enable_rename = false, enable_close = false },
      },
    },
  },
  {
    "nvim-treesitter/nvim-treesitter",
    opts = { folds = { enable = false } },
  },
  {
    "neovim/nvim-lspconfig",
    opts = { folds = { enabled = false } },
  },
}
