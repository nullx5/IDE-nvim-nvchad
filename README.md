# IDE nvim + NvChad

Configuración de Neovim (NvChad v2.5) como IDE para Python: LSP (`basedpyright`), Emmet, depuración con `nvim-dap` + `debugpy`, panel de variables y navegación a definiciones.

## Requisitos

- Neovim >= 0.11 (`nvim --version`)
- `git`, `curl`, `node` + `npm` (para basedpyright), `python3` + `python3-venv` (para debugpy)
- Fuente Nerd Font en la terminal (iconos)

## Instalación (paso a paso)

1. (Si aún no lo tienes) Restaura tu copia de seguridad de `~/.config/nvim`:

   ```bash
   rm -rf ~/.config/nvim
   tar -xzf ~/nvim-backups/nvim-config-20261222-024945.tar.gz -C ~/.config
   ```

2. Copia esta configuración:

   ```bash
   cp -r ~/IDE-nvim-nvchad/nvim ~/.config/nvim
   ```

3. Abre Neovim y sincroniza plugins:

   ```bash
   nvim
   :Lazy sync
   ```

4. Instala los binarios que usa el IDE (requiere red):

   ```vim
   :MasonInstall basedpyright debugpy
   ```

   Si `debugpy` falla por falta de venv: `sudo apt install python3-venv` y repite.

5. Cierra y vuelve a abrir Neovim.

6. Comprueba con el proyecto de ejemplo:

   ```bash
   cd ~/proyecto-python
   nvim main.py
   ```

   - `:LspInfo` (o `:checkhealth lsp`) → `basedpyright` activo en `main.py`.
   - Colócate sobre `Perro` o `presentar` y pulsa `gd` → salta a su definición.
   - `F9` sobre `presentar(mascota)` y `F5` → elige `Launch file`.
   - En la pausa: `F10` (Step Over), `F11` (Step Into), `F12` (Step Out).
   - `<leader>du` muestra/oculta el panel con scope de variables, watches, stacks, breakpoints y consola.
   - `<leader>dq` cierra el panel y termina la sesión.

## Atajos

`<leader>` es la barra espaciadora.

| Acción | Tecla |
|---|---|
| Iniciar / Continuar | `F5` |
| Punto de interrupción | `F9` |
| Step Over | `F10` |
| Step Into | `F11` |
| Step Out | `F12` |
| Go to Definition | `gd` |
| Go to Declaration | `gD` |
| Peek Definition (flotante) | `<leader>pd` |
| Panel de variables / DAP UI | `<leader>du` |
| Cerrar UI y terminar sesión | `<leader>dq` |
| REPL de depuración | `<leader>dr` |
| Diagnósticos LSP (loclist) | `<leader>ds` |
| Formatear | `<leader>fm` |

## Archivos añadidos/modificados

- `lua/configs/lspconfig.lua`: mantiene `emmet_ls`, añade `basedpyright` y `vim.lsp.enable(...)`, y el Peek Definition `<leader>pd`.
- `lua/plugins/dap.lua`: plugins DAP y todos sus keymaps.
- El resto es tu configuración NvChad original.

## Problemas comunes

- `gd` no salta: `:LspInfo` debe mostrar `basedpyright`; si no, `:MasonInstall basedpyright` y reinicia.
- `debugpy` no encontrado: `:MasonInstall debugpy`; si sigue fallando, `:MasonInstall debugpy` tras instalar `python3-venv`.
- El panel no aparece: debe estar en pausa (`F5` con breakpoint); `<leader>du` lo alterna.
- `Launch file` importa mal `zoo`: abre Neovim desde la raíz del proyecto (`cd ~/proyecto-python`).
