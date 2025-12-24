return {
    {
        "bjarneo/aether.nvim",
        name = "aether",
        priority = 1000,
        opts = {
            disable_italics = false,
            colors = {
                -- Monotone shades (base00-base07)
                base00 = "#0F090B", -- Default background
                base01 = "#8f6f79", -- Lighter background (status bars)
                base02 = "#0F090B", -- Selection background
                base03 = "#8f6f79", -- Comments, invisibles
                base04 = "#FCF1E5", -- Dark foreground
                base05 = "#ffffff", -- Default foreground
                base06 = "#ffffff", -- Light foreground
                base07 = "#FCF1E5", -- Light background

                -- Accent colors (base08-base0F)
                base08 = "#FBA897", -- Variables, errors, red
                base09 = "#fff2ef", -- Integers, constants, orange
                base0A = "#FAE9DB", -- Classes, types, yellow
                base0B = "#CBD1D0", -- Strings, green
                base0C = "#A8C2C8", -- Support, regex, cyan
                base0D = "#a6a6af", -- Functions, keywords, blue
                base0E = "#c0a5a7", -- Keywords, storage, magenta
                base0F = "#ffffff", -- Deprecated, brown/yellow
            },
        },
        config = function(_, opts)
            require("aether").setup(opts)
            vim.cmd.colorscheme("aether")

            -- Enable hot reload
            require("aether.hotreload").setup()
        end,
    },
    {
        "LazyVim/LazyVim",
        opts = {
            colorscheme = "aether",
        },
    },
}
