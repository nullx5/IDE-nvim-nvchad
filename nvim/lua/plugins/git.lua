local function open_gitgraph()
  -- Si Diffview está abierto en la pestaña actual, cerrarlo antes de dibujar el grafo
  local ok, lib = pcall(require, "diffview.lib")
  if ok and lib.get_current_view and lib.get_current_view() then
    vim.cmd("DiffviewClose")
  end

  -- 500 commits es rápido incluso en repos grandes (con 5000 se congela Neovim)
  local drawn, err = pcall(require("gitgraph").draw, {}, { all = true, max_count = 500 })
  if not drawn then
    vim.notify("GitGraph: " .. tostring(err), vim.log.levels.ERROR)
  end
end

vim.api.nvim_create_autocmd("FileType", {
  pattern = "gitgraph",
  callback = function(ev)
    vim.bo[ev.buf].bufhidden = "wipe"
    vim.keymap.set("n", "q", "<cmd>bdelete!<cr>", {
      buffer = ev.buf,
      silent = true,
      desc = "GitGraph: cerrar grafo",
    })
  end,
})

return {
  {
    "sindrets/diffview.nvim",
    dependencies = { "nvim-tree/nvim-web-devicons" },
    cmd = {
      "DiffviewOpen",
      "DiffviewClose",
      "DiffviewToggleFiles",
      "DiffviewFocusFiles",
      "DiffviewFileHistory",
      "DiffviewRefresh",
    },
    opts = {
      enhanced_diff_hl = true,
      use_icons = true,
      show_help_hints = true,
      view = {
        default = { layout = "diff2_horizontal", winbar_info = true },
        merge_tool = { layout = "diff3_horizontal", winbar_info = true },
        file_history = { layout = "diff2_horizontal", winbar_info = true },
      },
      file_panel = {
        listing_style = "tree",
        win_config = { position = "left", width = 35 },
      },
      file_history_panel = {
        win_config = { position = "bottom", height = 14 },
      },
    },
    keys = {
      { "<leader>gd", "<cmd>DiffviewOpen<cr>", desc = "Git: diff de cambios actuales" },
      { "<leader>gD", "<cmd>DiffviewClose<cr>", desc = "Git: cerrar Diffview" },
      { "<leader>gh", "<cmd>DiffviewFileHistory %<cr>", desc = "Git: historial del archivo actual" },
      { "<leader>gH", "<cmd>DiffviewFileHistory<cr>", desc = "Git: historial del repositorio" },
    },
  },
  {
    "isakbm/gitgraph.nvim",
    dependencies = {
      "sindrets/diffview.nvim",
      "nvim-lua/plenary.nvim",
      "nvim-telescope/telescope.nvim",
    },
    opts = {
      git_cmd = "git",
      symbols = {
        merge_commit = "●",
        merge_commit_end = "●",
        commit = "○",
        commit_end = "○",
      },
      format = {
        timestamp = "%Y-%m-%d %H:%M:%S",
        fields = { "hash", "timestamp", "author", "branch_name", "tag" },
      },
      hooks = {
        -- Enter sobre un commit en el grafo: abre su diff en Diffview
        on_select_commit = function(commit)
          vim.cmd("DiffviewOpen " .. commit.hash .. "^!")
        end,
        -- Selección visual de un rango de commits: abre el diff del rango
        on_select_range_commit = function(from, to)
          local rev
          local has_parent = vim.system({ "git", "rev-parse", "--verify", "--quiet", from.hash .. "^" }, { text = true }):wait()
          if has_parent.code == 0 then
            rev = from.hash .. "~1.." .. to.hash
          else
            -- El rango incluye el commit inicial: comparar contra el árbol vacío
            local empty_tree = vim.trim(vim.fn.system { "git", "hash-object", "-t", "tree", "/dev/null" })
            rev = empty_tree .. ".." .. to.hash
          end
          vim.cmd("DiffviewOpen " .. rev)
        end,
      },
    },
    keys = {
      {
        "<leader>gg",
        open_gitgraph,
        desc = "Git: grafo de commits (GitGraph)",
      },
    },
  },
}
