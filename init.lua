vim.g.mapleader = " "
vim.g.termguicolors = true

vim.o.scrolloff = 5
vim.o.nu = true
vim.o.relativenumber = true
vim.o.cursorline = true
vim.o.expandtab = true
vim.o.tabstop = 4
vim.o.shiftwidth = 4
vim.o.hlsearch = false
vim.o.incsearch = true
vim.o.swapfile = false
vim.o.backup = false
vim.o.wrap = false
vim.o.undofile = true
vim.o.undodir = os.getenv("HOME") .. "/.cache/nvim/undodir"
vim.o.list = true
--vim.o.listchars = "tabs:> "
vim.o.path = "**"
vim.o.virtualedit = "block"

local map = vim.keymap.set

map("n", "n", "nzzzv")
map("n", "N", "Nzzzv")
map("t", "<ESC>", "<C-\\><C-n>")
map("n", ";", "q:")

map("n", "<leader>o", ":update<CR> :source<CR>")
map("n", "<leader>w", ":write<CR>")
map("n", "<leader>W", ":wa<CR>")
map("n", "<leader>q", ":quit<CR>")
map("n", "<leader>ff", vim.lsp.buf.format)
map("n", "<leader>m", ":Man<CR>")
map("n", "<leader>ca", ":lua vim.lsp.buf.code_action()<CR>")
map("n", "<leader>jd", ":lua vim.lsp.buf.definition()<CR>")
map({ "n", "v", "x" }, "<C-s>", [[:s/\V]], { desc = "Enter substitue mode in selection" })

map("n", "<leader>t", ":bel terminal<CR> :resize 10<CR> i")
map('t', '<leader><Esc>', '<C-\\><C-n>', { noremap = true, silent = true }) -- So that ESC works in terminal mode.

vim.pack.add({
    { src = "https://github.com/vague2k/vague.nvim" },
    { src = "https://github.com/stevearc/oil.nvim" },
    { src = "https://github.com/nvim-mini/mini.pick" },
    { src = "https://github.com/neovim/nvim-lspconfig" },
    { src = "https://github.com/windwp/nvim-autopairs" },
    { src = "https://github.com/chomosuke/typst-preview.nvim" },
    { src = "https://github.com/nvim-lua/plenary.nvim" },
    { src = "https://github.com/nvim-neotest/nvim-nio" },
    { src = "https://github.com/ej-shafran/compile-mode.nvim" },
    { src = "https://github.com/mfussenegger/nvim-dap" },
    { src = "https://github.com/rcarriga/nvim-dap-ui",        requires = { "mfussenegger/nvim-dap", "nvim-neotest/nvim-nio" } },
})

vim.cmd("colorscheme vague")

vim.lsp.config("lua_ls", {
    settings = {
        Lua = {
            diagnostics = {
                globals = { 'vim' },
            },
        },
    },
})

vim.api.nvim_create_autocmd('LspAttach', {
    group = vim.api.nvim_create_augroup('my.lsp', {}),
    callback = function(args)
        local client = assert(vim.lsp.get_client_by_id(args.data.client_id))
        --if client:supports_method('textDocument/implementation') then
        -- Create a keymap for vim.lsp.buf.implementation ...
        --end
        -- Enable auto-completion. Note: Use CTRL-Y to select an item. |complete_CTRL-Y|
        -- if client:supports_method('textDocument/completion') then
        -- Optional: trigger autocompletion on EVERY keypress. May be slow!
        local chars = {}; for i = 32, 126 do
            if i ~= 123 and i ~= 125 and i ~= 59 then -- Keys I want this to ignore (TODO: Refactor, unsustainable)
                table.insert(chars, string.char(i))
            end
        end
        client.server_capabilities.completionProvider.triggerCharacters = chars
        vim.lsp.completion.enable(true, client.id, args.buf, { autotrigger = true })
        -- end
        -- Auto-format ("lint") on save.
        -- Usually not needed if server supports "textDocument/willSaveWaitUntil".

        -- if not client:supports_method('textDocument/willSaveWaitUntil')
        --     and client:supports_method('textDocument/formatting') then
        --     vim.api.nvim_create_autocmd('BufWritePre', {
        --         group = vim.api.nvim_create_augroup('my.lsp', { clear = false }),
        --         buffer = args.buf,
        --         callback = function()
        --             vim.lsp.buf.format({ bufnr = args.buf, id = client.id, timeout_ms = 1000 })
        --         end,
        --     })
        -- end
    end,
})
vim.cmd [[set completeopt+=menuone,popup,noinsert]]
-- vim.opt.completeopt = { "menuone", "popup", "noinsert" }
-- vim.cmd("set completeopt+=noselect")

require "mini.pick".setup()
require "oil".setup()
require "nvim-autopairs".setup()

vim.keymap.set("n", "+", "<C-a>", { desc = "Increment under cursor", noremap = true })
vim.keymap.set("n", "-", "<C-x>", { desc = "Decrement under cursor", noremap = true })
vim.keymap.set("n", "<leader>fi", ":Pick files tool='rg'<CR>")
vim.keymap.set("n", "<leader>fg", ":Pick files tool='git'<CR>")

vim.keymap.set("n", "<leader>gl", ":Pick grep_live tool='rg'<CR>")
vim.keymap.set("n", "<leader>glg", ":Pick grep_live tool='git'<CR>")

vim.keymap.set("n", "<leader>h", ":Pick help<CR>")
vim.keymap.set("n", "<leader>e", ":Oil<CR>")

vim.lsp.enable({ "lua_ls", "clangd", "ty", "bashls", "html", "tinymist", "zls", "phpactor", "metals", "jdtls", "lemminx",
    "gleam", "denols", "vue-language-server", "vtsls", "rust_analyzer" })
