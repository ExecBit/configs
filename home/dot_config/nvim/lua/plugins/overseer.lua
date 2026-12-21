local overseer = require("overseer")
overseer.setup({
    dap = false,
    task_list = {
        keymaps = {
            ["<C-h>"] = false,
            ["<C-j>"] = false,
            ["<C-k>"] = false,
            ["<C-l>"] = false,
        },
    },
    form = { win_opts = { winblend = 0 } },
    task_win = { win_opts = { winblend = 0 } },
})

local map = vim.keymap.set
map("n", "<leader>ow", "<cmd>OverseerToggle<cr>", { desc = "Task list" })
map("n", "<leader>oo", "<cmd>OverseerRun<cr>", { desc = "Run task" })
map("n", "<leader>oi", "<cmd>checkhealth overseer<cr>", { desc = "Overseer health" })
map("n", "<leader>ot", "<cmd>OverseerTaskAction<cr>", { desc = "Task action" })
map("n", "<leader>oc", overseer.clear_task_cache, { desc = "Clear task cache" })
map("n", "<leader>oq", function()
    local task = overseer.list_tasks()[1]
    if task then
        overseer.run_action(task)
    else
        vim.notify("No recent tasks")
    end
end, { desc = "Action on recent task" })
