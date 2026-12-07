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

-- Delete without yank
vim.keymap.set({"n", "v"}, "<BS>", "\"_d", { desc = "Delete without yank", })

-- Insert mode pleasantries
vim.keymap.set("i", "<C-BS>", "<C-w>", { desc = "Delete previous word", })
vim.keymap.set("i", "<C-Z>", "<C-O>u", { desc = "Undo", })
vim.keymap.set("i", "<C-S-Z>", "<C-O><C-R>", { desc = "Redo", })
vim.keymap.set("i", "<C-V>", "<C-O>P", { desc = "Paste", })
vim.keymap.set("i", "<C-S-V>", "<C-O>\"+P", { desc = "Paste from clipboard", })

vim.keymap.set("i", "<C-H>", "<Left>", { desc = "Move left", })
vim.keymap.set("i", "<C-J>", "<Down>", { desc = "Move down", })
vim.keymap.set("i", "<C-K>", "<Up>", { desc = "Move up", })
vim.keymap.set("i", "<C-L>", "<Right>", { desc = "Move right", })
vim.keymap.set("i", "<C-A-H>", "<C-Left>", { desc = "Move left by word", })
vim.keymap.set("i", "<C-A-L>", "<C-Right>", { desc = "Move right by word", })

-- Enter/Shift-Enter to add lines in normal mode
vim.keymap.set("n", "<CR>", "mzo<Esc>`z", { desc = "Add new line below current line", })
vim.keymap.set("n", "<S-CR>", "mzO<Esc>`z", { desc = "Add new line below current line", })

-- Code navigation
vim.keymap.set("n", "<leader>e", function() vim.diagnostic.jump({count=1, float=true, severity=vim.diagnostic.severity.ERROR, }) end, { desc = "Next diagnostic", })
vim.keymap.set("n", "<leader>E", function() vim.diagnostic.jump({count=1, float=true, }) end, { desc = "Next diagnostic", })
vim.keymap.set("n", "<leader>k", vim.lsp.buf.definition, { desc = "Go to definition", })

-- Code editing
vim.keymap.set({ "n", "i", }, "<A-CR>", function() vim.lsp.buf.code_action() end, { desc = "Code action", })
vim.keymap.set({ "n", }, "<leader>r", vim.lsp.buf.rename, { desc = "Rename symbol", })

--------------------------- PLUGINS --------------------------- 

local function setup_bullets()
    vim.pack.add({"https://github.com/bullets-vim/bullets.nvim"})
    require("bullets").setup({})
end


-- Started from https://github.com/shamone03/.dotfiles
local function setup_lsp()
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
        preset = "enter",
        ["<Tab>"] = { 'select_next', 'snippet_forward', 'fallback'},
        ["<S-Tab>"] = { 'select_prev', 'snippet_backward', 'fallback'},
      },
    })
end

local function setup_treesitter()
    vim.pack.add({
        "https://github.com/nvim-treesitter/nvim-treesitter",
    })

    require("nvim-treesitter").setup({
        auto_install = true, -- autoinstall languages that are not installed yet
    })
end

local function setup_picker()
    vim.pack.add({
        "https://github.com/nvim-lua/plenary.nvim",
        "https://github.com/nvim-telescope/telescope.nvim",
        "https://github.com/nvim-telescope/telescope-ui-select.nvim",
    })
    local picker = require("telescope")
    local actions = require("telescope.actions")
    picker.setup({
        pickers = {
            colorscheme = {
                enable_preview = true,
                ignore_builtins = true,
            },
        },
        defaults = {
            sorting_strategy = "ascending",
            layout_config = {
                prompt_position = "top",
            },
            mappings = {
                i = {
                    ["<C-Down>"] = actions.cycle_history_next,
                    ["<C-Up>"] = actions.cycle_history_prev,
                },
            },
        },
        extensions = {
            ["ui-select"] = {
                -- Pass layout overrides directly into the dropdown theme generator
                require("telescope.themes").get_dropdown({
                    layout_config = {
                        -- 0.8 means 80% of the screen width. You can also use an absolute character count like 80.
                        width = 0.6,
                        height = 0.4,
                    },
                }),
            },
        },
    })
    picker.load_extension("ui-select")

    local function keymaps()
        local telescope = require("telescope.builtin")
        vim.keymap.set("n", "<leader><space>", telescope.find_files, { desc = "Search files" })
        vim.keymap.set("n", "<leader>/", telescope.live_grep, { desc = "Search project" })
        vim.keymap.set("n", "<leader>ss", telescope.lsp_document_symbols, { desc = "Search buffer symbols" })
        vim.keymap.set("n", "<leader>sS", telescope.lsp_workspace_symbols, { desc = "Search workspace symbols" })
        vim.keymap.set("n", "<leader>sd", telescope.diagnostics, { desc = "Search diagnostics" })
        vim.keymap.set("n", "<leader>up", telescope.colorscheme, { desc = "Pick theme" })
    end

    keymaps()
end

local function setup_tab_bars()
    vim.pack.add({
        "https://github.com/nvim-tree/nvim-web-devicons",
        "https://github.com/neovim-idea/switcher-nvim",
    })
    require("switcher-nvim").setup({
      --[[General]]
      traverse_forwards = {
        mode = { "n" },
        lhs = "H",
        opts = { noremap = true, desc = "Traverse Open Buffers from most recently accessed first" },
      },
      traverse_backwards = {
        mode = { "n" },
        lhs = "L",
        opts = { noremap = true, desc = "Traverse Open Buffers from least recently accessed first" },
      },
      --[[Selection]]
      selection = {
        timeout_ms = 300,
        icon_margin_left = "", -- or "[", "<<<" ... any string, really :) 
        icon_margin_right  = "", -- or "]", ">>>" ...
        chevron = "", -- or "󰅂" , "󱞩", "-->" ...
      },
      --[[Borders]]
      borders = { "─", "│", "─", "│", "╭", "╮", "╯", "╰" }, -- or { "═", "║", "═", "║", "╔", "╗", "╝", "╚" }
    })
end

local function setup_autopairs()
    vim.pack.add({
        "https://github.com/windwp/nvim-autopairs",
    })
    require("nvim-autopairs").setup({})
end


setup_lsp()
require("godot")
setup_bullets()
setup_autocomplete()
setup_treesitter()
setup_picker()
setup_tab_bars()
setup_autopairs()
