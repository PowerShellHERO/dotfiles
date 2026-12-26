--[[

require('user.ime2')

:ImeToggleIminsert で 日本語/英語モードを toggle

fcitx5-remote は off の時 1, on の時 2 が返ってくる

--]]

-- init
local zenhan_path = vim.fn.expand('~/.local/bin/spzenhan.exe')

local ime_get, ime_on, ime_off


if vim.fn.executable('fcitx5-remote') == 1 then
    ime_get = 'fcitx5-remote'
    ime_on  = 'fcitx5-remote -o'
    ime_off = 'fcitx5-remote -c'
elseif vim.fn.executable(zenhan_path) == 1 then
    ime_get = nil
    ime_on  = zenhan_path .. ' 1'
    ime_off = zenhan_path .. ' 0'
else
    return {}
end


-- logic
local M = {}


-- insert mode: true なら InsertMode に入るとき，前回の状態を復元する
M.iminsert = true
-- 以前の IME の状態
M.previous_ime_state = '0'

M.toggle_iminsert = function()
    M.iminsert = not M.iminsert
    local state = M.iminsert and 'ON' or 'OFF'
    print('now ime_auto is: ' .. state)
end

-- IME を on に
-- local state = vim.system({zenhan_path, '1'}, { text = true }):wait().stdout
M.ime_on = function()
    local state = vim.fn.system(ime_on)
    return vim.fn.trim(state)
end

-- IME を off に
-- local state = vim.system({zenhan_path, '0'}, { text = true }):wait().stdout
M.ime_off = function()
    local state
    if ime_get then
        state = vim.fn.system(ime_get)
        state = tostring(tonumber(state) - 1)
        vim.fn.system(ime_off)
    else
        state = vim.fn.system(ime_off)
        state = vim.fn.trim(state)
    end
    return state
end

-- 抜けるときは常に off
M.insert_leave = function()
    M.previous_ime_state = M.ime_off()
end

-- autocmd InsertEnter 用
M.insert_enter = function()
    -- Insert に際し，M.iminsert が true なら状態復元
    if M.iminsert and (M.previous_ime_state == '1') then
        M.ime_on()
    else
        M.ime_off()
    end
end

-- setup
M.setup = function()
    -- autocmd グループを作成
    local group = vim.api.nvim_create_augroup('IMEControl', { clear = true })

    -- InsertLeave イベント
    vim.api.nvim_create_autocmd('InsertLeave', {
        group = group,
        callback = M.insert_leave,
    })

    -- CmdlineLeave 検索からの帰還時など
    vim.api.nvim_create_autocmd('CmdlineLeave', {
        group = group,
        callback = M.insert_leave,
    })

    -- Telescope buffer などからの帰還時
    vim.api.nvim_create_autocmd('WinLeave', {
        group = group,
        callback = M.insert_leave,
    })

    -- Telescope buffer などからの帰還時
    vim.api.nvim_create_autocmd('BufLeave', {
        group = group,
        callback = M.insert_leave,
    })

    -- InsertEnter イベント
    vim.api.nvim_create_autocmd('InsertEnter', {
        group = group,
        callback = M.insert_enter,
    })

    -- <F1> で iminsert を toggle
    vim.api.nvim_create_user_command('ImeToggleIminsert', function()
        M.toggle_iminsert()
    end, {})

    -- keybind
    vim.keymap.set('n', '<c-1>', '<cmd>:ImeToggleIminsert<CR>', { silent = true })
end

M.setup()

-- -- debug
-- vim.notify('debug:', vim.log.levels.DEBUG)
-- M.ime_on()
-- vim.notify(M.previous_ime_state, vim.log.levels.DEBUG)
-- M.insert_leave()
-- vim.notify(M.previous_ime_state, vim.log.levels.DEBUG)
-- M.insert_enter()
-- vim.notify(M.previous_ime_state, vim.log.levels.DEBUG)
--
-- Shoul be: 0, 1, 1

return {}
-- end
