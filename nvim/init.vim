lua <<EOF
vim.g.loaded_netrw = 1
vim.g.loaded_netrwPlugin = 1
EOF

set number
set hlsearch
set clipboard+=unnamedplus
set splitright
set splitbelow
set cursorline
set list
set lcs=tab:»»,trail:·,lead:·,nbsp:␣
set timeoutlen=1500
let mapleader=","

tnoremap <Esc> <C-\><C-n>

lua <<EOF
vim.api.nvim_create_autocmd('PackChanged', {
  callback = function(ev)
    local name, kind = ev.data.spec.name, ev.data.kind
    if name == 'nvim-treesitter' and (kind == 'install' or kind == 'update') then
      if not ev.data.active then vim.cmd.packadd('nvim-treesitter') end
      vim.cmd('TSUpdate')
    end
  end,
})

local gh = function(repo) return 'https://github.com/' .. repo end

vim.pack.add({
  gh('navarasu/onedark.nvim'),
  gh('nvim-lua/plenary.nvim'),
  { src = gh('nvim-telescope/telescope.nvim'), version = 'v0.2.1' },
  gh('nvim-telescope/telescope-file-browser.nvim'),
  { src = gh('nvim-treesitter/nvim-treesitter'), version = 'master' },
  gh('nvim-tree/nvim-web-devicons'),
  gh('nvim-tree/nvim-tree.lua'),
  gh('lewis6991/gitsigns.nvim'),
  gh('romgrk/barbar.nvim'),
  gh('mhinz/vim-startify'),
  { src = gh('akinsho/toggleterm.nvim'), version = vim.version.range('*') },
  gh('lukas-reineke/indent-blankline.nvim'),
  gh('AckslD/nvim-neoclip.lua'),
  gh('hrsh7th/cmp-nvim-lsp'),
  gh('hrsh7th/cmp-buffer'),
  gh('hrsh7th/cmp-path'),
  gh('hrsh7th/cmp-cmdline'),
  gh('petertriho/cmp-git'),
  gh('hrsh7th/cmp-vsnip'),
  gh('hrsh7th/nvim-cmp'),
  gh('hrsh7th/vim-vsnip'),
  gh('neovim/nvim-lspconfig'),
  gh('sbdchd/neoformat'),
  gh('cohama/lexima.vim'),
})
EOF

colorscheme onedark

lua <<EOF
require('telescope').setup{extensions = {file_browser = {theme = 'ivy'}}}
require('telescope').load_extension 'file_browser'
local tb = require('telescope.builtin')
vim.keymap.set('n', '<leader>ff', tb.find_files, {desc = 'Telescope find files'})
vim.keymap.set('n', '<leader>fg', tb.live_grep,  {desc = 'Telescope live grep'})
vim.keymap.set('n', '<leader>fb', tb.buffers,    {desc = 'Telescope buffers'})
vim.keymap.set('n', '<leader>fh', tb.help_tags,  {desc = 'Telescope help tags'})
vim.keymap.set('n', '<leader>fe', '<cmd>Telescope file_browser<cr>', {desc = 'Telescope file browser'})
require('toggleterm').setup{
  open_mapping = [[<leader>t]],
  insert_mappings = false,
  terminal_mappings = false,
}
require('gitsigns').setup()
require('nvim-treesitter.configs').setup{
  highlight = {enable = true},
}
require('cmp_git').setup()
require('nvim-tree').setup({
  hijack_cursor = true,
  filters = {
    dotfiles = false,
  },
  renderer = {
    highlight_opened_files = "icon",
  },
})
vim.api.nvim_set_keymap("n", "<leader>e", ":NvimTreeToggle<cr>", {silent = true, noremap = true})
require('barbar').setup{sidebar_filetypes = {NvimTree = true}}
require('ibl').setup()
require('neoclip').setup()
EOF

lua <<EOF
  local cmp = require'cmp'

  cmp.setup({
    preselect = cmp.PreselectMode.None,
    completion = {
      completeopt = "menu,menuone,noselect"
    },
    snippet = {
      expand = function(args)
        vim.fn["vsnip#anonymous"](args.body) -- For `vsnip` users.
      end,
    },
    window = {
      -- completion = cmp.config.window.bordered(),
      -- documentation = cmp.config.window.bordered(),
    },
    mapping = cmp.mapping.preset.insert({
      ['<C-b>'] = cmp.mapping.scroll_docs(-4),
      ['<C-f>'] = cmp.mapping.scroll_docs(4),
      ['<C-Space>'] = cmp.mapping.complete(),
      ['<C-e>'] = cmp.mapping.abort(),
      ['<CR>'] = cmp.mapping.confirm({ select = false }),
    }),
    sources = cmp.config.sources({
      { name = 'nvim_lsp' },
      { name = 'vsnip' }, -- For vsnip users.
    }, {
      { name = 'buffer' },
    })
  })

  cmp.setup.filetype('gitcommit', {
    sources = cmp.config.sources({
      { name = 'git' }, 
    }, {
      { name = 'buffer' },
    })
  })

  cmp.setup.cmdline({ '/', '?' }, {
    mapping = cmp.mapping.preset.cmdline(),
    sources = {
      { name = 'buffer' }
    }
  })

  cmp.setup.cmdline(':', {
    mapping = cmp.mapping.preset.cmdline(),
    sources = cmp.config.sources({
      { name = 'path' }
    }, {
      { name = 'cmdline' }
    })
  })
--[[
  -- Set up LSP (Neovim 0.11+). nvim-lspconfig provides the server
  -- definitions; vim.lsp.config/enable replaces require('lspconfig').x.setup.
  -- Apply cmp capabilities to every server:
  vim.lsp.config('*', {
    capabilities = require('cmp_nvim_lsp').default_capabilities(),
  })
  -- Enable each server you have installed:
  vim.lsp.enable({ 'pyright', 'ts_ls' })
--]]
EOF

let g:startify_custom_header = []
let g:vsnip_filetypes = {}

lua <<EOF
  -- copy via OSC 52 (Windows Terminal / tmux); paste from nvim's own
  -- unnamed register, since most terminals don't answer OSC 52 reads
  local osc52 = require('vim.ui.clipboard.osc52')
  local function paste()
    return { vim.fn.split(vim.fn.getreg(''), '\n'), vim.fn.getregtype('') }
  end
  vim.g.clipboard = {
    name = 'OSC 52',
    copy = {
      ['+'] = osc52.copy('+'),
      ['*'] = osc52.copy('*'),
    },
    paste = {
      ['+'] = paste,
      ['*'] = paste,
    },
  }
EOF
