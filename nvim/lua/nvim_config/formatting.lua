local formatter = require('formatter')
local utils = require('formatter.util')

local function find_local_exe(tool, root_dir, bin_subdir)
  local buf_dir = vim.fn.expand('%:p:h')
  local matches = vim.fs.find(root_dir, {
    upward = true,
    path = buf_dir,
    type = 'directory',
    limit = 5,
  })

  for _, match in ipairs(matches) do
    local candidate = match .. '/' .. bin_subdir .. '/' .. tool
    if vim.uv.fs_stat(candidate) then
      return candidate
    end
  end

  return tool
end

local function venv_exe(tool)
  return find_local_exe(tool, '.venv', 'bin')
end

local function node_exe(tool)
  return find_local_exe(tool, 'node_modules', '.bin')
end

local function prettier()
  return {
    exe = node_exe('prettier'),
    args = {
      '--stdin-filepath',
      utils.escape_path(utils.get_current_buffer_file_path()),
    },
    stdin = true,
  }
end

formatter.setup({
  logging = true,
  filetype = {
    cpp = {
      function()
        return {
          exe = 'clang-format',
          -- args = { "--assume-filename", vim.api.nvim_buf_get_name(0), "--style", "google" },
          stdin = true,
          cwd = vim.fn.expand('%:p:h'),
        }
      end,
    },
    python = {
      function()
        return {
          exe = venv_exe('ruff'),
          args = {
            'format',
            '--quiet',
            '--stdin-filename',
            utils.escape_path(utils.get_current_buffer_file_path()),
            '-',
          },
          stdin = true,
        }
      end,
    },
    rust = {
      function()
        return {
          exe = 'rustfmt',
          args = { vim.api.nvim_buf_get_name(0) },
          cwd = vim.fn.expand('%:p:h'),
        }
      end,
    },
    json = {
      function()
        return {
          exe = 'jq',
          args = { '--indent', '4', '.' },
          stdin = true,
        }
      end,
    },
    go = {
      function()
        return {
          exe = 'gofmt',
          args = {},
          stdin = true,
        }
      end,
    },
    typescript = { prettier },
    typescriptreact = { prettier },
    yaml = {
      function()
        return {
          exe = 'yamlfmt',
          args = { '-in' },
          stdin = true,
        }
      end,
    },
    html = { prettier },
  },
})

vim.api.nvim_set_keymap('n', '<C-i>', '<cmd>Format<cr>', { noremap = true, silent = true })

-- Format on save
vim.api.nvim_create_autocmd({ 'BufWritePost' }, { pattern = { '*.py' }, command = 'FormatWriteLock' })
vim.api.nvim_create_autocmd({ 'BufWritePost' }, { pattern = { '*.go' }, command = 'FormatWriteLock' })
vim.api.nvim_create_autocmd({ 'BufWritePost' }, { pattern = { '*.cpp' }, command = 'FormatWriteLock' })
vim.api.nvim_create_autocmd({ 'BufWritePost' }, { pattern = { '*.html' }, command = 'FormatWriteLock' })
-- vim.api.nvim_create_autocmd({ 'BufWritePost' }, { pattern = { '*.yaml', '*.yml' }, command = 'FormatWriteLock' })
-- vim.api.nvim_create_autocmd({ 'BufWritePost' }, { pattern = { '*.json' }, command = 'FormatWriteLock' })
vim.api.nvim_create_autocmd({ 'BufWritePre' }, { pattern = { '*.rs' }, command = 'lua vim.lsp.buf.format()' })
vim.api.nvim_create_autocmd({ 'BufWritePre' }, { pattern = { '*.ts', '*.tsx' }, command = 'lua vim.lsp.buf.format()' })
