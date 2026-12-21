vim.opt.completeopt = { "menu", "menuone", "noselect", "popup", "fuzzy" }
vim.o.autocompletedelay = 100

vim.api.nvim_create_autocmd("FileType", {
    callback = function(ev)
        local buf = vim.bo[ev.buf]
        if buf.buftype == "" and ev.match ~= "bigfile" and ev.match ~= "oil" then
            buf.complete = ".,w,b"
            buf.autocomplete = true
        end
    end,
})

vim.api.nvim_create_autocmd("LspAttach", {
    callback = function(ev)
        local client = vim.lsp.get_client_by_id(ev.data.client_id)
        if client and client:supports_method("textDocument/completion", ev.buf) then
            vim.lsp.completion.enable(true, client.id, ev.buf, { autotrigger = true })
            vim.bo[ev.buf].complete = "o,.,w,b"
        end
    end,
})

vim.keymap.set("i", "<C-Space>", function()
    return vim.bo.omnifunc ~= "" and "<C-x><C-o>" or "<C-n>"
end, { expr = true, desc = "Request completion" })
vim.keymap.set("i", "<CR>", function()
    if vim.fn.pumvisible() == 1 and vim.fn.complete_info({ "selected" }).selected >= 0 then
        return "<C-y>"
    end
    return "<CR>"
end, { expr = true, desc = "Accept selected completion or insert newline" })
vim.keymap.set("i", "<C-y>", function()
    if vim.fn.pumvisible() == 1 and vim.fn.complete_info({ "selected" }).selected == -1 then
        return "<C-n><C-y>"
    end
    return "<C-y>"
end, { expr = true, desc = "Accept completion" })
