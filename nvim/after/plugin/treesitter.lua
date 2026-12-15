-- Install parsers asynchronously (replaces `ensure_installed` and `sync_install = false`)
require('nvim-treesitter').install({
  'c', 'lua', 'rust', 'cpp', 'cmake', 'fish', 'bash', 'python', 'yaml', 'javascript', 'typescript',
})

-- Enable native Treesitter highlighting (replaces `highlight = { enable = true }`)
vim.api.nvim_create_autocmd('FileType', {
  callback = function(args)
    local lang = vim.treesitter.language.get_lang(args.match)
    if not lang then
      return
    end

    pcall(vim.treesitter.start, args.buf, lang)
  end,
})
