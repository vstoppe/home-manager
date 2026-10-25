{ config, pkgs, ... }:

{
  imports = [
    ./neovim/completion.nix
    ./neovim/keymaps.nix
    ./neovim/lsp-config.nix
    ./neovim/lualine.nix
    ./neovim/neogit.nix
    ./neovim/nvim-tree.nix
    ./neovim/user-commands.nix
    ./neovim/options.nix
    ./neovim/packer.nix
    ./neovim/neoscroll.nix
    ./neovim/telescope.nix
    ./neovim/treesitter.nix
  ];

  home = {
    file = {
      ".config/nvim/after/ftplugin/helm.lua".source = neovim/ftplugin/helm.lua;
      ".config/nvim/after/lsp/helm_ls.lua".source = neovim/helm_ls.lua;
      ".config/nvim/after/lsp/yamlls".source      = neovim/yamlls.lua;
      ".config/nvim/queries/nix/injections.scm".source  = neovim/queries/nix/injections.scm;
      ".config/nvim/queries/yaml/injections.scm".source = neovim/queries/yaml/injections.scm;
    };

    packages = with pkgs; [
      helm-ls    # helm-language-server binary
      nodejs_22  # neovim / ls dependency
      ripgrep    # neovim / telescope dependency
      shellcheck # neovim / lsp depencency
      tree-sitter
      xsel       # neovim dep
      yaml-language-server
      (pkgs.python314.withPackages (ppkgs: with ppkgs; [
        # some neovim python plugins search for dependencies here, not programs.neovim.extraPython3Packages!!!
        autopep8 # <== kick in auto-lintng with pylsp
        flake8
        jedi # <= Provides Completions, Definitions, Hover, Referpnces, Signature Help, and Symbols for pylsp
        kubernetes
        mccabe
        pycodestyle
        pyflakes
        python-lsp-server
        rope # <== for Completions and renaming (pylsp)
      ]))
    ];
  };

  programs.neovim = {
    enable = true;
    defaultEditor = true;
    withNodeJs = true;
    withPython3 = true;
    withRuby = true;
    vimAlias = true;
    extraPackages = with pkgs; [
      lua-language-server
      nil # <== language-server for nix
      bash-language-server
      vim-language-server
      vscode-json-languageserver
      yaml-language-server
    ];

    # this is a function taking a package as an argument:
    # Python packages which need to be available for nvim
    # have to go here:
    # extraPython3Packages = (ps: with ps; [
    #   autopep8
    # ]);


    plugins = with pkgs.vimPlugins; [
      animation-nvim # dependency for nvim-windows
      autoclose-nvim
      b64-nvim
      boole-nvim
      catppuccin-nvim # colorscheme
      dial-nvim # increment / decrement / toggle bools
      diffview-nvim # neogit dep for viewing diffs
      flash-nvim # better key navigation / jumping
      git-worktree-nvim
      fzf-lua # dependency of possession
      gitsigns-nvim
      gruvbox-nvim # colorscheme
      indent-blankline-nvim
      indent-tools-nvim
      middleclass # dependency for nvim-windows
      mini-icons # support for render-markdown
      mini-nvim  # support for render-markdown
      neogit
      nightfox-nvim # colorscheme
      nvim-comment # https://github.com/terrortylor/nvim-comment
      nvim-surround
      nvim-ts-context-commentstring # get ft for nvim-comment
      nvim-web-devicons # needed for lualine-nvim
      plenary-nvim # a dependency for neovim-project
      render-markdown-nvim
      snacks-nvim # optional dependency for yaml-nvim
      telescope-nvim
      treesj # expandes single lines with multiple braces to multiline code
      vim-flog
      vim-fugitive
      vim-nix
      vim-sort-motion
      vim-tmux-navigator
      windows-nvim
    ];

    initLua = ''
      require('autoclose').setup({
        keys = {
          -- In Markdown autoclose the backticks is annoying for codeblocks ("```")
          ["`"] = { close = false, disabled_filetypes = { "markdown"} },
        },
      })

      -- setup indent-blankline: add lines to help identify indentions
      require('ibl').setup()

      -- helps in changeing surroundings (eg. "\', \" ")
      require('nvim-surround').setup()

      -- helps un/commenting lines:
      require('nvim_comment').setup({
        hook = function()
          require('ts_context_commentstring').update_commentstring()
        end,
      })

      require('gitsigns').setup({
        on_attach = function(bufnr)
          local function map(mode, lhs, rhs, opts)
              opts = vim.tbl_extend('force', {noremap = true, silent = true}, opts or {})
              vim.api.nvim_buf_set_keymap(bufnr, mode, lhs, rhs, opts)
          end

          map("n", "<leader>gp", ":Gitsigns preview_hunk<CR>")
          map("n", "<leader>gt", ":Gitsigns toggle_current_line_blame<CR>")
        end
      })

      -- colorscheme settings
      require("catppuccin").setup({
        transparent_background = true,
        ingegrations = {
          treesitter_context = true,
        }
      })
      vim.cmd.colorscheme "catppuccin"

      require('treesj').setup()

      require('ts_context_commentstring').setup({
        enable_autocmd = false,
      })

      require('flash').setup({
        modes = {
          search = {
            enabled = false
          },
          char = {
            jump_labels = true
          }
        }
      })

      -- In command line mode toggle between normal and flash search:
      vim.keymap.set('c', '<c-s>', function() require("flash").toggle() end)
      -- append a flash movement after a command:
      vim.keymap.set('o', 'r',     function() require("flash").remote() end)

      require("windows").setup({
         autowidth = {
            enable = true,
            winwidth = 1.1,
            filetype = {
               help = 2,
            },
         },
         ignore = {
            buftype = { "quickfix" },
            filetype = { "NvimTree", "neo-tree", "undotree", "gundo", "gitsigns-blame" }
         },
         animation = {
            enable = true,
            duration = 100,
            fps = 60,
            easing = "in_out_sine"
         }
      })

      -- configure git-worktree-nvim
      -- https://github.com/polarmutex/git-worktree.nvim/

      -- This plugin does not require to call setup function, but you should setup your default hooks
      local Hooks = require("git-worktree.hooks")
      local config = require('git-worktree.config')
      local update_on_switch = Hooks.builtins.update_current_buffer_on_switch

      Hooks.register(Hooks.type.SWITCH, function (path, prev_path)
        vim.notify("Moved from " .. prev_path .. " to " .. path)
        update_on_switch(path, prev_path)
      end)

      Hooks.register(Hooks.type.DELETE, function ()
        vim.cmd(config.update_on_change_command)
      end)

      -- require('git-worktree').setup()
      require('telescope').load_extension('git_worktree')
      vim.keymap.set("n", "<Leader>wt", "<CMD>lua require('telescope').extensions.git_worktree.git_worktree()<CR>", silent)
      vim.keymap.set("n", "<Leader>wc", "<CMD>lua require('telescope').extensions.git_worktree.create_git_worktree()<CR>", silent)


      -- copy to the local clipboard via OSC 52; read from a register
      vim.g.clipboard = {
        name = 'osc52',
        copy = {
          ['+'] = require('vim.ui.clipboard.osc52').copy('+'),
          ['*'] = require('vim.ui.clipboard.osc52').copy('*'),
        },
        paste = {
          ['+'] = function() return vim.split(vim.fn.getreg('"'), '\n') end,
          ['*'] = function() return vim.split(vim.fn.getreg('"'), '\n') end,
        },
      }

      -- dial setup: toggling boolean does not git-work 
      -- at lead works with numbers

      local augend = require("dial.augend")
      require("dial.config").augends:register_group{
        -- default augends used when no group name is specified
        default = {
          augend.integer.alias.decimal,   -- nonnegative decimal number (0, 1, 2, 3, ...)
          augend.integer.alias.hex,       -- nonnegative hex number  (0x01, 0x1a1f, etc.)
          augend.constant.alias.bool,    -- boolean value (true <-> false)
          -- augend.constant.alias.Bool,    -- boolean value (True <-> False)

          augend.integer.alias.decimal,
          augend.integer.alias.hex,
          augend.constant.new({
            elements = { "true", "false" },
            word = true,
            cyclic = true,
          }),
        },

        -- augends used when group with name `mygroup` is specified
        mygroup = {
          augend.integer.alias.decimal,
          augend.constant.alias.bool,    -- boolean value (true <-> false)
          augend.constant.alias.Bool,    -- boolean value (True <-> False)
        }
      }


     require('boole').setup({
        mappings = {
          increment = '<C-a>',
          decrement = '<C-x>'
        },
        -- User defined loops
        additions = {
          {'error', 'warn', 'info', 'debug', 'trace'},
          {'ERROR', 'WARN', 'INFO', 'DEBUG', 'TRACE'}
        },
        allow_caps_additions = {
          {'enable', 'disable'}
          -- enable → disable
          -- Enable → Disable
          -- ENABLE → DISABLE
        }
      })

    '';

    extraConfig = ''
      set nowrap
    '';
  };
}
