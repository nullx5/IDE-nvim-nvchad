-- Libera el nombre "GitGraph" si otro buffer lo retuvo (p. ej. tras :e GitGraph
-- o un buffer viejo). gitgraph.nvim lo reasigna en cada dibujo y, si falla con
-- E95, aborta antes de instalar sus mappings (Enter deja de funcionar).
local function free_gitgraph_name()
  local ok_draw, draw = pcall(require, "gitgraph.draw")
  local target = ok_draw and draw.buf or nil
  for _, buf in ipairs(vim.api.nvim_list_bufs()) do
    if buf ~= target and vim.api.nvim_buf_is_valid(buf) and not vim.bo[buf].modified then
      local name = vim.api.nvim_buf_get_name(buf)
      if vim.fn.fnamemodify(name, ":t") == "GitGraph" then
        local lines = vim.api.nvim_buf_get_lines(buf, 0, 2, false)
        local empty = #lines == 0 or (#lines == 1 and lines[1] == "")
        if vim.bo[buf].filetype == "gitgraph" or empty then
          pcall(vim.api.nvim_buf_set_name, buf, "")
        end
      end
    end
  end
end

local function open_gitgraph()
  -- Si Diffview está abierto en la pestaña actual, cerrarlo antes de dibujar el grafo
  local ok, lib = pcall(require, "diffview.lib")
  if ok and lib.get_current_view and lib.get_current_view() then
    vim.cmd("DiffviewClose")
  end

  free_gitgraph_name()

  -- 500 commits es rápido incluso en repos grandes (con 5000 se congela Neovim)
  local drawn, err = pcall(require("gitgraph").draw, {}, { all = true, max_count = 500 })
  if not drawn then
    vim.notify("GitGraph: " .. tostring(err), vim.log.levels.ERROR)
  end
end

-- Abre un rango/commit en Diffview y avisa si falla (por ejemplo, si Diffview no cargó)
local function open_diffview(rev)
  local ok, err = pcall(vim.cmd, "DiffviewOpen " .. rev)
  if not ok then
    vim.notify("Diffview: " .. tostring(err), vim.log.levels.ERROR)
  end
end

local function open_commit_diff(commit)
  if commit and commit.hash then
    open_diffview(commit.hash .. "^!")
  end
end

-- Hash del árbol vacío, portable entre Unix y Windows (para el commit raíz)
local function empty_tree()
  local hash = vim.trim(vim.fn.system({ "git", "mktree" }, ""))
  if vim.v.shell_error ~= 0 then
    hash = vim.trim(vim.fn.system({ "git", "hash-object", "-t", "tree", "/dev/null" }))
  end
  return hash
end

local function open_range_diff(from, to)
  if not (from and to) then
    return
  end
  local rev
  local has_parent = vim.system({ "git", "rev-parse", "--verify", "--quiet", from.hash .. "^" }, { text = true }):wait()
  if has_parent.code == 0 then
    rev = from.hash .. "~1.." .. to.hash
  else
    -- El rango incluye el commit inicial: comparar contra el árbol vacío
    rev = empty_tree() .. ".." .. to.hash
  end
  open_diffview(rev)
end

local function commit_at_row(row)
  local draw = require("gitgraph.draw")
  local ok, commit = pcall(require("gitgraph.utils").get_commit_from_row, draw.graph or {}, row)
  if ok then
    return commit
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

    -- Fallback por si gitgraph.nvim no alcanza a instalar sus mappings
    vim.keymap.set("n", "<CR>", function()
      open_commit_diff(commit_at_row(vim.api.nvim_win_get_cursor(0)[1]))
    end, {
      buffer = ev.buf,
      silent = true,
      desc = "GitGraph: abrir diff del commit",
    })

    vim.keymap.set("v", "<CR>", function()
      vim.cmd('noau normal! "vy')
      local start_row = vim.fn.getpos("'<")[2]
      local end_row = vim.fn.getpos("'>")[2]
      open_range_diff(commit_at_row(end_row), commit_at_row(start_row))
    end, {
      buffer = ev.buf,
      silent = true,
      desc = "GitGraph: abrir diff del rango",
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
      { "<leader>gd", "<cmd>DiffviewOpen<cr>", desc = "Git: diff de cambios actuales (sin commitear)" },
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
        on_select_commit = open_commit_diff,
        -- Selección visual de un rango de commits: abre el diff del rango
        on_select_range_commit = open_range_diff,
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
