function count_lsp_clients()
    local clients = vim.lsp.get_clients({bufnr = 0})
    local count = 0
    for _, client in ipairs(clients) do
          count = count + 1
    end
    return count
end

-- Implement a custom picker that allows a wider column for ctag symbols
function wide_ctags_entry_maker(opts, tag_width)
    local entry_display = require('telescope.pickers.entry_display')
    local base = require('telescope.make_entry').gen_from_ctags(opts)
    local displayer = entry_display.create {
        separator = " │ ",
        items = { { width = tag_width }, { remaining = true } },
    }
    return function(line)
        local entry = base(line)
        if entry then
            entry.display = function(e)
                return displayer { e.tag, opts.show_line and e.scode or nil }
            end
        end
        return entry
    end
end

return {
    'nvim-telescope/telescope.nvim',
    name = 'telescope',
    tag = 'v0.2.1',
    dependencies = {
        'nvim-lua/plenary.nvim',
        'nvim-telescope/telescope-live-grep-args.nvim',
        { 'nvim-telescope/telescope-fzf-native.nvim', build = 'make' },
    },
    config = function()
        local tags_file = '/tmp/tags'
        require("telescope").setup {
            defaults = {
                layout_strategy = 'vertical',
                layout_config = {
                    vertical = {
                        height = 0.65,
                        width = { 0.95, max = 130 },
                        mirror = true,
                    },
                    bottom_pane = {
                        height = 0.5,
                        prompt_position = "bottom",
                    },
                },
                border = true,
                borderchars = { "─", "│", "─", "│", "┌", "┐", "┘", "└" },
                dynamic_preview_title = true,
                results_title = false,
                treesitter = true,
            },
            pickers = {
                buffers = {
                    sort_mru = true
                },
                find_files = {
                    find_command = {
                        'rg',
                        '--files',
                        '--hidden',
                        '--no-ignore-vcs',
                        '--follow',
                        '--sortr=modified',
                    }
                },
                tags = {
                    only_sort_tags = true,
                    fname_width = 50,
                },
                current_buffer_tags = {
                    only_sort_tags = true,
                    ctags_file = tags_file,
                },
                diagnostics = {
                    bufnr = 0,
                },
                lsp_document_symbols = {
                    symbol_width = 50,
                    show_line = true,
                }
            }
        }
        require('telescope').load_extension('fzf')
        local builtin = require('telescope.builtin')
        local extensions = require('telescope').extensions
        vim.keymap.set('n', '<leader>f', builtin.find_files, {})
        vim.keymap.set('n', '<leader>F', function() builtin.find_files({cwd = "{{kms_path}}"}) end)
        vim.keymap.set('n', '<leader>sd', builtin.grep_string, {})
        vim.keymap.set('n', '<leader>ss', extensions.live_grep_args.live_grep_args, {})
        vim.keymap.set('n', '<leader>b', builtin.buffers, {})
        vim.keymap.set('n', '<leader>;', builtin.command_history, {})
        vim.keymap.set('n', '<leader>T', function()
            local lsp_count = count_lsp_clients()
            if lsp_count > 0 then
                builtin.lsp_workspace_symbols()
            else
                builtin.tags()
            end
        end)
        vim.keymap.set('n', '<leader>t', function()
            local lsp_count = count_lsp_clients()
            if lsp_count > 0 then
                builtin.lsp_document_symbols()
            else
                -- run ctags on the current buffer to get an updated tags file if no lsp client
                local filename = vim.fn.expand('%:p')
                os.execute('ctags -o ' .. tags_file .. ' ' .. filename)
                local opts = { bufnr = vim.api.nvim_get_current_buf(), path_display = "hidden" }
                builtin.current_buffer_tags(vim.tbl_extend("force", opts, {
                    entry_maker = wide_ctags_entry_maker(opts, 80),
                }))
            end
        end)
        vim.keymap.set('n', '<leader>dd', function() builtin.diagnostics({bufnr = 0, severity = "error"}) end)
        vim.keymap.set('n', '<leader>da', function() builtin.diagnostics({bufnr = 0}) end)
        vim.keymap.set('n', '<leader>lr', function() builtin.lsp_references({}) end)
        vim.keymap.set('n', '<leader>lc', function() builtin.lsp_incoming_calls({}) end)
    end,
}
