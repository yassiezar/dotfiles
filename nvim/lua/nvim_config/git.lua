require('neogit').setup({
  process_spinner = false,
  kind = 'floating',
  disable_line_numbers = false,
  disable_relative_line_numbers = false,
  integrations = {
    telescope = true,
    codediff = true,
    fzf_lua = true,
  },
  diff_viewer = 'codediff',
})

vim.keymap.set(
    "n",
    "<leader>vc",
    "<cmd>Neogit<CR>",
    { desc = "Open Neogit UI" }
)
