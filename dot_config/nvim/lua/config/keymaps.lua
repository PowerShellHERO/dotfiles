-- Linux

local keymap = vim.keymap.set
local opts = { noremap = true, silent = true }

-- Leader Key
vim.g.mapleader = ' '

vim.keymap.set('n', '<Leader>cd', function()
    local current_file = vim.fn.expand('%:t')

    vim.cmd([[
    :Oil
    set hlsearch
    ]])
    vim.fn.setreg('/', current_file)
end, { desc = 'Oil' })

-- EDIT VIMRC
keymap('n', '<Space>o', '<cmd>edit $MYVIMRC<CR>', opts)
-- :sou で十分な気がしてきた
vim.api.nvim_create_autocmd('FileType', {
    pattern = { 'lua', 'vim' },
    callback = function()
        keymap('n', '<Space>e', '<cmd>sou<CR>', { buffer = true, noremap = true, silent = true })
    end,
})

vim.api.nvim_create_autocmd('FileType', {
    pattern = { 'lua', 'vim' },
    callback = function()
        keymap('v', '<Space>e', "<ESC>:'<,'>lua<CR>", { buffer = true, noremap = true, silent = true })
    end,
})

-- <Leader>8 "#+TITLE: " を挿入
-- vim.keymap.set('n', '<Leader>8', 'gg}i#+TITLE: <ESC>', { noremap = true })

-- <Leader>9: 現在の日時を挿入（形式: %Y-%m-%d %H:%M:%S）
vim.keymap.set('n', '<Leader>9', function()
    local datetime = os.date('%Y-%m-%d %H:%M:%S')
    vim.api.nvim_put({ '### ' .. datetime }, 'c', true, true)
end, { noremap = true })

vim.keymap.set('i', '<C-Space>', ' ', { noremap = true })

-- SAVE, CLOSE
keymap('n', '<Leader>w', '<cmd>w<CR>', opts)
keymap('n', '<Leader>q', '<cmd>bdel<CR>', opts)

-- -- COMPLETE
-- keymap('c', '<C-j>', '<C-n>', opts)

-- UNDO, REDO
keymap('n', '<C-u>', 'u', opts)
keymap('v', '<C-u>', '<ESC>:undo<CR>', opts)

-- ESC, INSERT
-- keymap({ 'i', 'c' }, '<C-o>', '<Esc>', opts)
keymap('v', '<C-o>', '<Esc>', opts)
keymap('i', '<C-c>', '<C-o>', opts)
-- keymap('n', 'o', 'o<Esc>o', opts)
keymap('n', '<C-h>', 'I', opts)

keymap('n', '<Esc><Esc>', '<cmd>nohlsearch<CR>')

-- SWITCH BUFFER
-- [TODO] gt を gf, gf を gt にして
-- buffer next / prev を -, = 手になじませる
-- keymap('n', 'gt', '<cmd>bnext<CR>', opts)
keymap('n', '-', '<cmd>bnext<CR>', opts)
keymap('n', '=', '<cmd>bprevious<CR>', opts)

-- EOF
-- -- Set the previous context mark
-- -- G, zt がいいか zz がいいかは検討中。
keymap('n', '<C-o>', "m'Gzt", opts)

keymap('n', '<C-c>', '<C-o>', opts)

-- ZZs
keymap('n', '<C-n>', 'nzz', opts)
keymap('n', '<C-k>', 'Nzz', opts)
keymap('n', '*', '*zz', opts)
keymap('n', '#', '#zz', opts)

-- FOLD
keymap('n', 'zm', 'za', opts)
keymap('n', 'zn', 'zj', opts)
keymap('n', 'zu', 'zx', opts)
keymap('n', 'zr', 'zX', opts)

-- OTHER
keymap('i', '<C-v>', '<Esc>v', opts)
-- keymap('n', 'vat', 'va<', opts) -- cat に置き換え予定
-- keymap('n', 'vit', 'vi<', opts)
keymap('n', '<C-z>', function()
    vim.cmd('edit!')
    vim.cmd('normal! zz')
end, opts)
keymap('n', 'A', ':%y<CR>', opts)
-- keymap('i', '<C-t>', '<Esc>ea', opts) -- used Tmux Leader Key
keymap('n', '<C-e>', 'xhep', opts)

-- local function move_to(chars)
--     local chars = '[' .. chars .. ']'
--     vim.fn.search(chars, 'W', vim.fn.line('.'))
-- 
--     local col = vim.api.nvim_win_get_cursor(0)[2] -- 0-indexedの列番号
--     local char = vim.api.nvim_get_current_line():sub(col + 1, col + 1)
--     if string.find(chars, char) then
--         vim.cmd('normal! l')
--     end
-- end
-- d, d.
local function move_to(chars)
    local pat = '[' .. chars .. ']'
    local line = vim.fn.line('.')

    -- まず現在行を探す
    local found = vim.fn.search(pat, 'W', line) ~= 0

    -- なければ次の行の先頭から探す(次の行になければカーソルは元のまま)
    if not found and line < vim.fn.line('$') then
        local save = vim.fn.getpos('.')
        vim.fn.cursor(line + 1, 1)
        -- 'c' で行頭の文字もマッチ対象にする
        found = vim.fn.search(pat, 'cW', line + 1) ~= 0
        if not found then
            vim.fn.setpos('.', save)
        end
    end

    -- 句読点自体を範囲に含めるため1文字進める
    if found then
        vim.cmd('normal! l')
    end
end

vim.keymap.set('o', '.', function()
    move_to('.。?？!！')
end, { desc = 'move to ./。' })

vim.keymap.set('o', ',', function()
    move_to(',.，、。?？!！')
end, { desc = 'move to ,/./，/。/、' })

vim.keymap.set('n', 'f.', function()
    move_to('.。?？!！')
end)

vim.keymap.set('n', 'f,', function()
    move_to(',，')
end)


-- [TODO]
-- cnore <C-w> 以外は移行できるかと思ったけど
-- そもそも <C-w> は default で backword delete だった
-- 完全に lua に移行できると思う。
vim.cmd([[
" KILL {

" noremap! <C-d> <C-h>

" }
" MOVE: UP, DOWN {

nnoremap k gk
nnoremap n gj

" noremap! == inore + cnore
" noremap! <C-k> <UP>
" noremap! <C-n> <DOWN>

" inoremap <C-k> <UP>
" inoremap <C-n> <DOWN>

inoremap <C-j> <C-n>
"" window command
" nnoremap <c-w>n <c-w>j

noremap u {zz
noremap e }zz

" }
" MOVE: LEFT, RIGHT {

" noremap! <C-l> <RIGHT>
" noremap! <C-h> <LEFT>
" noremap! <C-e> <End>
inoremap <C-l> <RIGHT>
inoremap <C-h> <LEFT>
" inoremap <C-e> <End>

inoremap <C-u> <ESC>^i
" cnoremap <C-u> <HOME>
map L $
map H ^
nnoremap <C-l> A
vnoremap <C-h> I
""" 矩形選択に対応
vnoremap <C-l> $A

inoremap <C-b> <C-o>b
inoremap <C-f> <C-o>w

" （最後の保存か）バッファが開かれた時の状態に戻す。undo 可能
" nnoremap <C-z> :e!<CR>

" USABILITY (なんか挙動がおかしいので，vim.cmd で設定)
nnoremap ; :

"" }
]])
-- -- MOVE: UP, DOWN
vim.keymap.set('x', 'n', 'j')
vim.keymap.set('x', 'j', 'n')

-- Move lines up/down
keymap('n', '<A-n>', ':m .+1<CR>==', { desc = 'Move line down' })
keymap('n', '<A-k>', ':m .-2<CR>==', { desc = 'Move line up' })
keymap('v', 'N', ":m '>+1<CR>gv=gv", { desc = 'Move Selection down' })
keymap('v', 'K', ":m '<-2<CR>gv=gv", { desc = 'Move Selection up' })

keymap('n', '<', 'V<gv')
keymap('n', '>', 'V>gv')

-- Better indenting in visual mode
keymap('v', '<', '<gv', { desc = 'Indent left and reselect' })
keymap('v', '>', '>gv', { desc = 'Indent right and reselect' })

keymap('n', '<Leader>m', function()
    print('a')
end, { desc = 'ii' })

-- copy
keymap('v', 'p', 'P', opts)

-- test
keymap('v', 'gp', 'gq', opts)
keymap('n', 'go', function()
    -- 'go', 'gO' だとダメぽ
    vim.cmd('normal gO')
end, opts) -- show outline

-- motion, operator
-- n <-> j
vim.keymap.set("o", "n", "j")
vim.keymap.set("o", "j", "n")
-- (cia), (argument) caa は小指が辛いけど，ほぼ使わない
vim.keymap.set({"o", "x"}, "ia", "i(")
vim.keymap.set({"o", "x"}, "aa", "a(")

-- select placeholder <cat>
vim.keymap.set("n", "<Leader>i", function()
    -- 現在地を記録
    local pos_bk = vim.api.nvim_win_get_cursor(0)
    -- Jumplist に記録し 5文字戻る (行をまたいでは戻らない)
    vim.cmd([[
        normal m'
        normal 4h
    ]])

    local pos = vim.fn.search("<cat>", "cw")
    if pos == 0 then
        vim.api.nvim_win_set_cursor(0, pos_bk)
        return
    end

    vim.cmd("normal! v4l")
end, { desc = "Select placeholder" })


-- cmd mode
-- 徐々に vim.cmd から以降予定

local function cmdline_move(key)
    return function()
        if vim.fn.wildmenumode() == 1 then
            return '<C-e>' .. key
        end
        return key
    end
end

keymap('c', '<C-h>', cmdline_move('<Left>'),  { expr = true })
keymap('c', '<C-l>', cmdline_move('<Right>'), { expr = true })
keymap('c', '<C-n>', cmdline_move('<Down>'),  { expr = true })
keymap('c', '<C-k>', cmdline_move('<Up>'),    { expr = true })
keymap('c', '<C-j>', '<Right>') -- C-j / C-p で補完候補選択
keymap({'i', 'c'}, '<C-o>', '<Esc>'  ) -- 'c' では <C-c> 相当にしたい
keymap({'i', 'c'}, '<C-d>', '<BS>'   )
keymap({'i', 'c'}, '<C-e>', '<END>'  )
keymap('c', '<C-u>', '<HOME>' )

local function cmdline_copy()
    vim.fn.setreg('+', vim.fn.getcmdline())
    return '<C-c>'
end

vim.keymap.set('c', '<C-a>', cmdline_copy, { expr = true })


-- INSERT
keymap('i', '<C-n>', '<Down>' )
keymap('i', '<C-k>', '<Up>'   )

-- :q, server なら detach
vim.api.nvim_create_user_command("Q", function()
    if vim.g.nvim_server_role then
        vim.cmd("detach")
    else
        vim.cmd("quit")
    end
end, {})

-- Memo
vim.api.nvim_create_user_command("Memo", function()
    vim.cmd.edit("~/zetnote/SCRATCH.md")
end, {})

