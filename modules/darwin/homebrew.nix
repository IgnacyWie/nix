{ lib, ... }:

{
  homebrew = {
    enable = true;

    onActivation = {
      autoUpdate = false;
      upgrade = false;
      # "zap" invokes `brew bundle --cleanup`, a flag removed in Homebrew 7.x,
      # which aborts the whole activation. "none" keeps rebuilds working; unlisted
      # formulae/casks are no longer auto-removed. Revert once nix-darwin targets
      # Homebrew's `brew bundle cleanup` subcommand.
      cleanup = "none";
    };

    taps = [
      "homebrew-zathura/zathura"
      "koekeishiya/formulae"
      "yqrashawn/goku"
    ];

    brews = [
      "goku"
      "libpq"
      "nzbget"
      "opentofu"
      # Goku depends on joker, but Homebrew bundle cleanup can try to remove
      # an old tapped joker keg before it has reconciled Goku's dependency.
      # Keep joker explicit so apply-gamma cleanup stays dependency-safe.
      "joker"
      "mas"
      "nvm"
    ];

    casks = [
      "anki"
      "wispr-flow"
      "linear" # Task management tool for software development teams. I use it to manage my personal tasks and projects.
      "monitorcontrol" # Tool for controlling external monitor brightness, contrast, and volume. Useful for my 49 Inch LG Ultrawide.
      "displaylink" # Tool for using DisplayLink USB graphics adapters. Required for my 49 Inch LG Ultrawide.
      "jordanbaird-ice" # Tool for hiding unused things from the menu bar
      "ghostty"
      "google-chrome"
      "hammerspoon"
      "handy"
      "karabiner-elements"
      "keka" # Faster and more powerful alternative to the built-in Archive Utility for extracting compressed files.
      "loom"
      "orbstack" # Docker alternative for Apple Silicon, with better performance and native support for Apple Silicon.
      "pearcleaner"
      "qutebrowser"
      "raycast"
      "sf-symbols"
      "spotify"
      "telegram"
      "tailscale-app"
      "zen"
      "firefox@developer-edition"
      "onlyoffice" # Open-source office suite, good for editing documents created in Microsoft Office.
    ];

    masApps = {
      Bitwarden = 1352778147;
      Flighty = 1358823008;
      Amphetamine = 937984704;
      WhatsApp = 310633997;
    };

    extraConfig = ''
      brew "homebrew-zathura/zathura/girara", trusted: true
      brew "homebrew-zathura/zathura/synctex", trusted: true
      brew "homebrew-zathura/zathura/zathura", trusted: true
      brew "homebrew-zathura/zathura/zathura-pdf-poppler", trusted: true
      brew "koekeishiya/formulae/yabai", trusted: true
      brew "koekeishiya/formulae/skhd", trusted: true
    '';
  };

  system.activationScripts.postActivation.text = lib.mkAfter ''
    zathura_prefix="/opt/homebrew/opt/zathura"
    zathura_poppler_plugin="/opt/homebrew/opt/zathura-pdf-poppler/libpdf-poppler.dylib"

    if [ -e "$zathura_poppler_plugin" ]; then
      mkdir -p "$zathura_prefix/lib/zathura"
      ln -sfn "$zathura_poppler_plugin" "$zathura_prefix/lib/zathura/libpdf-poppler.dylib"
    fi

    if [ -x /opt/homebrew/bin/brew ] && /opt/homebrew/bin/brew list --formula libpq >/dev/null 2>&1; then
      /opt/homebrew/bin/brew link --force libpq
    fi
  '';
}
