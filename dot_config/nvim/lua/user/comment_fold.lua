--date: 2026-12-18 14:51:52
--author: monapo

--[[

-- level 1
---- level 2
------ level 3

    -- level 4
    ---- level 5
    ------ level 6

        -- level 7
        ---- level 8
        ------ level 9

　コメントレベルの foldexpr です。

　[Indent]* [comment_unit]+ [Space] を見出しとして判定。

　現状はヒアドキュメントやコードブロック内も見出しとして判定されます。

　treesitter とか使えば回避できるかも。

　fold を完璧にコントロールできます。欠点は，うっかりコメントアウトした
コードが見出しになることのみ。

--]]

local M = {}

---@class CommentFoldConfig
---@field unit string            コメント記号の1文字（"-", "#", "/" など）
---@field per_level integer      1レベルあたりの記号の個数（lua の `--` は 2, `#` は 1）
---@field indent_levels? integer インデント1段あたりに加えるレベル数。nil ならインデント付きは見出し扱いしない
---@field merge? boolean         連続コメントを先頭行のレベルに揃える（既定 true）

---@type table<string, CommentFoldConfig>
local hash_style = { unit = "#", per_level = 1, indent_levels = 3 }
local slash_style = { unit = "/", per_level = 2, indent_levels = 3 }

M.configs = {
    lua        = { unit = "-", per_level = 2, indent_levels = 3 },
    python     = hash_style,
    sh         = hash_style,
    zsh        = hash_style,
    bash       = hash_style,
    markdown   = { unit = "#", per_level = 1, merge = false }, -- 連コメ非結合
    c          = slash_style,
    cpp        = slash_style,
    rust       = slash_style,
    javascript = slash_style,
    typescript = slash_style,
}

---@param lnum integer
---@param cfg CommentFoldConfig
---@return integer|nil
local function heading_level(lnum, cfg)
    local line = vim.fn.getline(lnum)
    local pat = "^(%s*)(" .. vim.pesc(cfg.unit) .. "+)%f[%s%z]"
    local indent, marks = line:match(pat)
    if not marks or #marks % cfg.per_level ~= 0 then
        return nil
    end

    local level = math.floor(#marks / cfg.per_level)
    if indent ~= "" then
        if not cfg.indent_levels then
            return nil
        end
        level = level + math.floor(vim.fn.indent(lnum) / vim.fn.shiftwidth()) * cfg.indent_levels
    end
    return level
end

function M.expr()
    local cfg = M.configs[vim.bo.filetype]
    if not cfg then
        return "0"
    end

    local lnum = vim.v.lnum
    local level = heading_level(lnum, cfg)
    if not level then
        return "="
    end

    -- marge or コメント行の連続は，先頭行のレベルを引き継ぐ
    if cfg.merge ~= false and lnum > 1 and heading_level(lnum - 1, cfg) then
        return "="
    end
    return ">" .. level
end

function M.setup()
    vim.api.nvim_create_autocmd("FileType", {
        group = vim.api.nvim_create_augroup("comment_fold", { clear = true }),
        pattern = vim.tbl_keys(M.configs),
        callback = function()
            vim.opt_local.foldmethod = "expr"
            vim.opt_local.foldexpr = "v:lua.require'user.comment_fold'.expr()"
            vim.opt_local.foldlevel = 99
        end,
    })
end

return M

