-- author: monapo
-- date: 2026-12-21 10:16:01

-- Usage:
--[[

前提:
-   directory (root, mail, post) を操作する以下の script がある
-   ai からの回答が同じ場所に同じファイル名で届く:
    -   post dir にある file をプロンプトとして読む
    -   その file に回答を書き，
    -   mail dir に move する

使い方:
-   :Ask
    -   prompt buffer が開きます。
    -   current buffer には mail へのリンク (後述) が挿入されます
-   :Send
    -   バッファを保存します (ファイルを確実につくる)
    -   prompt file を post に move します

　挿入される Link の例 (see_also :/-- 回答へのリンク)

```python
# TODO: <cat>
# AI: [回答を見る](<root>/mail/%Y%m%d_%H%M%S.md)
```

```markdown
TODO: <cat>
AI: [回答を見る](<root>/mailbox/%Y%m%d_%H%M%S.md)
```

--]]

-- init
local root = vim.fs.joinpath(
    vim.fn.expand("~"), "tes", "ai"
)

local mail = vim.fs.joinpath(root, "mail")
local post = vim.fs.joinpath(root, "post")

vim.fn.mkdir(mail, "p")
vim.fn.mkdir(post, "p")


-- buffer のコメント接頭辞を取得
local function get_comment_prefix(buf)
    if vim.bo[buf].filetype == "markdown" then
        return ""
    end

    local cs = vim.bo[buf].commentstring

    if cs == "" or not cs:find("%%s") then
        return ""
    end

    return cs:gsub("%%s", "")
end

-- file path for prompt
local function get_mail_path()
    local filename = os.date("%Y%m%d_%H%M%S") .. ".md"

    local mail_path = vim.fs.joinpath(mail, filename)
    local post_path = vim.fs.joinpath(post, filename)

    -- ファイル名の重複確認
    if vim.fn.filereadable(mail_path) == 1
        or vim.fn.filereadable(post_path) == 1 then
        vim.notify("AI: filename already exists", vim.log.levels.ERROR)
        return nil
    end

    return mail_path
end

-- insert link
local function insert_link(buf, lines)
    -- 現在のカーソル行の次に挿入
    local row = vim.api.nvim_win_get_cursor(0)[1]
    vim.api.nvim_buf_set_lines(buf, row, row, false, lines)
    -- 整形 (vjj=) して，カーソルをいい感じに移動 (j^)
    vim.cmd('normal! vjj=j^')
end

-- ASK: open buffer for prompt
local function edit_ask(mail_path)
    local buf = vim.api.nvim_get_current_buf()

    -- 回答へのリンク
    local cs = get_comment_prefix(buf)
    local lines = {
        cs .. "TODO: <cat>",
        cs .. "AI: [回答を見る](" .. mail_path .. ")",
    }

    -- lines を buffer に挿入
    insert_link(buf, lines)

    -- プロンプトを開く
    vim.cmd.edit(vim.fn.fnameescape(mail_path))
    -- TODO: <cat>
    -- AI: [回答を見る](/home/quiet/tes/ai/mail/20261221_113911.md)
end


-- Send: プロンプトを post に移動

---- 例外リスト:
-- *   保存できない
-- *   mail dir にない
-- *   移動できない場合
local function send_ask()
    local buf = vim.api.nvim_get_current_buf()

    -- 1. buffer を保存する
    local ok, err = pcall(function()
        vim.api.nvim_buf_call(buf, function()
            vim.cmd.write()
        end)
    end)

    if not ok then
        vim.notify("AI: save failed\n" .. err, vim.log.levels.ERROR)
        return
    end

    -- init

    ---- filepath を取得
    local path = vim.api.nvim_buf_get_name(buf)
    path = vim.fs.normalize(path)
    local filename = vim.fs.basename(path)

    ---- 移動先の path を取得
    local post_path = vim.fs.joinpath(post, filename)

    -- 2. buffer の file が mail dir 直下にあるか確認
    if vim.fs.dirname(path) ~= vim.fs.normalize(mail) then
        vim.notify("AI: file is not in mail directory", vim.log.levels.ERROR)
        return
    end

    -- 3. 移動先の重複確認
    if vim.uv.fs_lstat(post_path) then
        vim.notify("AI: destination already exists", vim.log.levels.ERROR)
        return
    end

    -- 4. 移動
    local ok, err = vim.uv.fs_rename(path, post_path)

    ---- さすがに移動で失敗しないと思うけど。
    if not ok then
        vim.notify("AI: move failed\n" .. err, vim.log.levels.ERROR)
        return
    end

    -- 5. buffer の更新
    vim.api.nvim_buf_set_name(buf, post_path)
    vim.bo[buf].modifiable = false
    vim.bo[buf].readonly = true

    vim.notify("AI: posted " .. filename)
end


-- User commands ASK
vim.api.nvim_create_user_command("Ask", function()
    local mail_path = get_mail_path()
    if mail_path then
        edit_ask(mail_path)
    end
end, {})

-- User commands Send
vim.api.nvim_create_user_command("Send", function()
    send_ask()
end, {})

