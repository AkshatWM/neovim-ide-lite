local map = vim.keymap.set

-- Move the current line up or down, staying inside the buffer bounds.
local function move_line(delta, insert)
  local line = vim.api.nvim_win_get_cursor(0)[1]
  local last = vim.api.nvim_buf_line_count(0)
  if (delta < 0 and line <= 1) or (delta > 0 and line >= last) then
    return
  end

  local col = vim.api.nvim_win_get_cursor(0)[2]
  vim.cmd(delta < 0 and "m .-2" or "m .+1")
  vim.cmd("normal! ==")

  if insert then
    local new_line = line + delta
    local text = vim.api.nvim_buf_get_lines(0, new_line - 1, new_line, false)[1] or ""
    if col >= #text then
      vim.api.nvim_win_set_cursor(0, { new_line, math.max(#text - 1, 0) })
      vim.cmd("startinsert!")
    else
      vim.api.nvim_win_set_cursor(0, { new_line, col })
      vim.cmd("startinsert")
    end
  end
end

-- Move the selected lines up or down, preserving the selection.
local function move_visual(delta)
  local first = vim.fn.line("v")
  local last = vim.fn.line(".")
  if first > last then
    first, last = last, first
  end

  local total = vim.api.nvim_buf_line_count(0)
  if (delta < 0 and first <= 1) or (delta > 0 and last >= total) then
    return
  end

  local dest = delta < 0 and first - 2 or last + 1
  vim.cmd(("%d,%dmove %d"):format(first, last, dest))

  local new_first, new_last = first + delta, last + delta
  for line = new_first, new_last do
    vim.cmd(("normal! %dG=="):format(line))
  end

  vim.api.nvim_win_set_cursor(0, { new_first, 0 })
  vim.cmd("normal! V")
  vim.api.nvim_win_set_cursor(0, { new_last, 0 })
end

-- file explorer
map("n", "<leader>e", "<cmd>NvimTreeToggle<CR>", { desc = "File explorer" })
map("n", "<leader>o", "<cmd>NvimTreeFindFile<CR>", { desc = "Reveal current file" })

-- Ctrl-S save (keeps insert mode active while typing)
map({ "n", "i" }, "<C-s>", "<cmd>w<cr>", { desc = "Save file" })

-- Ctrl-A select the whole file (replaces the default increment-number behavior)
map("n", "<C-a>", "ggVG", { desc = "Select all" })

-- Alt+Up / Alt+Down to move the current line or selection (like VS Code)
map("n", "<A-Up>", function()
  move_line(-1, false)
end, { desc = "Move line up", silent = true })
map("n", "<A-Down>", function()
  move_line(1, false)
end, { desc = "Move line down", silent = true })
map("i", "<A-Up>", function()
  move_line(-1, true)
end, { desc = "Move line up", silent = true })
map("i", "<A-Down>", function()
  move_line(1, true)
end, { desc = "Move line down", silent = true })
map("v", "<A-Up>", function()
  move_visual(-1)
end, { desc = "Move selection up", silent = true })
map("v", "<A-Down>", function()
  move_visual(1)
end, { desc = "Move selection down", silent = true })

-- Tab / Shift+Tab to indent highlighted blocks without losing selection
map("v", "<Tab>", ">gv", { desc = "Indent selection" })
map("v", "<S-Tab>", "<gv", { desc = "Outdent selection" })

-- Ctrl+P to find files in current project (just like VS Code)
map("n", "<C-p>", "<cmd>FzfLua files<cr>", { desc = "Find files" })

-- Leader + fg to search text across all files (Live Grep)
-- Note: requires 'ripgrep' (rg) installed on your system
map("n", "<leader>fg", "<cmd>FzfLua live_grep<cr>", { desc = "Search text in project" })

-- Leader + fc to search specifically inside your ~/.config/nvim files from anywhere
map("n", "<leader>fc", function()
  require("fzf-lua").files({ cwd = vim.fn.stdpath("config") })
end, { desc = "Search Neovim config files" })

-- Save file and run code in bottom terminal (Leader + r or F5)
map("n", "<leader>r", "<cmd>w<cr><cmd>RunCode<cr>", { desc = "Save and Run Code" })
map("n", "<F5>", "<cmd>w<cr><cmd>RunCode<cr>", { desc = "Save and Run Code" })

-- Close the bottom runner panel
map("n", "<leader>rc", "<cmd>RunClose<cr>", { desc = "Close Code Runner" })

-- Press Esc inside the terminal to exit Terminal Insert mode easily
map("t", "<Esc>", [[<C-\><C-n>]], { desc = "Exit terminal mode" })

-- Move between code and bottom terminal easily using Ctrl + j / k
map({ "n", "t" }, "<C-k>", "<cmd>wincmd k<cr>", { desc = "Move up to code" })
map({ "n", "t" }, "<C-j>", "<cmd>wincmd j<cr>", { desc = "Move down to terminal" })
