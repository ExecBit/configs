vim.g.mapleader = " "
vim.o.number = true
vim.o.termguicolors = true
vim.o.clipboard = "unnamedplus"
vim.o.ignorecase = true
vim.o.smartcase = true
vim.o.scrolloff = 991 -- Keep the cursor centered, as in the previous config.
vim.o.expandtab = true
vim.o.shiftwidth = 4
vim.o.smartindent = true
vim.o.splitright = true
vim.o.splitbelow = true
vim.o.wrap = false
if vim.fn.executable("fish") == 1 then
    vim.o.shell = vim.fn.exepath("fish")
end

vim.opt.list = true
vim.opt.listchars = {
    space = "·",
    tab = ">-",
    trail = "~",
    extends = "#",
    precedes = "#",
    nbsp = "%",
}
