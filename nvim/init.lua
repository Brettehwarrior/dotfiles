vim.opt.ignorecase = true
vim.opt.smartcase = true
vim.opt.number = true
vim.opt.relativenumber = true

vim.opt.scrolloff = 8
vim.opt.tabstop = 4      -- A TAB character looks like 4 spaces
vim.opt.expandtab = true -- Pressing the TAB key will insert spaces instead of a TAB character
vim.opt.softtabstop = 4  -- Number of spaces inserted instead of a TAB character
vim.opt.shiftwidth = 4   -- Number of spaces inserted when indenting

-- Leader key is Space
vim.g.mapleader = " "
vim.g.maplocalleader = " "

--------------------------- MAPPINGS --------------------------- 

-- System copy/paste
vim.keymap.set({"n", "v"}, "<leader>y", "\"+y", { desc = "Copy to system clipboard", })
vim.keymap.set({"n", "v"}, "<leader>p", "\"+p", { desc = "Paste from system clipboard", })
vim.keymap.set({"n", "v"}, "U", "<C-R>", { desc = "Normal redo", })

-- Insert mode pleasantries
vim.keymap.set("i", "<C-BS>", "<C-w>", { desc = "Delete previous word", })
vim.keymap.set("i", "<C-Z>", "<C-O>u", { desc = "Undo", })
vim.keymap.set("i", "<C-S-Z>", "<C-O><C-R>", { desc = "Redo", })
vim.keymap.set("i", "<C-V>", "<C-O>P", { desc = "Paste", })
vim.keymap.set("i", "<C-S-V>", "<C-O>\"+P", { desc = "Paste from clipboard", })

-- Enter/Shift-Enter to add lines in normal mode
vim.keymap.set("n", "<CR>", "mzo<Esc>`z", { desc = "Add new line below current line", })
vim.keymap.set("n", "<S-CR>", "mzO<Esc>`z", { desc = "Add new line below current line", })

-- Code navigation
vim.keymap.set("n", "<leader>e", function() vim.diagnostic.jump({count=1, float=true, severity=vim.diagnostic.severity.ERROR, }) end, { desc = "Next diagnostic", })
vim.keymap.set("n", "<leader>E", function() vim.diagnostic.jump({count=1, float=true, }) end, { desc = "Next diagnostic", })

--------------------------- PLUGINS --------------------------- 

local function setup_bullets()
    vim.pack.add({"https://github.com/bullets-vim/bullets.nvim"})
    require("bullets").setup({})
end


local function setup_lsp() -- https://github.com/shamone03/.dotfiles
    vim.pack.add({
        "https://github.com/mason-org/mason.nvim",           -- install lang servers
        "https://github.com/mason-org/mason-lspconfig.nvim", -- auto enable lang servers with configs
        "https://github.com/neovim/nvim-lspconfig",
        "https://github.com/seblyng/roslyn.nvim", -- Roslyn for C# (requires :MasonInstall roslyn)
    })

    require("mason").setup({
        registries = {
            "github:mason-org/mason-registry",
            "github:Crashdummyy/mason-registry",
        },
    })
    require("mason-lspconfig").setup({
        ensure_installed = { "lua_ls", "marksman" },
    })

    local pack_path = vim.fn.stdpath("data") .. "/site/pack"

    require("vim.lsp").config("lua_ls", {
        settings = {
            Lua = {
                runtime = {
                    version = "LuaJIT",
                },
                workspace = {
                    checkThirdParty = false,
                    library = {
                        vim.env.VIMRUNTIME,
                        pack_path, -- points to native pack plugins directory
                    },
                },
            },
        },
    })

    vim.lsp.on_type_formatting.enable()
    vim.lsp.inlay_hint.enable()
end

local function setup_autocomplete() 
    vim.pack.add({
        "https://github.com/saghen/blink.cmp",
        "https://github.com/saghen/blink.lib",
    })
    require("blink.cmp").setup({
      fuzzy = {
        implementation = "lua",
      },
      completion = {
        documentation = {
          auto_show = true,
        },
      },
      keymap = {
        preset = "super-tab",
      },
    })
end

setup_lsp()
require("godot")
setup_bullets()
setup_autocomplete()

