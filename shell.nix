{ config, pkgs, ... }:

{
  home.packages = with pkgs; [
    oh-my-posh
    zsh-fzf-tab
  ];


  programs = {
    
    oh-my-posh = {
      enable = true;
      # settings = builtins.fromJSON (builtins.unsafeDiscardStringContext (builtins.readFile "${config.home.homeDirectory}/.config/my-posh-theme.json"));
      settings = builtins.fromJSON (builtins.unsafeDiscardStringContext (builtins.readFile "${config.home.homeDirectory}/.config/home-manager/dotfiles/posh-theme-zen.json"));
    };

    dircolors.enable = true;
    
    ### ls deluxe
    lsd = {
      enable = true;
      colors = {
        date = {
          hour-old = "#9DBAF2";                  # Default = 40
          day-old = "#9DBAF2";                   # Default = 42
          older = "#9DBAF2";
        };
      };
      enableZshIntegration = true;
      settings = {
        date = "+%Y-%m-%d %H:%M";
      };
    };

    ### The better "ls"
    eza = {
      enable = false; # disabled due to lack of autocomplete directory
      colors = "auto";
      enableZshIntegration = true;
      icons = "auto";
      git = true;
      extraOptions = [
        "--group-directories-first"
        "--time-style=+%Y-%m-%d %H:%M"
      ];
    };

    fzf = {
      enable = true;
      tmux = {
        enableShellIntegration = true;
        shellIntegrationOptions= [ "-d 40% -p" ];
      };
    };

    ### The better "cd"..
    zoxide = {
      enable = true;
    };

    bash = {
      enable = false;
      enableCompletion = true;
      historyControl = [ "erasedups" "ignoredups" "ignorespace" ];
      initExtra = ''
        # eval "$(oh-my-posh init bash)"
      '';
      shellAliases = {
        cd = "z";
        e = "exit";
        ga = "git add";
        gp = "git push";
        gpu = "git push upstream";
        gst = "git status";
        h3 = "helm";
        k = "kubectl";
        lD = "eza -lD";
        lS = "eza -l -ssize";
        lT = "eza -l -snewest";
        la = "eza -la";
        ll = "eza -l";
        ns  = "switch ns";
        update = "home-manager switch";
        wp = "watch kubectl get po";
        ws  = "cd ~/workspace/";
        ws3 = "cd ~/workspace/k3s";
        wsa = "cd ~/workspace/ansible";
        wsh = "cd ~/workspace/homelab";
      };
    };

    kubecolor = {
      enable = true;
      enableAlias = true;
    };

    powerline-go = {
      enable = false;
      modules = [ "venv" "cwd" "perms" "git" "exit" "root" "kube" ];
      settings = { theme = "solarized-dark16"; };
      newline = true;
    };

    zsh = {
      enable = true;
      autocd = true;
      autosuggestion.enable = true;
      completionInit = "autoload -Uz compinit";

      history = {
        extended = true;
        ignoreAllDups = true;
        ignoreSpace = true;
      };     historySubstringSearch.enable = true;

      initContent = ''
        # if fzf-tab had to be installed by hand, because nix could not compile it due to an too old glibc, take this:
        test -f $HOME/bin/fzf-tab/fzf-tab.plugin.zsh && source $HOME/bin/fzf-tab/fzf-tab.plugin.zsh || source ${pkgs.zsh-fzf-tab}/share/fzf-tab/fzf-tab.plugin.zsh
        source <(kubectl completion zsh)
        compdef kubecolor=kubectl
        zstyle ':fzf-tab:complete:z:*' fzf-preview 'ls -1 $realpath'  # dir preview
        zstyle ':fzf-tab:complete:__zoxide_z:*' fzf-preview 'ls --color $realpath'
        #zstyle ':omz:plugins:iterm2 shell-integration yes'
        source $HOME/.nix-profile/etc/profile.d/nix.sh
        source $HOME/.config/home-manager/scripts/set-kubeconfig.sh # script for managing kube configs in multiple files
      '';

      sessionVariables = {
        # These variables get exported
        NIXPKGS_ALLOW_UNFREE=1;
      };

      localVariables = {
        PYENV="$HOME/.pyenv";
        PATH="$HOME/.pyenv/bin:$HOME/.nix-profile/bin:/usr/local/bin:$HOME/.krew/bin:$PATH:$HOME/workspace/homelab/automation:$HOME/.config/home-manager/scripts:$HOME/.omlx/bin/:$HOME/.opencode/bin";
        PAGER="nvimpager";
      };

      prezto = {
        # configuration framework for zsh
        enable = true;
        caseSensitive = false;
      }; 

      syntaxHighlighting.enable = true;
      shellAliases = {
        cd = "z";
        e = "exit";
        h3 = "helm";
        ns  = "switch ns";
        lS = "lsd -lSr";
        lT = "lsd -ltr";
        update = "home-manager switch";
        wp = "watch kubectl get po";
        ws  = "cd ~/workspace/";
        ws3 = "cd ~/workspace/k3s";
        wsa = "cd ~/workspace/ansible";
        wsh = "cd ~/workspace/homelab";
        fa  = "aerospace list-windows --all | fzf --bind 'enter:execute(bash -c \"aerospace focus --window-id {1}\")+abort'"; # find application
      };

      zplug = {
        enable = true;
        plugins = [
          # { name = "plugins/eza"; tags = [ "from:oh-my-zsh" ]; }
          { name = "plugins/git"; tags = [ "from:oh-my-zsh" ]; }
          { name = "plugins/kubectl"; tags = [ "from:oh-my-zsh" ]; }
          { name = "plugins/iterm2"; tags = [ "from:oh-my-zsh" ]; }
        ];
      };
    };
  };
}
