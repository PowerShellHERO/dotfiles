-- config.scratch

--[[

    ----------------------
   --                  --
  --   nvim ubuntu    --
 --                  --
----------------------

-- netrw
    -- d, new dir
    -- %, new file

--]]

function pp(v)  -- pretty print table (GLOBAL)
    print(vim.inspect(v))
end

require('config.options')
require('config.keymaps')
require('config.scratch')
require('config.lazy')

-- users
require('config.wsl')
require('user.file_navigation').setup()
require('user.timestamp')
require('user.google')
require('user.cabbr_expansion')
require('user.comment_fold').setup()
require('user.ai_post')

-- abbreviations {{{

local cmd_aliases = {
    s=[[s///g<Left><Left><Left>]],
    meta   = 'Meta',
    memo   = 'Memo',
    ask    = 'Ask',
    send   = 'Send',
    add    = '!chezmoi add %',
    ya     = '%y',
    grep   = 'Telescope live_grep<CR>',
    nof    = 'Telescope oldfiles<CR>',
    cdp    = 'cd %:p:h',
    remove = 'Remove',
    google = 'Google',
    q      = 'Q',
    QW     = 'q!',
    perd   = ':%d',
}

local search_aliases = {
    t = 'TODO',
    f = [[function\|def\>]],
    h = '^## ',
}

-- set
_G.set_cmd_alias(cmd_aliases)
_G.set_search_alias(search_aliases)

-- }}}

