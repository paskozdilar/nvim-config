-- Setup Protobuf language server
-- https://github.com/lasorda/protobuf-language-server

-- first we need to configure our custom servers

local configs = require('lspconfig.configs')
local util = require('lspconfig.util')

configs['protobuf-language-server'] = {
    default_config = {
        cmd = { 'protobuf-language-server' },
        filetypes = { 'proto' },
        root_fir = util.root_pattern('buf.yaml'),
        single_file_support = true,
    }
}

configs['azure_pipelines_ls'] = {
    default_config = {
        cmd = { 'azure-pipelines-language-server', '--stdio' },
        filetypes = { 'yaml' },
        root_dir = util.root_pattern('.azure-pipelines', '.git'),
        single_file_support = true,
    }
}

-- then we can continue as we do with official servers
local lspconfig = require('lspconfig')

lspconfig['protobuf-language-server'].setup {
    -- Enable semantic highlighting
    on_attach = function(client, bufnr)
        if client.server_capabilities.semanticTokensProvider then
            vim.lsp.semantic_tokens.start(bufnr, client.id)
        end
    end,
    capabilities = vim.lsp.protocol.make_client_capabilities()
}

lspconfig['azure_pipelines_ls'].setup {
    -- Enable semantic highlighting
    on_attach = function(client, bufnr)
        if client.server_capabilities.semanticTokensProvider then
            vim.lsp.semantic_tokens.start(bufnr, client.id)
        end
    end,
    capabilities = vim.lsp.protocol.make_client_capabilities()
}

-- Setup language servers.
local lspconfig = require('lspconfig')
lspconfig.bashls.setup {}
lspconfig.clangd.setup {
    filetypes = { "c", "cpp", "objc", "objcpp", "cuda" },
    cmd = { "clangd", "--background-index", "--clang-tidy", "--header-insertion=never" },
}

lspconfig.gopls.setup({
  settings = {
    gopls = {
      usePlaceholders = true,  -- Enable placeholders for function literals
      completeUnimported = true,  -- Autocomplete unimported packages
      analyses = {
        unusedparams = true,
      },
      staticcheck = true,
      gofumpt = true,
    },
  },
})

vim.api.nvim_create_autocmd("BufWritePre", {
  pattern = "*.go",
  callback = function()
    local params = vim.lsp.util.make_range_params()
    params.context = {only = {"source.organizeImports"}}
    -- buf_request_sync defaults to a 1000ms timeout. Depending on your
    -- machine and codebase, you may want longer. Add an additional
    -- argument after params if you find that you have to write the file
    -- twice for changes to be saved.
    -- E.g., vim.lsp.buf_request_sync(0, "textDocument/codeAction", params, 3000)
    local result = vim.lsp.buf_request_sync(0, "textDocument/codeAction", params)
    for cid, res in pairs(result or {}) do
      for _, r in pairs(res.result or {}) do
        if r.edit then
          local enc = (vim.lsp.get_client_by_id(cid) or {}).offset_encoding or "utf-16"
          vim.lsp.util.apply_workspace_edit(r.edit, enc)
        end
      end
    end
    vim.lsp.buf.format({async = false})
  end
})

lspconfig.hls.setup {}

lspconfig.basedpyright.setup {
    on_attach = require("lsp-format").on_attach,
    settings = {
        basedpyright = {
            analysis = {
                autoSearchPaths = true,
                diagnosticMode = "openFilesOnly",
                useLibraryCodeForTypes = true,
                diagnosticSeverityOverrides = {
                    reportUnannotatedClassAttribute = false,
                    reportImplicitOverride = false,
                    reportUnusedCallResult = false,
                    reportUnknownParameterType = false,
                    reportMissingParameterType = false,
                    reportUnusedParameter = false,
                },
            }
        }
    }
}

-- lspconfig.tsserver.setup { on_attach = require("lsp-format").on_attach }
lspconfig.ts_ls.setup {
    on_attach = require("lsp-format").on_attach
    -- on_attach = function(client, bufnr)
    --     -- Enable autoformatting on save
    --     if client.resolved_capabilities.document_formatting then
    --         vim.api.nvim_create_autocmd("BufWritePre", {
    --             group = vim.api.nvim_create_augroup("Format", { clear = true }),
    --             buffer = bufnr,
    --             callback = function() vim.lsp.buf.formatting_sync() end
    --         })
    --     end
    -- end,
}

require'lspconfig'.rust_analyzer.setup{
  settings = {
    ['rust-analyzer'] = {
      diagnostics = {
        enable = false;
      }
    }
  }
}

-- Global mappings.
-- See `:help vim.diagnostic.*` for documentation on any of the below functions
vim.keymap.set('n', '<space>e', vim.diagnostic.open_float)
vim.keymap.set('n', '[d', vim.diagnostic.goto_prev)
vim.keymap.set('n', ']d', vim.diagnostic.goto_next)
vim.keymap.set('n', '<space>q', vim.diagnostic.setloclist)


-- -- Use LspAttach autocommand to only map the following keys
-- after the language server attaches to the current buffer
vim.api.nvim_create_autocmd('LspAttach', {
    group = vim.api.nvim_create_augroup('UserLspConfig', {}),
    callback = function(ev)
        -- Enable completion triggered by <c-x><c-o>
        -- vim.bo[ev.buf].omnifunc = 'v:lua.vim.lsp.omnifunc'
        vim.api.nvim_buf_set_option(ev.buf, "omnifunc", "v:lua.vim.lsp.omnifunc")
        vim.api.nvim_buf_set_option(ev.buf, "formatexpr", "v:lua.vim.lsp.formatexpr()")

        -- Buffer local mappings.
        -- See `:help vim.lsp.*` for documentation on any of the below functions
        local opts = { buffer = ev.buf }
        vim.keymap.set('n', 'gD', vim.lsp.buf.declaration, opts)
        vim.keymap.set('n', 'gd', vim.lsp.buf.definition, opts)
        vim.keymap.set('n', 'K', vim.lsp.buf.hover, opts)
        vim.keymap.set('n', 'gi', vim.lsp.buf.implementation, opts)
        vim.keymap.set('n', '<C-k>', vim.lsp.buf.signature_help, opts)
        vim.keymap.set('n', '<space>wa', vim.lsp.buf.add_workspace_folder, opts)
        vim.keymap.set('n', '<space>wr', vim.lsp.buf.remove_workspace_folder, opts)
        vim.keymap.set('n', '<space>wl', function()
            print(vim.inspect(vim.lsp.buf.list_workspace_folders()))
        end, opts)
        vim.keymap.set('n', '<space>D', vim.lsp.buf.type_definition, opts)
        vim.keymap.set('n', '<space>rn', vim.lsp.buf.rename, opts)
        vim.keymap.set({ 'n', 'v' }, '<space>ca', vim.lsp.buf.code_action, opts)
        vim.keymap.set('n', 'gr', vim.lsp.buf.references, opts)
        vim.keymap.set('n', '<space>f', function()
            vim.lsp.buf.format { async = true }
        end, opts)
    end,
})

-- Show diagnostics in a hover window
vim.diagnostic.config({
    virtual_text = false
})
-- Show line diagnostics automatically in hover window
vim.o.updatetime = 250
vim.cmd [[autocmd CursorHold,CursorHoldI * lua vim.diagnostic.open_float(nil, {focus=false})]]

------------
-- AERIAL --
------------

require('aerial').setup({})

-------------
-- COPILOT --
-------------

-- TODO: figure this out
-- -- Remap to cycle to the next suggestion
-- vim.keymap.set('i', '<M-j>', 'copilot#Next("\\<CR>")', { noremap = true, silent = true })
-- 
-- -- Remap to cycle to the previous suggestion
-- vim.keymap.set('i', '<M-k>', 'copilot#Previous("\\<CR>")', { noremap = true, silent = true })

-- Remap to accept the current suggestion
vim.keymap.set('i', '<C-j>', 'copilot#Accept("\\<CR>")', {
    expr = true,
    replace_keycodes = false
})

vim.g.copilot_no_tab_map = true
vim.g.copilot_proxy_strict_ssl = false
vim.g.copilot_node_command = '~/.local/bin/node-copilot-wrapper.sh'
vim.g.copilot_workspace_folders = {
    '/home/ext_zdilap',
}
vim.g.copilot_filetypes = { ['*'] = true }
