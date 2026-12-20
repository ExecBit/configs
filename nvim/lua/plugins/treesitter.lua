local ts = vim.treesitter
local map = vim.keymap.set

require("nvim-treesitter-textobjects").setup({
    select = {
        lookahead = true,
        selection_modes = {
            ["@conditional.outer"] = "V",
            ["@loop.outer"] = "V",
            ["@class.outer"] = "<c-v>",
        },
    },
})

-- Keep parser downloads out of startup. Use Arch's bundled parsers when present.
vim.api.nvim_create_user_command("TSInstallConfigured", function()
    if vim.fn.executable("tree-sitter") == 0 then
        vim.notify("Installing parsers requires tree-sitter-cli", vim.log.levels.ERROR)
        return
    end
    local languages = {
        "bash", "c", "cpp", "go", "gomod", "gosum", "gowork", "html", "javascript",
        "json", "lua", "luadoc", "luap", "markdown", "markdown_inline", "python",
        "query", "regex", "robot", "rust", "toml", "vim", "vimdoc", "yaml",
    }
    local missing = vim.tbl_filter(function(lang)
        return not ts.language.add(lang)
    end, languages)
    if #missing > 0 then
        require("nvim-treesitter").install(missing, { summary = true })
    end
end, { desc = "Install missing parsers for configured languages" })

local function textobjects(buf)
    local select = require("nvim-treesitter-textobjects.select")
    local move = require("nvim-treesitter-textobjects.move")
    local swap = require("nvim-treesitter-textobjects.swap")

    for key, name in pairs({ f = "function", c = "class", i = "conditional", l = "loop", p = "parameter" }) do
        map({ "x", "o" }, "a" .. key, function()
            select.select_textobject("@" .. name .. ".outer")
        end, { buffer = buf, desc = "Around " .. name })
        map({ "x", "o" }, "i" .. key, function()
            select.select_textobject("@" .. name .. ".inner")
        end, { buffer = buf, desc = "Inside " .. name })
    end

    for key, query in pairs({ f = "@function.outer", c = "@class.outer", p = "@parameter.inner" }) do
        map({ "n", "x", "o" }, "]" .. key, function()
            move.goto_next_start(query, "textobjects")
        end, { buffer = buf, desc = "Next " .. query })
        map({ "n", "x", "o" }, "[" .. key, function()
            move.goto_previous_start(query, "textobjects")
        end, { buffer = buf, desc = "Previous " .. query })
    end

    map("n", "<leader>a", function()
        swap.swap_next("@parameter.inner")
    end, { buffer = buf, desc = "Swap with next parameter" })
    map("n", "<leader>A", function()
        swap.swap_previous("@parameter.inner")
    end, { buffer = buf, desc = "Swap with previous parameter" })
end

vim.api.nvim_create_autocmd("FileType", {
    callback = function(ev)
        if vim.bo[ev.buf].buftype ~= "" or ev.match == "bigfile" then
            return
        end
        local lang = ts.language.get_lang(ev.match)
        if not lang or not ts.language.add(lang) then
            return
        end
        if ts.query.get(lang, "highlights") then
            ts.start(ev.buf, lang)
        end
        if ts.query.get(lang, "indents") then
            vim.bo[ev.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
        end
        map("n", "<leader>vv", function()
            ts.select("parent")
        end, { buffer = ev.buf, desc = "Select syntax node" })
        map("x", "+", function()
            ts.select("parent", vim.v.count1)
        end, { buffer = ev.buf, desc = "Expand selection" })
        map("x", "_", function()
            ts.select("child", vim.v.count1)
        end, { buffer = ev.buf, desc = "Shrink selection" })
        if ts.query.get(lang, "textobjects") then
            textobjects(ev.buf)
        end
    end,
})
