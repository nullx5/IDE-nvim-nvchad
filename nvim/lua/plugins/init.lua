return {
  {
    "stevearc/conform.nvim",
    -- event = 'BufWritePre', -- uncomment for format on save
    opts = require "configs.conform",
  },

  {
    "neovim/nvim-lspconfig",
    config = function()
      require "configs.lspconfig"
    end,
  },

  {
    "mattn/emmet-vim",
    ft = { "html", "css", "javascript", "typescriptreact", "vue", "svelte" },
    init = function()
      vim.g.user_emmet_leader_key = '<C-y>'
    end,
  },



}

