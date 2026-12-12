vim.g.mapleader = " "
vim.g.netrw_banner = 0
vim.g.fzf_preview_window = ""

vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.signcolumn = "yes"
vim.opt.scrolloff = 8
vim.opt.wrap = false
vim.opt.guicursor = ""
vim.opt.winborder = "rounded"

vim.opt.expandtab = true
vim.opt.shiftwidth = 4
vim.opt.softtabstop = 4
vim.opt.smartindent = true

vim.opt.hlsearch = false
vim.opt.incsearch = true
vim.opt.ignorecase = true
vim.opt.smartcase = true

vim.opt.swapfile = false

vim.api.nvim_set_hl(0, "Normal", { bg = "none" })
vim.api.nvim_set_hl(0, "NormalFloat", { bg = "none" })
vim.api.nvim_set_hl(0, "FloatBorder", { fg = "white" })
vim.api.nvim_set_hl(0, "StatusLine", { bg = "none", fg = "none" })
vim.api.nvim_set_hl(0, "StatusLineNC", { bg = "none", fg = "none" })

vim.diagnostic.config({
    float = {
        header = "",
        severity_sort = true,
        border = "rounded",
    },
    severity_sort = true,
    underline = false,
})

vim.keymap.set("n", "<Space>", "<Nop>", { silent = true })

vim.keymap.set("n", "<leader>b", "<cmd>Buffers<cr>")
vim.keymap.set("n", "<leader>f", "<cmd>Files<cr>")
vim.keymap.set("n", "<leader>g", "<cmd>Rg<cr>")

vim.keymap.set("n", "<C-d>", "<C-d>zz")
vim.keymap.set("n", "<C-u>", "<C-u>zz")
vim.keymap.set("n", "<C-o>", "<C-o>zz")
vim.keymap.set("n", "<C-i>", "<C-i>zz")

vim.keymap.set("n", "n", "nzzzv")
vim.keymap.set("n", "N", "Nzzzv")
vim.keymap.set("n", "*", "*zz")
vim.keymap.set("n", "#", "#zz")
vim.keymap.set("n", "g*", "g*zz")

vim.keymap.set("n", "<C-j>", "<cmd>cprev<CR>zz")
vim.keymap.set("n", "<C-k>", "<cmd>cnext<CR>zz")
vim.keymap.set("n", "<leader>j", "<cmd>lprev<CR>zz")
vim.keymap.set("n", "<leader>k", "<cmd>lnext<CR>zz")

local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.loop.fs_stat(lazypath) then
    vim.fn.system({
        "git",
        "clone",
        "--filter=blob:none",
        "--branch=stable",
        "https://github.com/folke/lazy.nvim.git",
        lazypath,
    })
end
vim.opt.rtp:prepend(lazypath)

require("lazy").setup({
    spec = {
        {
            "junegunn/fzf.vim",
            dependencies = { "junegunn/fzf" },
        },
        {
            "neovim/nvim-lspconfig",
            config = function()
                vim.lsp.enable("rust_analyzer")
                vim.lsp.enable("ts_ls")

                local should_center = false
                vim.api.nvim_create_autocmd("CursorMoved", {
                    callback = function()
                        if should_center then
                            vim.cmd("normal! zz")
                            should_center = false
                        end
                    end,
                })

                local function centered(jump)
                    return function()
                        should_center = true
                        jump()
                    end
                end

                vim.api.nvim_create_autocmd("LspAttach", {
                    group = vim.api.nvim_create_augroup("LspConfig", {}),
                    callback = function(args)
                        local opts = { buffer = args.buf }

                        vim.keymap.set("n", "gD", centered(vim.lsp.buf.declaration), opts)
                        vim.keymap.set("n", "gd", centered(vim.lsp.buf.definition), opts)
                        vim.keymap.set("n", "gi", centered(vim.lsp.buf.implementation), opts)
                        vim.keymap.set("n", "gr", centered(vim.lsp.buf.references), opts)

                        vim.keymap.set("n", "K", vim.lsp.buf.hover, opts)
                        vim.keymap.set("i", "<C-k>", vim.lsp.buf.signature_help, opts)

                        vim.keymap.set("n", "<leader>r", vim.lsp.buf.rename, opts)
                        vim.keymap.set({ "n", "v" }, "<leader>a", vim.lsp.buf.code_action, opts)

                        local client = vim.lsp.get_client_by_id(args.data.client_id)
                        if client then
                            client.server_capabilities.semanticTokensProvider = nil
                        end
                    end,
                })
            end,
        },
    },
})
