# IDE nvim + NvChad

Configuración de Neovim (NvChad v2.5) como IDE para Python y JavaScript/TypeScript: LSP (`basedpyright`, `vtsls`), Emmet, depuración con `nvim-dap` + `debugpy` / `js-debug-adapter`, panel de variables con botones clicables de depurracion y navegación a definiciones.

<img width="1920" height="1080" alt="image" src="https://github.com/user-attachments/assets/89fb9bf4-deb0-46e4-9929-9c6615ad2399" />


## Requisitos

- Neovim >= 0.11 (`nvim --version`)
- `git`, `curl`, `node` + `npm` (para basedpyright, vtsls y js-debug-adapter), `python3` + `python3-venv` (para debugpy)
- Fuente Nerd Font en la terminal

## Instalación (paso a paso)

1. Clona el repositorio:

   ```bash
   git clone https://github.com/nullx5/IDE-nvim-nvchad.git ~/IDE-nvim-nvchad
   ```

2. Elimina configuraciones antiguas `~/.config/nvim`:

   ```bash
   rm -rf ~/.config/nvim
   ```

3. Copia la configuración del repo:

   ```bash
   mkdir -p ~/.config/nvim
   cp -a nvim/. ~/.config/nvim/

   ```

4. Abre Neovim y sincroniza plugins:

   ```bash
   nvim
   :Lazy sync
   ```

5. Instala los binarios que usa el IDE (requiere red):

   ```vim
   :MasonInstall basedpyright debugpy vtsls js-debug-adapter
   ```

   Si `debugpy` falla por falta de venv: `sudo apt install python3-venv` y repite.

6. Cierra y vuelve a abrir Neovim.


## Estructura del proyecto

```text
~/IDE-nvim-nvchad/nvim
├── init.lua
├── lazy-lock.json
└── lua
    ├── autocmds.lua
    ├── chadrc.lua
    ├── configs
    │   ├── conform.lua
    │   ├── lazy.lua
    │   └── lspconfig.lua
    ├── mappings.lua
    ├── options.lua
    └── plugins
        ├── dap.lua
        └── init.lua
```

## Atajos

`<space>` es la barra espaciadora.

| Acción | Tecla |
|---|---|
| Cambiar theme | `space + t h` |
| Abrir panel de archivos | `space + e` |
| Cerrar panel de archivos | `space + q` |
| Cambiar a panel izquierdo | `ctrl + h` |
| Cambiar a panel derecho | `ctrl + l` |
| Crear archivo | con el panel de archivos abierto `a` |
| Crear carpeta | con el panel de archivos abierto `a` y `/` al final|
| Copiar archivo | `c` |
| Pegar archivo | `p` |
| Cortar archivo | `x` | 
| Eliminar archivo o carpeta | `d` | 
| Ver ruta de archivo, size y fecha creacion | `ctrl + k` |
| Buscar archivos | `space + f f ` |
| Buscar palabra en archivos | ` space + f w ` |
| Buscar archivos recientes | ` space + f o` |
| Navegar entre pestañas | `tab` |
| Cerrar pestaña | `space + x` |
| Recuperar pestaña | `space + fo` |
| Abrir/Cerrar terminal flotante | `alt + i` |
| Abrir/Cerrar terminal normal | `alt + h` |
| Punto de interrupción | `F9` |
| Iniciar / Continuar | `F5` |
| Step Into | `F11` |
| Step Over | `F10` |
| Step Out | `F12` |
| Ir a la Definicion | `gd` |
| vuelve a la posición anterior| `Ctrl+o` |
| Avanza de nuevo | `Ctrl+i` |
| Ir a la Definicion (flotante) | `<space>pd` |
| Panel de variables / DAP UI | `<space>du` |
| Cerrar UI y terminar sesión | `<space>dq` |
| Comentar lineas | `gc` |
| Descomnetar linea | `gc` |
| Deshacer | `u` |
| Rehacer | `ctrl + o` |
| Git status | `space + gt`| 
| Abrir Gitgraph | `space + g g` |
| Cerrar Gitgraph | `q` |
| Abrir diffview | `space + g d` |
| cerrar diffview | `space + g D` |
| Historial de commits del repo | `space + gH` |
| Historial de commits de un archivo | `space + gh` |
| REPL de depuración | `<space>dr` |
| Diagnósticos LSP (loclist) | `<space>ds` |
| Formatear | `<space>fm` |
| Abre la hoja de atajos completa | `space + c h` |

## Eventos de depuración

- `F10` (Step Over): ejecuta la línea actual sin entrar en las funciones que llama.
- `F11` (Step Into): entra en la función llamada y salta a su definición.
- `F12` (Step Out): termina la ejecución de la función actual y vuelve a quien la llamó.
- `F5` (Continue): si no hay sesión, arranca automáticamente con la configuración `file` (sin preguntar); si ya está pausada, reanuda hasta el siguiente breakpoint o hasta el final.
- `F9` (Breakpoint): activa/desactiva un punto de interrupción en la línea actual (punto rojo `●`).
- `gd` (Go to Definition): salta a la definición de una función, clase, módulo o paquete.
- `gD` (Go to Declaration): salta a la declaración.
- `<space>pd` (Peek Definition): muestra la definición en una ventana flotante sin moverse.

### NOTAS
> Diffview compara lo que se le pasa como revisión a :DiffviewOpen:
- Enter sobre un commit en GitGraph ejecuta `DiffviewOpen <hash>^!`, es decir, compara ese commit contra su padre: muestra exactamente los cambios introducidos por ese commit. Si es el commit raíz, lo compara contra el árbol vacío.
