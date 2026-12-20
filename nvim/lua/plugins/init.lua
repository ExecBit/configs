-- Oil owns directory buffers. Snacks Explorer is available on <leader>e.
vim.g.loaded_nvim_dir_plugin = 1

vim.pack.add({
    "https://github.com/willothy/flatten.nvim.git",
    { src = "https://github.com/catppuccin/nvim.git", name = "catppuccin" },
    "https://github.com/nvim-mini/mini.icons.git",
    "https://github.com/stevearc/oil.nvim.git",
    "https://github.com/folke/snacks.nvim.git",
    "https://github.com/folke/which-key.nvim.git",
    "https://github.com/lewis6991/gitsigns.nvim.git",
    "https://github.com/mason-org/mason.nvim.git",
    "https://github.com/folke/lazydev.nvim.git",
    "https://github.com/nvim-treesitter/nvim-treesitter.git",
    "https://github.com/nvim-treesitter/nvim-treesitter-textobjects.git",
    "https://github.com/nvim-treesitter/nvim-treesitter-context.git",
    "https://github.com/stevearc/overseer.nvim.git",
}, { confirm = false })

require("flatten").setup()
vim.cmd.colorscheme("catppuccin-macchiato")
require("mini.icons").setup()
require("oil").setup()
require("plugins.snacks")
require("plugins.treesitter")
require("plugins.overseer")

-- Set PATH before vim.lsp.enable(). Registry updates are explicit via :MasonUpdate.
require("mason").setup()
require("lazydev").setup({
    integrations = { cmp = false },
    library = { { path = "${3rd}/luv/library", words = { "vim%.uv" } } },
})

vim.keymap.set("n", "<leader>?", function()
    require("which-key").show({ global = false })
end, { desc = "Buffer Local Keymaps" })
