{ lib, pkgs, pkgs-unstable, ... }:

let
  qnapi = import ./qnapi.nix { inherit pkgs; };
in
{
  imports = [
    ./emacs.nix
    ./vscode.nix
    ./agents.nix
  ];

  nixpkgs.config.allowUnfree = true;

  # Let Home Manager install and manage itself.
  programs.home-manager.enable = true;

  # Home Manager needs a bit of information about you and the
  # paths it should manage.
  home.username = "lukasz";

  # This value determines the Home Manager release that your
  # configuration is compatible with. This helps avoid breakage
  # when a new Home Manager release introduces backwards
  # incompatible changes.
  #
  # You can update Home Manager without changing this value. See
  # the Home Manager release notes for a list of state version
  # changes in each release.
  home.stateVersion = "26.05";
  home.packages = with pkgs; [
    awscli2
    azure-cli
    buf
    cachix
    dotfiles
    eksctl
    f3
    ffmpeg
    fluxcd
    fortune
    gh
    git-crypt
    #git-remote-gcrypt
    google-cloud-sdk
    gnugrep
    htop
    jq
    k9s
    kubectl
    kubelogin
    kubernetes-helm
    metals
    nil
    nixpkgs-fmt
    nodejs_24
    typescript-language-server
    ollama
    openvpn
    pass
    plantuml
    qnapi
    ripgrep
    sbt-extras
    signal-export
    silver-searcher-ng #ag
    tldr
    typescript
    vim
    x264
    yq
  ];

  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
  };

  nix = {
    package = pkgs.nix;
    settings = {
      substituters = [
        "https://cache.nixos.org/"
        "https://nix-community.cachix.org"
        "https://lukasz-golebiewski-home.cachix.org"
        "https://cache.iog.io"
        "https://devenv.cachix.org"
      ];
      trusted-public-keys = [
        "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY="
        "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
        "lukasz-golebiewski-home.cachix.org-1:oroQLUpUfWrZjuodfgUchHYHITAZoZ15hbioIEyF6VY="
        "hydra.iohk.io:f/Ea+s+dFdN+3Y/G+FDgSq+a5NEWhJGzdjvKNGv0/EQ="
        "devenv.cachix.org-1:w1cLUi8dv3hnoSPGAuibQv+f9TZLr6cv/Hm9XgU50cw="
      ];
      experimental-features = [ "nix-command" "flakes" ];
    };
    gc = {
      automatic = true;
      dates = "weekly";
      options = "--delete-older-than 14d";
    };
  };

  home.sessionVariables = {
    # Empty alternate-editor starts a daemon if none is running.
    EDITOR = "emacsclient --alternate-editor=";
    VISUAL = "emacsclient --alternate-editor=";
  };

  programs.starship = {
    enable = true;
    # Add any custom starship settings here if desired
  };

  programs.zsh = {
    enable = true;
    autocd = true;
    autosuggestion.enable = true;
    enableCompletion = true;
    initContent = ''
      export PATH="$HOME/.local/bin:$PATH"
    '';
    shellAliases = {
      "du." = "du -d 1 -h";
      "myffmpeg-old" = "f(){ffmpeg -i $1 -c:v libx264 -crf 23 $2;}; f";
      "myffmpeg" = "f(){ffmpeg -i $1 -c:v vp9 -crf 23 $2;}; f";
      "k" = "kubectl";
      "kns" = "k config view --minify --output 'jsonpath={..namespace}'";
      "antigravity" = "agy";
      "nixfmt" = "nixpkgs-fmt *.nix";
    };
    plugins = [
      {
        name = "you-should-use";
        src = pkgs.fetchFromGitHub {
          owner = "MichaelAquilina";
          repo = "zsh-you-should-use";
          rev = "1.7.3";
          sha256 = "/uVFyplnlg9mETMi7myIndO6IG7Wr9M7xDFfY1pG5Lc=";
        };
      }
      {
        name = "history-search-multi-word";
        src = pkgs.fetchFromGitHub {
          owner = "zdharma-continuum";
          repo = "history-search-multi-word";
          rev = "458e75c";
          sha256 = "6B8uoKJm3gWmufsnLJzLEdSm1tQasrs2fUmS0pDsdMw=";
        };
      }
      {
        name = "nix-zsh-completions";
        src = pkgs.fetchFromGitHub {
          owner = "nix-community";
          repo = "nix-zsh-completions";
          rev = "6a1bfc0";
          sha256 = "aXetjkl5nPuYHHyuX59ywXF+4Xg+PUCV6Y2u+g18gEk=";
        };
      }
    ];
    oh-my-zsh = {
      enable = true;
      plugins = [
        "emacs"
        "git"
      ];
      # Prompt is Starship; an OMZ theme would fight it.
      theme = "";
    };
  };

  programs.bat.enable = true;

  programs.fzf = {
    enable = true;
    enableZshIntegration = true;
    defaultCommand = "rg --files --hidden --glob '!.git/*'";
  };

  programs.zoxide = {
    enable = true;
    enableZshIntegration = true;
  };

  programs.tmux.enable = true;
  programs.tmux.plugins = with pkgs; [
    tmuxPlugins.sensible
    tmuxPlugins.resurrect
    tmuxPlugins.yank
    tmuxPlugins.copycat
    {
      plugin = tmuxPlugins.continuum;
      extraConfig = "set -g @continuum-restore 'off'";
    }
  ];
  programs.tmux.extraConfig = ''
    set -g prefix ^a
    set -g terminal-overrides 'xterm*:smcup@:rmcup@'
    unbind %
    #bind | split-window -h
    #bind - split-window -v
    bind N break-pane
    # Set status bar
    set -g status-bg black
    set -g status-fg white
    # Highlight active window
    set-window-option -g window-status-current-style bg=blue

    # Set window notifications
    setw -g monitor-activity on
    set -g visual-activity on

    # Automatically set window title
    setw -g automatic-rename

    bind | split-window -h -c '#{pane_current_path}'  # Split panes horizontal
    bind - split-window -v -c '#{pane_current_path}'  # Split panes vertically

    # pane movement
    bind-key j command-prompt -p "join pane from:"  "join-pane -s '%%'"
    bind-key s command-prompt -p "send pane to:"  "join-pane -t '%%'"

    set-window-option -g mode-keys vi
  '';

  programs.git = {
    enable = true;
    settings = {
      user = {
        email = "lukasz.golebiewski@gmail.com";
        name = "Łukasz Gołębiewski";
      };
      github = { user = "lukasz-golebiewski"; };
      merge = { conflictstyle = "diff3"; };
    };
    signing.key = "3A04B66138A452AD9190A989C4F0E4E500C5DA8B";
    signing.signByDefault = false;
    ignores = [
      "*/tmp/*"
      ".DS_Store"
      ".direnv/"
      ".idea/"
      "*.swp"
      ".claude/"
    ];
  };

  # GnuPG 2.4 cannot create Kyber subkeys. This package is 2.5 from nixpkgs-unstable.
  # guiSupport is off on Linux, so the agent would have no pinentry and would
  # need a handwritten gpg-agent.conf. Darwin already defaults it on.
  programs.gpg = {
    enable = true;
    package = pkgs-unstable.gnupg_25_experimental.override { guiSupport = true; };
  };

  programs.ssh = {
    enable = true;
    enableDefaultConfig = false;
    settings."*" = {
      # Portable OpenSSH (Nix git) rejects Apple's UseKeychain; emit this
      # first so that directive is ignored instead of aborting the client.
      IgnoreUnknown = "UseKeychain";
      AddKeysToAgent = "yes";
      IdentityFile = "~/.ssh/id_rsa";
    };
  };

  home.activation.sshDirPermissions = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    if [ -d "$HOME/.ssh" ]; then
      $DRY_RUN_CMD chmod 700 "$HOME/.ssh"
    fi
    if [ -f "$HOME/.ssh/id_rsa" ]; then
      $DRY_RUN_CMD chmod 600 "$HOME/.ssh/id_rsa"
    fi
  '';

}
