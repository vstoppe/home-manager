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
