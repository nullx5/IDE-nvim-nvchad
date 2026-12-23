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

      dap.listeners.after.event_initialized["dapui_config"] = function()
        dapui.open()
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
          local console_win
          for _, w in ipairs(vim.api.nvim_list_wins()) do
            if vim.api.nvim_win_get_buf(w) == console_buf then
              console_win = w
              break
            end
          end
          if console_win then
            vim.api.nvim_set_current_win(console_win)
            vim.cmd "normal! G"
            vim.cmd "redraw"
          end
        end, 300)
      end

      dap.listeners.after.event_terminated["dapui_config"] = keep_console_visible
      dap.listeners.after.event_exited["dapui_config"] = keep_console_visible

      map("n", "<F5>", dap.continue, { desc = "DAP: Start/Continue" })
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
