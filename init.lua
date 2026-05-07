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
vim.o.wrap = true
vim.o.wrapmargin = 20
vim.o.undofile = true
vim.o.undodir = os.getenv("HOME") .. "/.cache/nvim/undodir"
vim.o.list = true
--vim.o.listchars = "tabs:> "
vim.o.path = "**"
vim.o.virtualedit = "block"

local map = vim.keymap.set

map("n", "<leader>o", ":update<CR> :source<CR>")
map("n", "<leader>w", ":write<CR>")
map("n", "<leader>W", ":wa<CR>")
map("n", "<leader>q", ":quit<CR>")
map("n", "<leader>ff", vim.lsp.buf.format)
map("n", "<leader>m", ":Man<CR>")
map("n", "<leader>ca", ":lua vim.lsp.buf.code_action()<CR>")
-- map("n", "<leader>jd", ":lua vim.lsp.buf.definition()<CR>")

vim.pack.add({
    { src = "https://github.com/stevearc/oil.nvim" },
    { src = "https://github.com/nvim-mini/mini.pick" },
    { src = "https://github.com/windwp/nvim-autopairs" },
    { src = "https://github.com/irogue117/templeos.nvim" },
})

vim.cmd("colorscheme templeos")

require "mini.pick".setup()
require "oil".setup()
require "nvim-autopairs".setup()

vim.keymap.set("n", "+", "<C-a>", { desc = "Increment under cursor", noremap = true })
vim.keymap.set("n", "-", "<C-x>", { desc = "Decrement under cursor", noremap = true })
-- vim.keymap.set("n", "<leader>fi", ":Pick files tool='rg'<CR>")
-- vim.keymap.set("n", "<leader>fg", ":Pick files tool='git'<CR>")

-- vim.keymap.set("n", "<leader>gl", ":Pick grep_live tool='rg'<CR>")
-- vim.keymap.set("n", "<leader>glg", ":Pick grep_live tool='git'<CR>")

vim.keymap.set("n", "<leader>h", ":Pick help<CR>")
vim.keymap.set("n", "<leader>e", ":Oil<CR>")

-- CTAGS

vim.opt.tags:append(vim.fn.expand("~/systags")) -- tags for system libraries.

vim.pack.add({
  "https://github.com/hrsh7th/nvim-cmp",
  "https://github.com/quangnguyen30192/cmp-nvim-tags", -- Tags source for nvim-cmp
  "https://github.com/ibhagwan/fzf-lua",
  "https://github.com/nvim-treesitter/nvim-treesitter"
})

-- Triggers vim.treesitter.start smartly on whatever buffer I open.
-- Use nvim-treesitter to install parsers.
vim.api.nvim_create_autocmd({"BufRead", "BufNewFile"}, {
  pattern = { "*.c", "*.h", "*.cpp", "*.hpp" },
  callback = function(args) 
    local bufnr = args.buf

    local ext = vim.fn.expand("#" .. bufnr .. ":e") -- Get file extension of the buffer.
    if (ext == "c" or ext == "h") then vim.treesitter.start(bufnr, "c")
    elseif (ext == "cpp" or ext == "hpp") then vim.treesitter.start(bufnr, "cpp")
    -- More to come.
    end
  end,
})

vim.opt.tags = ".tags,tags;" -- Search for tags in tags or .tags.
vim.opt.complete:append("t")  -- Add tags to complete list.

-- Tag based automcomplete.
local cmp = require("cmp")
cmp.setup({
  mapping = cmp.mapping.preset.insert({
    ["<C-Space>"] = cmp.mapping.complete(),
    ["<CR>"] = cmp.mapping.confirm({ select = true }),
    ["<Tab>"] = function(fallback)
        if cmp.visible() then
          cmp.select_next_item()
        else
          fallback()
        end
      end,
    ["<Tab>"] = function(fallback)
        if cmp.visible() then
          cmp.select_prev_item()
        else
          fallback()
        end
      end
  }),
  sources = {
    { name = "tags", keyword_length = 1, priority = 100 }, -- Priority for ctags results
    { name = "buffer" },               -- Fallback to current file words
  }
})

vim.keymap.set("n", "<leader>rt", function()
  vim.cmd("!uctags -R -f .tags .")
end, { desc = "Rebuild tags" })

-- Direct jump to tag under cursor
vim.keymap.set("n", "<leader>jd", function()
  local word = vim.fn.expand("<cword>")
  if word ~= "" then
    vim.cmd("tag " .. word)
  else
    print("No word under cursor")
  end
end, { desc = "Jump to tag under cursor" })

-- Show list of tags matching word under cursor.
vim.keymap.set("n", "<leader>gt", ":tselect <C-r><C-w><CR>", { desc = "Select from matching tags" })

local fzf = require("fzf-lua")

vim.keymap.set("n", "<leader>st", fzf.tags, { desc = "Search Project Tags" })

vim.keymap.set("n", "<leader>sw", fzf.tagstack, { desc = "Search Word in Tags" })

vim.keymap.set("n", "<leader>sf", fzf.files, { desc = "Search Files" })

vim.api.nvim_buf_set_option(0, "omnifunc", "v:lua.vim.tagfunc")

-- Jump to tag
vim.keymap.set("n", "<leader>tj", "<C-]>", { desc = "Tag Jump" })

-- Jump back
vim.keymap.set("n", "<leader>tb", "<C-t>", { desc = "Tag Back" })

-- Tag selection list
vim.keymap.set("n", "<leader>tl", "g<C-]>", { desc = "Tag List" })

-- CTAGS
