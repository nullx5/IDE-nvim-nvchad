-- 1. Cargamos los valores por defecto de NvChad
require("nvchad.configs.lspconfig").defaults()

-- 2. Servidores estándar (sin configuraciones especiales)
local servers = { "html", "cssls", "emmet_ls", "basedpyright", "vtsls" }

-- 3. basedpyright: raíz del proyecto y resolución de imports
-- Funciona en cualquier proyecto Python sin configurar nada:
-- detecta la raíz por marcadores o usa el directorio del proyecto actual.
local python_root_markers = {
  "pyrightconfig.json",
  "pyproject.toml",
  "setup.py",
  "setup.cfg",
  "requirements.txt",
  "Pipfile",
  "poetry.lock",
  "uv.lock",
  "tox.ini",
  ".git",
  ".venv",
  "venv",
  "main.py",
  "app.py",
  "manage.py",
}

local function python_root(bufnr, on_dir)
  local root = vim.fs.root(bufnr, python_root_markers)
  if root then
    on_dir(root)
    return
  end

  local fname = vim.api.nvim_buf_get_name(bufnr)
  local cwd = vim.fn.getcwd()
  local home = vim.fn.expand("~")

  if fname == "" then
    root = cwd
  elseif
    cwd ~= "/"
    and cwd ~= home
    and fname:sub(1, #cwd + 1) == cwd .. "/"
  then
    root = cwd
  else
    root = vim.fs.dirname(fname)
  end

  on_dir(root)
end

vim.lsp.config("basedpyright", {
  root_dir = python_root,
  settings = {
    basedpyright = {
      analysis = {
        autoSearchPaths = true,
        diagnosticMode = "openFilesOnly",
        typeCheckingMode = "basic",
        extraPaths = { "." },
        diagnosticSeverityOverrides = {
          reportImportCycles = "none",
          reportImplicitOverride = "none",
          reportMissingParameterType = "none",
          reportMissingTypeArgument = "none",
          reportUnannotatedClassAttribute = "none",
          reportUnknownArgumentType = "none",
          reportUnknownMemberType = "none",
          reportUnknownParameterType = "none",
          reportUnknownVariableType = "none",
        },
      },
    },
  },
})

-- 3b. vtsls: JavaScript/TypeScript (definiciones, diagnósticos, etc.)
-- Detecta la raíz por marcadores de proyecto JS/TS o usa el cwd/directorio del archivo.
local js_root_markers = {
  "package.json",
  "package-lock.json",
  "yarn.lock",
  "pnpm-lock.yaml",
  "bun.lock",
  "bun.lockb",
  "jsconfig.json",
  "tsconfig.json",
  ".git",
  "main.js",
}

local function js_root(bufnr, on_dir)
  local root = vim.fs.root(bufnr, js_root_markers)
  if root then
    on_dir(root)
    return
  end

  local fname = vim.api.nvim_buf_get_name(bufnr)
  local cwd = vim.fn.getcwd()
  local home = vim.fn.expand("~")

  if fname == "" then
    root = cwd
  elseif
    cwd ~= "/"
    and cwd ~= home
    and fname:sub(1, #cwd + 1) == cwd .. "/"
  then
    root = cwd
  else
    root = vim.fs.dirname(fname)
  end

  on_dir(root)
end

vim.lsp.config("vtsls", {
  root_dir = js_root,
  settings = {
    typescript = {
      tsserver = {
        maxTsServerMemory = 4096,
      },
    },
    javascript = {
      suggest = {
        autoImports = true,
      },
    },
  },
})

-- 4. Configuración de emmet_ls usando la nueva API nativa de Neovim 0.11+
vim.lsp.config("emmet_ls", {
  filetypes = {
    "html", "css", "javascript", "javascriptreact", "typescriptreact",
    "vue", "svelte", "xml", "blade", "php",
  },
  init_options = {
    html = {
      options = {
        ["bem.enabled"] = true,
      },
    },
  },
})

-- 5. Habilitar todos los servidores (necesario en Neovim 0.11+)
vim.lsp.enable(servers)

-- 6. Peek Definition en ventana flotante sin mover el cursor
local function peek_definition()
  local bufnr = vim.api.nvim_get_current_buf()
  local params = vim.lsp.util.make_position_params(0, "utf-8")
  vim.lsp.buf_request(bufnr, "textDocument/definition", params, function(err, result)
    if err or not result then
      return
    end
    local loc = result[1]
    if not loc then
      return
    end
    local uri = loc.uri or loc.targetUri
    local range = loc.range or loc.targetSelectionRange
    if not uri or not range then
      return
    end
    local filename = vim.uri_to_fname(uri)
    local lines = vim.fn.readfile(filename)
    if #lines == 0 then
      return
    end
    local line = range.start.line
    local first = math.max(1, line - 1)
    local last = math.min(#lines, line + 20)
    local preview = {}
    for i = first, last do
      preview[#preview + 1] = lines[i]
    end
    local ft = vim.filetype.match({ filename = filename }) or ""
    vim.lsp.util.open_floating_preview(preview, ft, {
      border = "rounded",
      focus = false,
      title = vim.fn.fnamemodify(filename, ":t") .. ":" .. (line + 1),
      title_pos = "center",
    })
  end)
end

vim.keymap.set("n", "<leader>pd", peek_definition, { desc = "LSP Peek Definition" })
