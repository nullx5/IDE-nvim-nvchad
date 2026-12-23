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

      local mason_adapter = vim.fn.stdpath "data" .. "/mason/bin/debugpy-adapter"
      local mason_python = vim.fn.stdpath "data" .. "/mason/packages/debugpy/venv/bin/python"
      local python_path = vim.fn.executable(mason_adapter) == 1 and mason_adapter
        or (vim.uv.fs_stat(mason_python) and mason_python or "python3")
      require("dap-python").setup(python_path)

      dap.listeners.after.event_initialized["dapui_config"] = function()
        dapui.open()
      end
      dap.listeners.before.event_terminated["dapui_config"] = function()
        dapui.close()
      end
      dap.listeners.before.event_exited["dapui_config"] = function()
        dapui.close()
      end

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
