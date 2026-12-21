local group = vim.api.nvim_create_augroup('user_autocmds', { clear = true })

-- wrap claude code prompt files (opened via ctrl-g) at 120 columns
vim.api.nvim_create_autocmd({ 'BufRead', 'BufNewFile' }, {
    group = group,
    pattern = '*/claude-*/claude-prompt-*.md',
    callback = function()
        vim.opt_local.textwidth = 120
    end,
})
