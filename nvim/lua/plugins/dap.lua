return {
  {
    "mfussenegger/nvim-dap",
    lazy = false,
    dependencies = {
      "rcarriga/nvim-dap-ui",
      "nvim-neotest/nvim-nio",
      "mfussenegger/nvim-dap-python",
      "theHamsta/nvim-dap-virtual-text",
    },
    config = function()
      local dap = require "dap"
      local dapui = require "dapui"
      local map = vim.keymap.set

      dapui.setup {
        controls = {
          enabled = true,
          element = "repl",
        },
        layouts = {
          {
            elements = {
              { id = "scopes", size = 0.35 },
              { id = "breakpoints", size = 0.15 },
              { id = "stacks", size = 0.25 },
              { id = "watches", size = 0.25 },
            },
            size = 40,
            position = "left",
          },
          {
            elements = { "repl", "console" },
            size = 10,
            position = "bottom",
          },
        },
      }

      require("nvim-dap-virtual-text").setup()

      local function define_dap_signs()
        vim.api.nvim_set_hl(0, "DapBreakpointIcon", { fg = "#ff5555" })
        vim.api.nvim_set_hl(0, "DapBreakpointConditionIcon", { fg = "#e7c547" })
        vim.api.nvim_set_hl(0, "DapBreakpointRejectedIcon", { fg = "#6c7380" })
        vim.api.nvim_set_hl(0, "DapLogPointIcon", { fg = "#7aa2f7" })
        vim.api.nvim_set_hl(0, "DapStoppedIcon", { fg = "#ffcc00", bold = true })
        vim.api.nvim_set_hl(0, "DapStoppedLine", { bg = "#2f3b4c" })

        vim.fn.sign_define("DapBreakpoint", {
          text = "●",
          texthl = "DapBreakpointIcon",
          linehl = "",
          numhl = "",
        })
        vim.fn.sign_define("DapBreakpointCondition", {
          text = "◆",
          texthl = "DapBreakpointConditionIcon",
          linehl = "",
          numhl = "",
        })
        vim.fn.sign_define("DapBreakpointRejected", {
          text = "●",
          texthl = "DapBreakpointRejectedIcon",
          linehl = "",
          numhl = "",
        })
        vim.fn.sign_define("DapLogPoint", {
          text = "◆",
          texthl = "DapLogPointIcon",
          linehl = "",
          numhl = "",
        })
        vim.fn.sign_define("DapStopped", {
          text = "▶",
          texthl = "DapStoppedIcon",
          linehl = "DapStoppedLine",
          numhl = "",
        })
      end

      define_dap_signs()
      vim.api.nvim_create_autocmd("ColorScheme", { callback = define_dap_signs })

      local mason_adapter = vim.fn.stdpath "data" .. "/mason/bin/debugpy-adapter"
      local mason_python = vim.fn.stdpath "data" .. "/mason/packages/debugpy/venv/bin/python"
      local python_path = vim.fn.executable(mason_adapter) == 1 and mason_adapter
        or (vim.uv.fs_stat(mason_python) and mason_python or "python3")
      require("dap-python").setup(python_path)

      -- JavaScript / TypeScript con js-debug-adapter (Mason)
      local js_debug_server = vim.fn.stdpath "data"
        .. "/mason/packages/js-debug-adapter/js-debug/src/dapDebugServer.js"
      if vim.uv.fs_stat(js_debug_server) then
        local node_bin = vim.fn.exepath "node"
        if node_bin == "" then
          node_bin = "node"
        end

        dap.adapters["pwa-node"] = {
          type = "server",
          host = "localhost",
          port = "${port}",
          executable = {
            command = node_bin,
            args = { js_debug_server, "${port}" },
          },
        }

        for _, language in ipairs { "javascript", "javascriptreact", "typescript", "typescriptreact" } do
          dap.configurations[language] = {
            {
              type = "pwa-node",
              request = "launch",
              name = "file",
              program = "${file}",
              cwd = "${workspaceFolder}",
              rootPath = "${workspaceFolder}",
              sourceMaps = true,
              skipFiles = { "<node_internals>/**" },
            },
          }
        end
      end

      local initial_bufs = {}
      local debug_bufs = {}

      local function is_file_buf(b)
        return vim.api.nvim_buf_is_valid(b)
          and vim.bo[b].buflisted
          and vim.bo[b].buftype == ""
          and vim.api.nvim_buf_get_name(b) ~= ""
      end

      local function buf_path(b)
        return vim.fn.fnamemodify(vim.api.nvim_buf_get_name(b), ":p")
      end

      local function other_initial_buf(exclude)
        for ib in pairs(initial_bufs) do
          if ib ~= exclude and is_file_buf(ib) then
            return ib
          end
        end
        for _, b in ipairs(vim.api.nvim_list_bufs()) do
          if b ~= exclude and is_file_buf(b) then
            return b
          end
        end
      end

      local function close_debug_buf(b)
        if not is_file_buf(b) or vim.bo[b].modified then
          return false
        end
        local has_bp = false
        local ok_bp, bps = pcall(function()
          return require("dap.breakpoints").get(b)
        end)
        if ok_bp and bps then
          for _, list in pairs(bps) do
            if type(list) == "table" and #list > 0 then
              has_bp = true
              break
            end
          end
        end
        if has_bp then
          return false
        end
        if b == vim.api.nvim_get_current_buf() then
          local fallback = other_initial_buf(b)
          if fallback then
            pcall(vim.api.nvim_set_current_buf, fallback)
          end
        end
        return pcall(vim.api.nvim_buf_delete, b, { force = false })
      end

      local function keep_console_visible()
        vim.defer_fn(function()
          local console_buf
          for _, b in ipairs(vim.api.nvim_list_bufs()) do
            if vim.api.nvim_buf_is_valid(b) and vim.bo[b].filetype == "dapui_console" then
              console_buf = b
              break
            end
          end
          if not console_buf then
            return
          end
          for _, w in ipairs(vim.api.nvim_list_wins()) do
            if vim.api.nvim_win_get_buf(w) == console_buf then
              pcall(vim.fn.win_execute, w, "normal! G")
            end
          end
          vim.cmd "redraw"
        end, 300)
      end

      local function close_debug_bufs()
        local closed = false
        local pending = {}
        for b in pairs(debug_bufs) do
          pending[#pending + 1] = b
        end
        debug_bufs = {}
        for _, b in ipairs(pending) do
          if close_debug_buf(b) then
            closed = true
          end
        end
        if closed then
          vim.cmd "redrawtabline"
        end
      end

      dap.listeners.after.event_initialized["debug_cleanup"] = function()
        initial_bufs = {}
        debug_bufs = {}
        for _, b in ipairs(vim.api.nvim_list_bufs()) do
          if is_file_buf(b) then
            initial_bufs[b] = true
          end
        end
        dapui.open()
      end

      dap.listeners.after.event_stopped["debug_cleanup"] = function()
        vim.defer_fn(function()
          local s = dap.session()
          if not (s and s.stopped_thread_id) then
            return
          end
          local cur = vim.api.nvim_get_current_buf()
          if is_file_buf(cur) and not initial_bufs[cur] then
            debug_bufs[cur] = true
          end
          local active = {}
          for _, thread in pairs(s.threads or {}) do
            for _, frame in ipairs(thread.frames or {}) do
              local p = frame.source and frame.source.path
              if p then
                active[vim.fn.fnamemodify(p, ":p")] = true
              end
            end
          end
          active[buf_path(cur)] = true
          local stale = {}
          for b in pairs(debug_bufs) do
            if not vim.api.nvim_buf_is_valid(b) then
              debug_bufs[b] = nil
            elseif not active[buf_path(b)] then
              stale[#stale + 1] = b
            end
          end
          for _, b in ipairs(stale) do
            debug_bufs[b] = nil
            close_debug_buf(b)
          end
          if #stale > 0 then
            vim.cmd "redrawtabline"
          end
        end, 200)
      end

      local function on_finished()
        close_debug_bufs()
        keep_console_visible()
      end

      dap.listeners.after.event_terminated["dapui_config"] = on_finished
      dap.listeners.after.event_exited["dapui_config"] = on_finished

      local function start_or_continue()
        if dap.session() then
          dap.continue()
          return
        end

        local configs = dap.configurations[vim.bo.filetype] or {}
        local chosen
        for _, c in ipairs(configs) do
          if c.name == "file" then
            chosen = c
            break
          end
        end
        if not chosen then
          for _, c in ipairs(configs) do
            if c.request == "launch" then
              chosen = c
              break
            end
          end
        end
        chosen = chosen or configs[1]
        if chosen then
          dap.run(chosen)
        else
          dap.continue()
        end
      end

      map("n", "<F5>", start_or_continue, { desc = "DAP: Start/Continue" })
      map("n", "<F9>", dap.toggle_breakpoint, { desc = "DAP: Toggle Breakpoint" })
      map("n", "<F10>", dap.step_over, { desc = "DAP: Step Over" })
      map("n", "<F11>", dap.step_into, { desc = "DAP: Step Into" })
      map("n", "<F12>", dap.step_out, { desc = "DAP: Step Out" })
      map("n", "<leader>du", dapui.toggle, { desc = "DAP: Toggle UI (variables panel)" })
      map("n", "<leader>dq", function()
        dapui.close()
        if dap.session() then
          dap.terminate()
        end
      end, { desc = "DAP: Close UI and terminate" })
      map("n", "<leader>dr", dap.repl.open, { desc = "DAP: Open REPL" })
    end,
  },
}
