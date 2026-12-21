vim.o.statusline = table.concat({
    " %{mode()}",
    " %{get(b:, 'gitsigns_head', '')}",
    " %{get(b:, 'gitsigns_status', '')}",
    " %{%v:lua.vim.diagnostic.status()%}",
    " %<%f %m%r",
    "%=",
    "%{&fileencoding != '' ? &fileencoding : &encoding}  %{&fileformat}  %y",
    "  %p%%  %l:%c ",
})
