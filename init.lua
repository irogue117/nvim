-- Minimal zero-plugin Neovim config (init.lua)
-- Date: 2026-05-18
-- Requirements (optional): rg, fd, fzf, grep, find, language server binaries (pyright, gopls, rust-analyzer, clangd, typescript-language-server, etc.)
-- File picker: fzf in terminal split (fd/find backends), with quickfix fallback.

-- Install "rg, fd, fzf".
-- For C/C++/Rust "clang, clang-tools-extra".
-- For TS "typescript-language-server".
-- For HTML "vscode-langservers-extracted".
-- For CSS "css-languageserver".

-- Basic options
vim.g.mapleader = " "
vim.g.termguicolors = true

vim.o.scrolloff = 5
vim.o.nu = true
vim.o.relativenumber = true
vim.o.cursorline = true
vim.o.expandtab = true
vim.o.tabstop = 2
vim.o.shiftwidth = 2
vim.o.hlsearch = false
vim.o.incsearch = true
vim.o.swapfile = false
vim.o.backup = false
-- vim.o.wrap = true
-- vim.o.wrapmargin = 20
vim.o.undofile = true
vim.o.undodir = os.getenv("HOME") .. "/.cache/nvim/undodir"
vim.o.list = true
--vim.o.listchars = "tabs:> "
vim.o.path = "**"
vim.o.virtualedit = "block"
vim.o.completeopt = 'menuone,noselect,noinsert'

vim.cmd("colorscheme torte")

-- Helper: check if an executable exists (safe)
local function has_bin(name)
  return vim.fn.executable(name) == 1
end

-- Keymap helper
local function map(mode, lhs, rhs, opts)
  opts = opts or { noremap = true, silent = true }
  vim.api.nvim_set_keymap(mode, lhs, rhs, opts)
end

-- Minimal statusline
vim.o.statusline = '%f %h%m%r%=%-14.(%l,%c%V%) %P'

-- LSP: built-in client setup
local nvim_lsp = vim.lsp
local on_attach = function(client, bufnr)
  local bufmap = function(mode, lhs, rhs)
    vim.api.nvim_buf_set_keymap(bufnr, mode, lhs, rhs, { noremap = true, silent = true })
  end
  bufmap('n', 'gd', '<cmd>lua vim.lsp.buf.definition()<CR>')
  bufmap('n', 'gr', '<cmd>lua vim.lsp.buf.references()<CR>')
  bufmap('n', 'K', '<cmd>lua vim.lsp.buf.hover()<CR>')
  bufmap('n', '<Leader>rn', '<cmd>lua vim.lsp.buf.rename()<CR>')
  bufmap('n', '<Leader>ca', '<cmd>lua vim.lsp.buf.code_action()<CR>')
end

-- Helper to find project root (simple)
local function find_root(fname, patterns)
  patterns = patterns or { '.git', '.' }
  local dir = fname and vim.fs.dirname(fname) or vim.loop.cwd()
  while dir and dir ~= '' do
    for _, p in ipairs(patterns) do
      if vim.fn.isdirectory(dir .. '/' .. p) == 1 or vim.fn.filereadable(dir .. '/' .. p) == 1 then
        return dir
      end
    end
    local parent = vim.fs.dirname(dir)
    if parent == dir then break end
    dir = parent
  end
  return vim.loop.cwd()
end

-- Start and attach LSP client manually (no nvim-lspconfig)
local function setup_server(cmd, filetypes, root_patterns, settings)
  vim.api.nvim_create_autocmd('FileType', {
    pattern = filetypes,
    callback = function(args)
      local bufnr = args.buf
      local fname = vim.api.nvim_buf_get_name(bufnr)
      local root = find_root(fname, root_patterns)
      -- avoid starting if server binary missing
      if not has_bin(cmd[1]) then return end
      local client_id = nvim_lsp.start({
        name = cmd[1],
        cmd = cmd,
        root_dir = root,
        on_attach = on_attach,
        capabilities = vim.lsp.protocol.make_client_capabilities(),
        settings = settings,
      })
      nvim_lsp.buf_attach_client(bufnr, client_id)
      vim.lsp.completion.enable(true, client_id, bufnr, { autotrigger = false })
      -- Manual per-character trigger with blacklist for structural chars
      local blacklist = "(){}[]<>\"'"
      vim.api.nvim_create_autocmd('InsertCharPre', {
        buffer = bufnr,
        callback = function()
          local char = vim.v.char
          if not string.find(blacklist, char, 1, true) then
            vim.schedule(function()
              vim.lsp.completion.get();
            end)
          end
        end,
      })
    end,
  })
end

-- Example servers (install these binaries separately if you want them)
setup_server({ 'pyright-langserver', '--stdio' }, { 'python' })
setup_server({ 'gopls' }, { 'go' })
setup_server({ 'typescript-language-server', '--stdio' }, { 'javascript', 'typescript', 'javascriptreact',
  'typescriptreact' })
setup_server({ 'clangd' }, { 'c', 'cpp', 'objc', 'objcpp' })
setup_server({ 'rust-analyzer' }, { 'rust' })
setup_server({ 'zls' }, { 'zig' })
setup_server({ "lua-language-server" }, { "lua" }, nil, {
  Lua = {
    diagnostics = {
      globals = { "vim" }
    }
  }
})

-- Formatting via LSP
function LspFormatting()
  if not pcall(vim.lsp.buf.format, { async = false }) then
    print('LSP format not available')
  end
end

-- Search & file picker with fallbacks (safe: prefer list-style system calls where possible)

-- FilePicker(): fzf in terminal split -> fd/find quickfix fallback
function FilePicker()
  local tmpfile = vim.fn.tempname()
  local orig_win = vim.api.nvim_get_current_win()

  local function run_fzf(cmd_str)
    -- Open a fresh empty window at the bottom (~40% height)
    vim.cmd('botright new')
    local win = vim.api.nvim_get_current_win()
    local height = math.floor(vim.o.lines * 0.4)
    vim.api.nvim_win_set_height(win, math.max(height, 10))

    -- Clean up window appearance
    vim.wo[win].number = false
    vim.wo[win].relativenumber = false
    vim.wo[win].cursorline = false

    local buf = vim.api.nvim_get_current_buf()
    vim.api.nvim_buf_set_option(buf, 'bufhidden', 'wipe')

    -- Run fzf in terminal; redirect selection to temp file
    vim.fn.termopen(cmd_str .. ' > ' .. vim.fn.shellescape(tmpfile), {
      on_exit = function(_, code, _)
        vim.schedule(function()
          -- Close fzf window
          if vim.api.nvim_win_is_valid(win) then
            vim.api.nvim_win_close(win, true)
          end
          -- Return focus to original window
          if vim.api.nvim_win_is_valid(orig_win) then
            vim.api.nvim_set_current_win(orig_win)
          end
          -- Read selection (code 0 = picked; other = cancelled)
          if code == 0 then
            local lines = vim.fn.readfile(tmpfile)
            if lines and lines[1] and lines[1] ~= '' then
              vim.cmd('edit ' .. vim.fn.fnameescape(lines[1]))
            end
          end
          vim.fn.delete(tmpfile)
        end)
      end,
    })

    vim.cmd('startinsert')
  end

  -- fd + fzf
  if has_bin('fd') and has_bin('fzf') then
    run_fzf("fd --type f --hidden --strip-cwd-prefix --exclude .git | fzf --reverse --prompt='Files> '")
    return
  end

  -- find + fzf
  if has_bin('find') and has_bin('fzf') then
    run_fzf("find . -type f -not -path '*/.git/*' | sed 's|^./||' | fzf --reverse --prompt='Files> '")
    return
  end

  -- fd -> quickfix fallback
  if has_bin('fd') then
    local res = vim.fn.systemlist({ 'fd', '--type', 'f', '--hidden', '--strip-cwd-prefix', '--exclude', '.git' })
    if vim.v.shell_error ~= 0 or #res == 0 then
      print('No files found with fd')
      return
    end
    vim.fn.setqflist({}, 'r', { title = 'fd files', lines = res })
    vim.cmd('copen')
    return
  end

  -- final fallback: find -> quickfix
  local res = vim.fn.systemlist({ "sh", "-c", "find . -type f -not -path './.git/*' -print | sed 's|^./||'" })
  if vim.v.shell_error ~= 0 or #res == 0 then
    print('No files found with find')
    return
  end
  vim.fn.setqflist({}, 'r', { title = 'find files', lines = res })
  vim.cmd('copen')
end

-- RgPrompt(): rg -> grep fallback; results -> quickfix
function RgPrompt()
  vim.ui.input({ prompt = 'search > ' }, function(input)
    if not input or input == '' then return end
    local res = {}
    if has_bin('rg') then
      res = vim.fn.systemlist({ 'rg', '--hidden', '--vimgrep', '--no-ignore-vcs', input })
    elseif has_bin('grep') then
      -- Use a safe shell invocation; escape the pattern
      local pat = vim.fn.shellescape(input)
      res = vim.fn.systemlist({ "sh", "-c", "grep -RIn --exclude-dir=.git --hidden -nH " .. pat .. " || true" })
    else
      print('Neither rg nor grep available')
      return
    end

    if vim.v.shell_error ~= 0 and #res == 0 then
      print('No matches')
      return
    end
    vim.fn.setqflist({}, 'r', { title = 'search: ' .. input, lines = res })
    vim.cmd('copen')
  end)
end

-- Keymaps
map('n', '<Leader>p', ':lua FilePicker()<CR>')    -- file picker (fd/fzf/find/fallback)
map('n', '<Leader>g', ':lua RgPrompt()<CR>')      -- content search (rg/grep)
map('n', '<Leader>f', ':lua LspFormatting()<CR>') -- format with LSP
map("n", "<Leader>q", ":q<CR>")
map("n", "<Leader>w", ":w<CR>")
map('n', '<Leader>co', ':copen<CR>')
map('n', '<Leader>cc', ':cclose<CR>')
map("n", "<Leader>h", ":h ")
map("n", "<Leader>hw", ":h <C-r><C-w><CR>")

-- Notes:
-- 1) fzf is optional: if installed, FilePicker opens an interactive bottom split. If missing, it falls back to quickfix.
-- 2) When invoking external commands in sensitive projects, avoid running Neovim as root and avoid commands that execute project-local scripts (fzf previews can run arbitrary shell commands; we did not enable previews here).
-- 3) Install language servers separately and prefer distro/Homebrew or signed releases.

