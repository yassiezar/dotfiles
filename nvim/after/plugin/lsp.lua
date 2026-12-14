local function git_root(bufnr, on_dir)
  local root = vim.fs.root(bufnr, { '.git' })
  if root then
    on_dir(root)
  end
end

-- Helper for using local venv tools, if available
local function venv_cmd(tool, args)
  return function(dispatchers, config)
    local bin = tool
    if config.root_dir then
      local local_bin = config.root_dir .. '/.venv/bin/' .. tool
      if vim.uv.fs_stat(local_bin) then
        bin = local_bin
      end
    end

    local cmd = vim.list_extend({ bin }, args or {})
    return vim.lsp.rpc.start(cmd, dispatchers, {
      cwd = config.root_dir,
      env = config.cmd_env,
    })
  end
end

-- 1. Pass nvim-cmp capabilities to all LSP servers (replaces lsp-zero's default_setup)
vim.lsp.config('*', {
  capabilities = require('cmp_nvim_lsp').default_capabilities(),
})

-- 2. Server-specific overrides (automatically merged with nvim-lspconfig defaults)
vim.lsp.config('lua_ls', {
  settings = {
    Lua = {
      diagnostics = {
        globals = { 'vim' },
      },
    },
  },
})

vim.lsp.config('clangd', {
  cmd = {
    'clangd',
    '--clang-tidy',
    '--background-index',
    '--suggest-missing-includes',
    '--completion-style=bundled',
    '--header-insertion=iwyu',
    '--fallback-style=llvm',
    '--function-arg-placeholders',
  },
  init_options = {
    usePlaceholders = true,
    completeUnimported = true,
    clangdFileStatus = true,
  },
})

vim.lsp.config('pyright', {
  root_dir = git_root,
  -- Uses .venv/bin/pyright-langserver if installed in the venv, else Mason's
  cmd = venv_cmd('pyright-langserver', { '--stdio' }),
  before_init = function(_, config)
    if not config.root_dir then return end
    local python = config.root_dir .. '/.venv/bin/python'
    if vim.uv.fs_stat(python) then
      config.settings.python.pythonPath = python
      config.settings.python.analysis.extraPaths = { config.root_dir }
    end
  end,
  settings = {
    pyright = {
      disableOrganizeImports = true,
    },
    python = {
      analysis = {
        typeCheckingMode = 'basic',
        autoSearchPaths = true,
        diagnosticMode = 'openFilesOnly',
      },
    },
  },
})

vim.lsp.config('ruff', {
  root_dir = git_root,
  cmd = venv_cmd('ruff', { 'server' }),
  on_attach = function(client)
    client.server_capabilities.hoverProvider = false
  end,
})

-- 3. Mason & mason-lspconfig (automatically enables installed servers)
require('mason').setup({})
require('mason-lspconfig').setup({
  ensure_installed = {
    'rust_analyzer',
    'clangd',
    'texlab',
    'lua_ls',
    'gopls',
    'ruff',
    'pyright',
    'ts_ls',
  },
})

-- 4. Diagnostic signs & virtual text (replaces lsp.set_sign_icons)
vim.diagnostic.config({
  virtual_text = true,
  signs = {
    text = {
      [vim.diagnostic.severity.ERROR] = 'E',
      [vim.diagnostic.severity.WARN] = 'W',
      [vim.diagnostic.severity.HINT] = 'H',
      [vim.diagnostic.severity.INFO] = 'I',
    },
  },
})

-- 5. Buffer-local LSP keymaps (replaces lsp.on_attach)
vim.api.nvim_create_autocmd('LspAttach', {
  group = vim.api.nvim_create_augroup('UserLspConfig', { clear = true }),
  callback = function(ev)
    local bufopts = { noremap = true, silent = true, buffer = ev.buf }
    vim.keymap.set('n', 'gD', vim.lsp.buf.declaration, bufopts)
    vim.keymap.set('n', 'gd', "<cmd>lua require('telescope.builtin').lsp_definitions()<cr>", bufopts)
    vim.keymap.set('n', 'vdd', "<cmd>lua require('telescope.builtin').diagnostics()<cr>", bufopts)
    vim.keymap.set('n', 'vDD', '<cmd>lua vim.diagnostic.open_float()<cr>', bufopts)
    vim.keymap.set('n', 'gi', vim.lsp.buf.implementation, bufopts)
    vim.keymap.set('n', 'vrr', "<cmd>lua require('telescope.builtin').lsp_references()<cr>", bufopts)
    vim.keymap.set('n', 'vrn', vim.lsp.buf.rename, bufopts)
    vim.keymap.set('n', 'vca', vim.lsp.buf.code_action, bufopts)
    vim.keymap.set('n', 'K', vim.lsp.buf.hover, bufopts)
    vim.keymap.set('i', '<C-h>', vim.lsp.buf.signature_help, bufopts)
  end,
})
