{inputs, ...}: {
  flake.modules.nixos.shell = {
    programs.zsh.enable = true;
    programs.starship.enable = true;

    home-manager.sharedModules = [inputs.self.modules.homeManager.shell];
  };

  flake.modules.darwin.shell = {
    # Create /etc/zshrc that loads the nix-darwin environment.
    programs.zsh.enable = true; # default shell on catalina

    home-manager.sharedModules = [inputs.self.modules.homeManager.shell];
  };

  flake.modules.homeManager.shell = {lib, ...}: {
    programs.zsh = {
      enable = true;
      enableCompletion = true;
      syntaxHighlighting.enable = true;
      initContent = lib.mkMerge [
        (lib.mkOrder 790 ''
          plugins=(git sudo docker)
        '')
        (lib.mkOrder 1190 ''
          if [ -n "$REX_BIN_DIR" ]; then
            export PATH="$REX_BIN_DIR:$PATH"
          fi
          if [ -d "$HOME/.local/bin" ]; then
            export PATH="$HOME/.local/bin:$PATH"
          fi
          if [ -z "$GH_TOKEN" ] && (( $+commands[gh] )); then
            _gh_token="$(gh auth token 2>/dev/null)"
            [ -n "$_gh_token" ] && export GH_TOKEN="$_gh_token"
            unset _gh_token
          fi
        '')
      ];
      oh-my-zsh = {
        enable = true;
        plugins = [];
      };
      # Set up Homebrew environment for login shells
      profileExtra = ''
        # Homebrew
        if [[ -x /opt/homebrew/bin/brew ]]; then
          eval "$(/opt/homebrew/bin/brew shellenv)"
        fi
      '';
    };

    programs.nushell = {
      enable = true;
      loadSessionVariables = true;
    };

    programs.starship = {
      enable = true;
      enableZshIntegration = true;
      enableNushellIntegration = true;
    };

    programs.zoxide = {
      enable = true;
      enableZshIntegration = true;
      enableNushellIntegration = true;
    };

    programs.direnv = {
      enable = true;
      enableZshIntegration = true;
      enableNushellIntegration = true;
      nix-direnv.enable = true;
    };

    # After ~/.cargo/bin from the devtools feature, whatever the import order.
    home.sessionPath = lib.mkAfter [
      "$HOME/.local/bin"
    ];
  };
}
