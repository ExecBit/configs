vim.keymap.set("n", "]b", "gt", { desc = "Next tab" })
vim.keymap.set("n", "[b", "gT", { desc = "Previous tab" })
vim.keymap.set("t", "<C-[>", "<C-\\><C-n>", { desc = "Terminal normal mode" })

vim.keymap.set({ "n", "v" }, "<leader>F", vim.lsp.buf.format, { desc = "Format Code" })
vim.keymap.set("n", "crn", vim.lsp.buf.rename, { desc = "Lsp reference rename" })

vim.keymap.set("n", "<leader>ca", vim.lsp.buf.code_action, { desc = "Code action" })

vim.api.nvim_create_user_command("GrepCurrent", function(opts)
    local items = {}
    for i, line in ipairs(vim.api.nvim_buf_get_lines(0, 0, -1, false)) do
        local ok, match = pcall(string.find, line, opts.args)
        if not ok then
            vim.notify(match, vim.log.levels.ERROR)
            return
        end
        if match then
            items[#items + 1] = { text = ("[%d] %s"):format(i, line), valid = true }
        end
    end
    if #items == 0 then
        vim.notify("No matches found for: " .. opts.args)
        return
    end
    vim.fn.setqflist({}, "r", { items = items, title = "Matches: " .. opts.args })
    vim.cmd("copen | only")
end, { nargs = 1, desc = "Show only lines matching a Lua pattern" })
