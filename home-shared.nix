{ pkgs, inputs, ... }:

{
  home = {
    username = "vlryz";
    homeDirectory = "/home/vlryz";

    # This value determines the Home Manager release that your configuration is
    # compatible with. This helps avoid breakage when a new Home Manager release
    # introduces backwards incompatible changes.
    #
    # You should not change this value, even if you update Home Manager. If you do
    # want to update the value, then make sure to first check the Home Manager
    # release notes.
    stateVersion = "26.05"; # Please read the comment before changing.
    enableNixpkgsReleaseCheck = false;

    file = {
      ".config/powershell/Microsoft.PowerShell_profile.ps1".source = ./configs/powershell/Microsoft.PowerShell_profile.ps1;
      ".config/fastfetch".source = ./configs/fastfetch;
      ".config/bat".source = ./configs/bat;
      ".config/bc/bcrc".source = ./configs/bcrc;
      ".wgetrc".source = ./configs/wgetrc;
    };
  };

  programs = {
    home-manager.enable = true; # Let Home Manager install and manage itself.

    neovim = {
      enable = true;
      viAlias = true;
      vimAlias = true;
      vimdiffAlias = true;
      plugins = with pkgs.vimPlugins; [
        {
          plugin = nvim-lspconfig;
          config = builtins.readFile ./configs/nvim/plugin/lsp.lua;
          type = "lua";
        }
        {
          plugin = comment-nvim;
          config = "require(\"Comment\").setup()";
          type = "lua";
        }
        {
          plugin = vscode-nvim;
          config = "colorscheme vscode";
          type = "viml";
        }
        neodev-nvim
        nvim-cmp
        {
          plugin = nvim-cmp;
          config = builtins.readFile ./configs/nvim/plugin/cmp.lua;
          type = "lua";
        }
        {
          plugin = telescope-nvim;
          config = builtins.readFile ./configs/nvim/plugin/telescope.lua;
          type = "lua";
        }
        telescope-fzf-native-nvim
        cmp_luasnip
        cmp-nvim-lsp
        luasnip
        friendly-snippets
        lualine-nvim
        nvim-web-devicons
        vim-nix
        {
          plugin = (nvim-treesitter.withPlugins (p: [
            p.tree-sitter-bash
            p.tree-sitter-c
            p.tree-sitter-css
            p.tree-sitter-csv
            p.tree-sitter-html
            p.tree-sitter-javascript
            p.tree-sitter-json
            p.tree-sitter-kdl
            p.tree-sitter-kitty
            p.tree-sitter-lua
            p.tree-sitter-make
            p.tree-sitter-markdown
            p.tree-sitter-markdown_inline
            p.tree-sitter-nix
            p.tree-sitter-powershell
            p.tree-sitter-python
            p.tree-sitter-rasi
            p.tree-sitter-regex
            p.tree-sitter-scss
            p.tree-sitter-vim
            p.tree-sitter-yuck
            p.tree-sitter-zsh
          ]));
          config = builtins.readFile ./configs/nvim/plugin/treesitter.lua;
          type = "lua";
        }
      ];
      initLua = ''
        ${builtins.readFile ./configs/nvim/options.lua}
      '';
    };

    tmux = {
      enable = true;
      baseIndex = 1;
      clock24 = true;
      historyLimit = 20000;
      mouse = true;
      prefix = "C-Space";
      terminal = "screen-256color";
      plugins = with pkgs.tmuxPlugins; [
        sensible
        {
          plugin = tokyo-night-tmux;
          extraConfig = ''
            set -g @tokyo-night-tmux_show_battery_widget 1  # battery level
            set -g @tokyo-night-tmux_show_music 1           # now playing
            set -g @tokyo-night-tmux_show_path 1            # current path
            set -g @tokyo-night-tmux_show_hostname 1        # machine hostname
            set -g @tokyo-night-tmux_show_datetime 1        # 1 = enabled (default) | 0 = disabled
            set -g @tokyo-night-tmux_date_format DMY        # Day-Month-Year
            set -g @tokyo-night-tmux_time_format 24H        # 24-hour
          '';
        }
        vim-tmux-navigator
        yank
      ];
      extraConfig = ''
        # Vim style pane selection
        bind h select-pane -L
        bind j select-pane -D
        bind k select-pane -U
        bind l select-pane -R

        # Use Alt-arrow keys without prefix key to switch panes
        bind -n M-Left select-pane -L
        bind -n M-Right select-pane -R
        bind -n M-Up select-pane -U
        bind -n M-Down select-pane -D

        # Shift arrow to switch windows
        bind -n S-Left  previous-window
        bind -n S-Right next-window

        # Shift Alt vim keys to switch windows
        bind -n M-H previous-window
        bind -n M-L next-window

        # set vi-mode
        set-window-option -g mode-keys vi
        # keybindings
        bind-key -T copy-mode-vi v send-keys -X begin-selection
        bind-key -T copy-mode-vi C-v send-keys -X rectangle-toggle
        bind-key -T copy-mode-vi y send-keys -X copy-selection-and-cancel

        bind '"' split-window -v -c "#{pane_current_path}"
        bind % split-window -h -c "#{pane_current_path}"

        set -g status-interval 1 # now playing doesn't look great, updating once every 5 second
      '';
    };

    yt-dlp = {
      enable = true;
      extraConfig = ''
        -P home:"/home/vlryz/Downloads/"
        --audio-format "mp3"
        --remux-video "mp3>mp3/mp4"
        --sponsorblock-remove music_offtopic
        --yes-playlist
        -o "%(title)s.%(ext)s"
      '';
    };

    zsh = {
      enable = true;
      plugins = [
        {
          name = "zsh-nix-shell";
          src = pkgs.zsh-nix-shell;
          file = "share/zsh/plugins/zsh-nix-shell/nix-shell.plugin.zsh";
        }
        {
          name = "zsh-vi-mode";
          src = pkgs.zsh-vi-mode;
          file = "share/zsh-vi-mode/zsh-vi-mode.plugin.zsh";
        }
        {
          name = "zsh-autosuggestions";
          src = pkgs.zsh-autosuggestions;
          file = "share/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh";
        }
        {
          name = "zsh-syntax-highlighting";
          src = pkgs.zsh-syntax-highlighting;
          file = "share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh";
        }
      ];
      history = {
        size = 1000000;
        save = 1000000;
        append = true;
      };
      autocd = true;
      initContent = ''
        # Ensure suggestions are cleared on paste
        # This must be defined for zsh-autosuggestions
        ZSH_AUTOSUGGEST_CLEAR_WIDGETS+=(bracketed-paste)

        man() { LESS_TERMCAP_mb="[1;36m" LESS_TERMCAP_md="[1;36m" LESS_TERMCAP_me="[0m" LESS_TERMCAP_se="[0m" LESS_TERMCAP_so="[0;1m" LESS_TERMCAP_ue="[0m" LESS_TERMCAP_us="[4;1;32m" LESS_TERMCAP_mr="[7m" LESS_TERMCAP_mh="[2m" LESS_TERMCAP_ZN="[74m" LESS_TERMCAP_ZV="[75m" LESS_TERMCAP_ZO="[73m" LESS_TERMCAP_ZW="[75m" GROFF_NO_SGR=1 $(which -p man) $@ } # [0m Make man pages colorful

        zstyle ':completion:*' list-colors "''${(s.:.)LS_COLORS}" # colorful completion
        zstyle ':completion:*' menu select # show what is currently selected
        zstyle ':completion:*' matcher-list ''' 'm:{a-zA-Z}={A-Za-z}' 'r:|=*' 'l:|=* r:|=*' # makes completion case insensetive, preferring original case
        zstyle ':completion:*:z:*' file-patterns '*(-/):directories' '*::dirs'
        zmodload zsh/complist
        bindkey "''${terminfo[kcbt]}" reverse-menu-complete
        bindkey -M menuselect "''${terminfo[kcbt]}" reverse-menu-complete

        # History search when pressing up/down arrows
        autoload -U up-line-or-beginning-search
        autoload -U down-line-or-beginning-search
        zle -N up-line-or-beginning-search
        zle -N down-line-or-beginning-search
        bindkey -M emacs "^[[A" up-line-or-beginning-search
        bindkey -M viins "^[[A" up-line-or-beginning-search
        bindkey -M vicmd "^[[A" up-line-or-beginning-search
        bindkey -M emacs "^[[B" down-line-or-beginning-search
        bindkey -M viins "^[[B" down-line-or-beginning-search
        bindkey -M vicmd "^[[B" down-line-or-beginning-search

        autoload -Uz edit-command-line
        zle -N edit-command-line
        zvm_after_init(){ # zsh-vi-mode overrides these hotkeys if they are not here
          bindkey "^e" edit-command-line

          bindkey "^u" undo
          bindkey "^r" redo
        }

        bindkey " " magic-space

        autoload zmv

        alias -g NE='2>/dev/null'
        alias -g ND='>/dev/null'
        alias -g NUL='2>/dev/null >/dev/null'

        # Format prompt similar to agnoster theme (not using real theme because I only care about this small part)
        PROMPT='%K{black}%(?.. %F{red}✘%f)%(!. ⚡.)%(1j. %F{cyan}⚙%f.)%(!.%F{yellow}.) %n@%m %F{black}%K{blue} %~ %F{blue}%k%f '

        _precmd_title(){print -Pn "\e]0;[zsh] %n@%m: %~\a"}
        _preexec_title(){print -Pn "\e]0;[zsh] %n@%m: $2\a"}

        add-zsh-hook precmd _precmd_title
        add-zsh-hook preexec _preexec_title
      '';
      };
    };
}
