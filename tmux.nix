{ config, pkgs, ... }:

{

  programs = {
    tmux = {
      enable = true;
      # customPaneNavigationAndResize = true;
      baseIndex = 1;
      clock24 = true;
      disableConfirmationPrompt = false;
      historyLimit = 10000;
      mouse = true;
      # prefix = "C-Space";
      keyMode = "vi";
      newSession = true; # Automatically spawn a new session if trying to attach and none are running
      resizeAmount = 10;
      sensibleOnTop = true;
      shell = "${pkgs.zsh}/bin/zsh";
      plugins = with pkgs; [
        # tmuxPlugins.power-theme
        # tmuxPlugins.tmux-colors-solarized
        tmuxPlugins.onedark-theme
        tmuxPlugins.vim-tmux-navigator
        tmuxPlugins.yank
      ];
      extraConfig = ''
        # set Terminal to 24Bit color if supported:
        set-option -sa terminal-overrides ",xterm*:Tc"
        set -g pane-border-status top
        set -g pane-border-format '#{pane_index} "#{pane_title}"'

        # Shift Alt vim keys to switch windows
        bind -n M-H previous-window
        bind -n M-L next-window

        # Bind pane navigation o Ctrl+Alt+hjkl
        unbind -n C-h
        unbind -n C-j
        unbind -n C-k
        unbind -n C-l
        bind -n C-M-h select-pane -L
        bind -n C-M-j select-pane -D
        bind -n C-M-k select-pane -U
        bind -n C-M-l select-pane -R

        bind -n C-M-z resize-pane -Z

        # bind-key S-C-M-h if-shell "tmux display-message -p '#{pane_at_left}' | grep -q 0" "select-pane -m ; select-pane -L ; swap-pane ; select-pane -M ; select-pane -L"
        # bind-key S-C-M-l if-shell "tmux display-message -p '#{pane_at_right}' | grep -q 0" "select-pane -m ; select-pane -R ; swap-pane ; select-pane -M ; select-pane -R"
        # bind-key S-C-M-k if-shell "tmux display-message -p '#{pane_at_top}' | grep -q 0" "select-pane -m ; select-pane -U ; swap-pane ; select-pane -M ; select-pane -U"
        # bind-key S-C-M-j if-shell "tmux display-message -p '#{pane_at_bottom}' | grep -q 0" "select-pane -m ; select-pane -D ; swap-pane ; select-pane -M ; select-pane -D"

        # Move (swap) the active pane left/right/up/down
        bind-key -n M-S-Left swap-pane -t '{left-of}'
        bind-key -n M-S-Right swap-pane -t '{right-of}'
        bind-key -n M-S-Up swap-pane -t '{up-of}'
        bind-key -n M-S-Down swap-pane -t '{down-of}'



        # Open panes in current directory
        bind '"' split-window -v -c "#{pane_current_path}"
        bind  %  split-window -h -c "#{pane_current_path}"
        bind-key -n C-M-o split-window -v -c "#{pane_current_path}"
        bind-key -n C-M-e split-window -h -c "#{pane_current_path}"

        # vim keybindings for copy mode
        bind-key -T copy-mode-vi v   send-keys -X begin-selection
        bind-key -T copy-mode-vi C-v send-keys -X rectangle-toggle
        bind-key -T copy-mode-vi y   send-keys -X copy-selection-and-cancel

        # Point $SSH_AUTH_SOCK to a symlinked persistent location:
        set-environment -g 'SSH_AUTH_SOCK' ~/.ssh/ssh_auth_sock
      '';
    };
  };
}
