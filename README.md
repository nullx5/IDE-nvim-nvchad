# IDE nvim + NvChad

Configuración de Neovim (NvChad v2.5) como IDE para Python: LSP (`basedpyright`), Emmet, depuración con `nvim-dap` + `debugpy`, panel de variables con botones clicables y navegación a definiciones.

## Requisitos

- Neovim >= 0.11 (`nvim --version`)
- `git`, `curl`, `node` + `npm` (para basedpyright), `python3` + `python3-venv` (para debugpy)
- Fuente Nerd Font en la terminal

## Instalación (paso a paso)

1. Clona el repositorio:

   ```bash
   git clone https://github.com/nullx5/IDE-nvim-nvchad.git ~/IDE-nvim-nvchad
   ```

2. (Opcional) Restaura tu copia de seguridad de `~/.config/nvim`:

   ```bash
   rm -rf ~/.config/nvim
   tar -xzf ~/nvim-backups/nvim-config-20261222-024945.tar.gz -C ~/.config
   ```

3. Copia la configuración del repo (usa rsync para no dejar archivos viejos):

   ```bash
   mkdir -p ~/.config/nvim
   rsync -a --delete ~/IDE-nvim-nvchad/nvim/ ~/.config/nvim/
   ```

4. Abre Neovim y sincroniza plugins:

   ```bash
   nvim
   :Lazy sync
   ```

5. Instala los binarios que usa el IDE (requiere red):

   ```vim
   :MasonInstall basedpyright debugpy
   ```

   Si `debugpy` falla por falta de venv: `sudo apt install python3-venv` y repite.

6. Cierra y vuelve a abrir Neovim.

7. Comprueba con el proyecto de ejemplo:

   ```bash
   cd ~/proyecto-python
   nvim main.py
   ```

   No hace falta añadir ningún archivo al proyecto (`pyrightconfig.json` no es necesario). basedpyright detecta la raíz por marcadores (`pyproject.toml`, `.git`, `requirements.txt`, `main.py`, `app.py`, `.venv`, ...) o, si no hay ninguno, usa el directorio desde el que abres Neovim (o el del archivo).

   - `:LspInfo` (o `:checkhealth lsp`) → `basedpyright` activo con `root=/home/.../proyecto-python`.
   - Sobre `Perro`, `Gato` o `presentar` pulsa `gd` → salta a su definición.
   - Sobre un import (`zoo.utilidades`) pulsa `gd` → abre el módulo `zoo/utilidades.py`.
   - `F9` sobre `presentar(mascota)` y `F5` → arranca automáticamente con la configuración `file` (no pregunta qué configuración elegir). `F9` marca la línea con un punto rojo `●`.
   - En la pausa: `F10` (Step Over), `F11` (Step Into), `F12` (Step Out). La línea de ejecución actual se marca con `▶` y se resalta el fondo (`DapStoppedLine`); al avanzar, ambas marcas se mueven con el cursor.
   - Al iniciar la sesión se abre el panel: izquierda variables (Scopes), Breakpoints, Stacks, Watches; abajo REPL con **botones clicables** y consola.
   - `<space>du` muestra/oculta el panel.
   - `<space>dq` cierra el panel y termina la sesión.
   - Al llegar al final de la ejecución (`F5` sin más breakpoints) el panel **no se cierra**: la consola queda visible con la salida y `[Process exited 0]` hasta que la cierres manualmente con `<space>dq` (o `<space>du`).
   - Las pestañas de archivos abiertos por la depuración se cierran solas: al salir de una función (`F12`/Step Out) se cierra la del archivo que ya no está en la pila y, al terminar la ejecución, se cierran todas las que abrió el depurador (se conserva el archivo original y los que tengan breakpoints). El foco permanece en modo normal, así que puedes seguir haciendo clic en las pestañas.

## Atajos

`<space>` es la barra espaciadora.

| Acción | Tecla |
|---|---|
| Iniciar / Continuar | `F5` |
| Punto de interrupción | `F9` |
| Step Over | `F10` |
| Step Into | `F11` |
| Step Out | `F12` |
| Go to Definition | `gd` |
| Go to Declaration | `gD` |
| Peek Definition (flotante) | `<space>pd` |
| Panel de variables / DAP UI | `<space>du` |
| Cerrar UI y terminar sesión | `<space>dq` |
| REPL de depuración | `<space>dr` |
| Diagnósticos LSP (loclist) | `<space>ds` |
| Formatear | `<space>fm` |

## Eventos de depuración

- `F10` (Step Over): ejecuta la línea actual sin entrar en las funciones que llama.
- `F11` (Step Into): entra en la función llamada y salta a su definición.
- `F12` (Step Out): termina la ejecución de la función actual y vuelve a quien la llamó.
- `F5` (Continue): si no hay sesión, arranca automáticamente con la configuración `file` (sin preguntar); si ya está pausada, reanuda hasta el siguiente breakpoint o hasta el final.
- `F9` (Breakpoint): activa/desactiva un punto de interrupción en la línea actual (punto rojo `●`).
- `gd` (Go to Definition): salta a la definición de una función, clase, módulo o paquete.
- `gD` (Go to Declaration): salta a la declaración.
- `<space>pd` (Peek Definition): muestra la definición en una ventana flotante sin moverse; `K` (hover) muestra la documentación/tipo.

## Archivos añadidos/modificados

- `lua/configs/lspconfig.lua`: mantiene `emmet_ls`, añade `basedpyright` con detección automática de raíz (`root_dir` con marcadores y fallback al cwd/directorio del archivo), `extraPaths = { "." }`, reglas de ruido desactivadas (`reportMissingTypeArgument`, tipos desconocidos, etc.) para que un proyecto nuevo sin anotaciones no muestre errores, `vim.lsp.enable(...)` y el Peek Definition `<space>pd`.
- `lua/plugins/dap.lua`: `nvim-dap` con `lazy = false` (clave para que los atajos existan desde el inicio), `nvim-dap-ui` (layout + controles clicables), `nvim-dap-python`, `nvim-dap-virtual-text`; todos los keymaps DAP.
- El resto es tu configuración NvChad original.

## Problemas comunes

- `gd` no salta: `:LspInfo` debe mostrar `basedpyright` y un `root` válido (no `nil`). Si no, instala con `:MasonInstall basedpyright` y reinicia; la raíz se detecta automáticamente, pero para imports relativos abre Neovim desde la raíz del proyecto (`cd mi_proyecto && nvim archivo.py`). Si el proyecto usa un entorno virtual, también puede indicarse en `pyproject.toml` o `pyrightconfig.json`, aunque no es obligatorio.
- `F5`/`F9`/`F10` no hacen nada: el plugin DAP no se cargó; verifica `lazy = false` en `lua/plugins/dap.lua` y reinicia (en NvChad `defaults = { lazy = true }` deja los plugins sin triggers sin cargar).
- `debugpy` no encontrado: `:MasonInstall debugpy`; si sigue fallando, instala `python3-venv` y repite.
- El panel no aparece: debe estar en pausa (`F5` con breakpoint); `<space>du` lo alterna.
- Los botones de depuración no se ven: están en la barra (winbar) del panel REPL inferior; requiere Neovim con `+winbar` (0.11 lo tiene).
- `file` importa mal `zoo`: abre Neovim desde la raíz del proyecto (`cd ~/proyecto-python`).
