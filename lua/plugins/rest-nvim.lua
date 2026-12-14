return {
  "rest-nvim/rest.nvim",
  dependencies = {
    "nvim-treesitter/nvim-treesitter",
    ft = "http",
    opts = function(_, opts)
      opts.ensure_installed = opts.ensure_installed or {}
      table.insert(opts.ensure_installed, "http")
    end,
  },
  config = function()
    -- use default config rest https://github.com/rest-nvim/rest.nvim#usage

    local keymap = vim.keymap.set

    -- standart keymap
    keymap(
      "n",
      "<leader>rr",
      ":Rest run<CR>",
      { noremap = true, silent = true, desc = "REST: Run request under cursor" }
    )
    keymap("n", "<leader>rl", ":Rest last<CR>", { noremap = true, silent = true, desc = "REST: Run last request" })
    -- use vert to open vertical pannel in nvim
    keymap("n", "<leader>ro", ":vert Rest open<CR>", { noremap = true, silent = true, desc = "REST: Open result pane" })

    -- advance keymap
    keymap("n", "<leader>rn", function()
      vim.ui.input({ prompt = "Input request name (example: get_users): " }, function(input)
        if input and input ~= "" then
          vim.cmd("Rest run " .. input)
        end
      end)
    end, { noremap = true, silent = true, desc = "REST: Run specific request by name" })
    keymap("n", "<leader>ra", function()
      local current_line = vim.fn.line(".")
      local request_count = 0

      for i = 1, vim.fn.line("$") do
        local line = vim.fn.getline(i)
        if line:match("^(GET|POST|PUT|DELETE|PATCH|HEAD|OPTIONS)%s") then
          vim.fn.cursor(i, 1)
          vim.cmd("Rest run")
          request_count = request_count + 1
        end
      end
      vim.fn.cursor(current_line, 0)
      vim.notify("REST: Run" .. request_count .. " request in current file.", vim.log.levels.INFO)
    end, { noremap = true, silent = true, desc = "REST: Run all requests in current file" })

    vim.api.nvim_create_autocmd("FileType", {
      pattern = "rest_nvim_result",
      callback = function()
        vim.keymap.set("n", "q", "<cmd>close<CR>", { buffer = true, silent = true, desc = "Close REST result" })
        vim.keymap.set("n", "<Esc>", "<cmd>close<CR>", { buffer = true, silent = true, desc = "Close REST result" })
      end,
    })

    -- logs keymaps
    keymap("n", "<leader>rL", ":vert Rest logs<CR>", {
      noremap = true,
      silent = true,
      desc = "REST: Open logs file (vertical split)",
    })
    keymap("n", "<leader>rp", function()
      local log_path = vim.fn.stdpath("log") .. "/rest-nvim.log"
      if vim.fn.filereadable(log_path) == 0 then
        vim.notify("REST: Log file not found.", vim.log.levels.WARN)
        return
      end

      -- Read 20 end rows
      local lines = vim.fn.readfile(log_path)
      local last_lines = {}
      local start = math.max(1, #lines - 19)
      for i = start, #lines do
        table.insert(last_lines, lines[i])
      end

      local buf = vim.api.nvim_create_buf(false, true)
      vim.api.nvim_buf_set_lines(buf, 0, -1, false, last_lines)
      vim.api.nvim_set_option_value("filetype", "log", { buf = buf })
      -- or Use vim.bo[buf].filetype (cleaner and universally compatible)
      -- vim.bo[buf].filetype = "log"

      local width = math.min(80, vim.o.columns - 4)
      local height = math.min(20, #last_lines + 2)

      vim.api.nvim_open_win(buf, true, {
        relative = "editor",
        width = width,
        height = height,
        col = math.floor((vim.o.columns - width) / 2),
        row = math.floor((vim.o.lines - height) / 2),
        style = "minimal",
        border = "rounded",
        title = " REST Logs (Last 20 lines) ",
        title_pos = "center",
      })

      vim.keymap.set("n", "q", "<cmd>close<CR>", { buffer = buf, silent = true })
      vim.keymap.set("n", "<Esc>", "<cmd>close<CR>", { buffer = buf, silent = true })
    end, { noremap = true, silent = true, desc = "REST: Quick peek last logs" })

    keymap("n", "<leader>rc", function()
      local log_path = vim.fn.stdpath("log") .. "/rest-nvim.log"
      vim.fn.writefile({}, log_path)
      vim.notify("REST: Logs succesfully clear.", vim.log.levels.INFO)
    end, { noremap = true, silent = true, desc = "REST: Clear logs" })

    -- env keymaps
    -- 5a. Show current environment file
    keymap("n", "<leader>res", ":vert Rest env show<CR>", {
      noremap = true,
      silent = true,
      desc = "REST: Show current .env file",
    })
    -- 5b. Select environment file (native vim.ui.select - alternatif from Telescope)
    keymap("n", "<leader>reS", ":Rest env select<CR>", {
      noremap = true,
      silent = true,
      desc = "REST: Select .env file (native UI)",
    })
    -- 5c. Set environment file manually (dengan input path)
    keymap("n", "<leader>reM", function()
      vim.ui.input({
        prompt = "Path to file .env (example: .env.production): ",
        completion = "file",
      }, function(input)
        if input and input ~= "" then
          vim.cmd("Rest env set " .. input)
          vim.notify("REST: Environment set to " .. input, vim.log.levels.INFO)
        end
      end)
    end, { noremap = true, silent = true, desc = "REST: Manually set .env file path" })
    -- 5d. Quick switch: Toggle between .env and .env.local (general example )
    keymap("n", "<leader>reT", function()
      local current_env =
        vim.fn.system("cat " .. vim.fn.stdpath("data") .. "/rest-nvim.env 2>/dev/null"):gsub("%s+", "")

      if current_env:match("%.env%.local") then
        vim.cmd("Rest env set .env")
        vim.notify("REST: Switched to .env", vim.log.levels.INFO)
      else
        vim.cmd("Rest env set .env.local")
        vim.notify("REST: Switched to .env.local", vim.log.levels.INFO)
      end
    end, { noremap = true, silent = true, desc = "REST: Toggle .env <-> .env.local" })

    -- cookie keymaps
    -- 6a. Open cookies file for view/update manual
    keymap("n", "<leader>rC", ":vert Rest cookies<CR>", {
      noremap = true,
      silent = true,
      desc = "REST: Open cookies file (vertical)",
    })
    -- 6b. Clear cookies (reset session)
    keymap("n", "<leader>rX", function()
      local cookies_path = vim.g.rest_nvim.cookies.path
      vim.fn.writefile({}, cookies_path)
      vim.notify("REST: Cookies success cleared. Session reset.", vim.log.levels.INFO)
    end, { noremap = true, silent = true, desc = "REST: Clear all cookies (reset session)" })

    -- 6c. Show cookies count (quick info)
    keymap("n", "<leader>ri", function()
      local cookies_path = vim.g.rest_nvim.cookies.path
      if vim.fn.filereadable(cookies_path) == 0 then
        vim.notify("REST: not found cookies stored.", vim.log.levels.INFO)
        return
      end

      local lines = vim.fn.readfile(cookies_path)
      local cookie_count = 0
      for _, line in ipairs(lines) do
        if line:match("^%S") and not line:match("^#") then
          cookie_count = cookie_count + 1
        end
      end

      vim.notify("REST: " .. cookie_count .. " cookies stored.", vim.log.levels.INFO)
    end, { noremap = true, silent = true, desc = "REST: Show cookies count" })
    --
  end,
}
