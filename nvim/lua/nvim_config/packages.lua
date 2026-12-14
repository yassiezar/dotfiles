-- Build / post-install hooks
vim.api.nvim_create_autocmd('PackChanged', {
  callback = function(ev)
    local name, kind = ev.data.spec.name, ev.data.kind
    if kind ~= 'install' and kind ~= 'update' then
      return
    end

    if name == 'telescope-fzf-native.nvim' then
      vim.system({ 'make' }, { cwd = ev.data.path }):wait()
    elseif name == 'nvim-treesitter' then
      if not ev.data.active then vim.cmd.packadd(name) end
      vim.cmd('TSUpdate')
    elseif name == 'catppuccin' then
      if not ev.data.active then vim.cmd.packadd(name) end
      vim.cmd('CatppuccinCompile')
    elseif name == 'mason.nvim' then
      if not ev.data.active then vim.cmd.packadd(name) end
      vim.cmd('MasonUpdate')
    end
  end,
})

-- Convenience function for GitHub repos
local gh = function(repo)
  return 'https://github.com/' .. repo
end

-- All packages to be installed
vim.pack.add({
  -- Colour schemes
  gh('morhetz/gruvbox'),
  { src = gh('catppuccin/nvim'), name = 'catppuccin' },

  -- Linting & Formatting
  gh('mfussenegger/nvim-lint'),
  gh('mhartington/formatter.nvim'),

  -- Shared dependencies & Icons
  gh('nvim-lua/plenary.nvim'),
  gh('nvim-tree/nvim-web-devicons'),
  gh('onsails/lspkind.nvim'),
  gh('tami5/sqlite.lua'),

  -- Telescope
  gh('nvim-telescope/telescope.nvim'),
  gh('nvim-telescope/telescope-frecency.nvim'),
  gh('nvim-telescope/telescope-fzf-native.nvim'),
  gh('nvim-telescope/telescope-dap.nvim'),

  -- UI (Statusline, Tabline, File Tree, Highlighting)
  gh('nvim-lualine/lualine.nvim'),
  gh('romgrk/barbar.nvim'),
  gh('nvim-treesitter/nvim-treesitter'),
  gh('nvim-tree/nvim-tree.lua'),
  gh('yamatsum/nvim-cursorline'),

  -- LSP & Completion
  gh('VonHeikemen/lsp-zero.nvim'),
  gh('williamboman/mason.nvim'),
  gh('williamboman/mason-lspconfig.nvim'),
  gh('neovim/nvim-lspconfig'),
  gh('hrsh7th/cmp-nvim-lsp'),
  gh('hrsh7th/cmp-nvim-lua'),
  gh('hrsh7th/nvim-cmp'),
  gh('hrsh7th/cmp-buffer'),
  gh('hrsh7th/cmp-path'),
  gh('hrsh7th/cmp-cmdline'),
  gh('hrsh7th/cmp-nvim-lsp-signature-help'),

  -- Snippets
  gh('L3MON4D3/LuaSnip'),
  gh('rafamadriz/friendly-snippets'),
  gh('saadparwaiz1/cmp_luasnip'),

  -- Version control & Commenting
  gh('ngemily/vim-vp4'),
  gh('numToStr/Comment.nvim'),

  -- Debugging
  gh('mfussenegger/nvim-dap'),
  gh('nvim-neotest/nvim-nio'),
  gh('rcarriga/nvim-dap-ui'),
  gh('mfussenegger/nvim-dap-python'),
  gh('leoluz/nvim-dap-go'),

  -- NerdIcons
  gh('glepnir/nerdicons.nvim'),

  -- Git (Neogit & optional integrations)
  gh('NeogitOrg/neogit'),
  gh('esmuellert/codediff.nvim'),
  gh('ibhagwan/fzf-lua'),
})

-- Setup commands for some packages
require('Comment').setup()
require('nerdicons').setup({})
