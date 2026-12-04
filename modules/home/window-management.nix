{
  config,
  lib,
  ...
}:

let
  homeDirectory = config.home.homeDirectory;
  karabinerJsonSeed = ../../config/karabiner/karabiner.json;
  karabinerJsonPath = "${config.xdg.configHome}/karabiner/karabiner.json";
  windowManagerEnvironment = {
    HOME = homeDirectory;
    PATH = "/opt/homebrew/bin:/run/current-system/sw/bin:${homeDirectory}/.local/bin:/usr/bin:/bin:/usr/sbin:/sbin";
    SHELL = "/bin/zsh";
  };
  windowManagerKeepAlive = {
    Crashed = true;
    SuccessfulExit = false;
  };
in

{
  home.activation.generateKarabinerJson = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    goku_bin="/opt/homebrew/bin/goku"
    if [ ! -x "$goku_bin" ]; then
      if command -v goku >/dev/null 2>&1; then
        goku_bin="$(command -v goku)"
      else
        printf 'error: goku is required to generate karabiner.json from karabiner.edn\n' >&2
        exit 1
      fi
    fi

    run mkdir -p ${lib.escapeShellArg "${config.xdg.configHome}/karabiner"}
    if [ -L ${lib.escapeShellArg karabinerJsonPath} ]; then
      run rm ${lib.escapeShellArg karabinerJsonPath}
    fi

    run install -m 0644 ${karabinerJsonSeed} ${lib.escapeShellArg karabinerJsonPath}
    run env HOME=${lib.escapeShellArg config.home.homeDirectory} \
      GOKU_EDN_CONFIG_FILE=${lib.escapeShellArg "${config.xdg.configHome}/karabiner.edn"} \
      "$goku_bin"
  '';

  xdg.configFile = {
    "karabiner.edn".source = ../../config/karabiner.edn;
    "karabiner/assets/complex_modifications/1709730136.json".source =
      ../../config/karabiner/assets/complex_modifications/1709730136.json;
    "karabiner/assets/complex_modifications/zathura_cmd_q.json".source =
      ../../config/karabiner/assets/complex_modifications/zathura_cmd_q.json;

    "skhd/skhdrc".source = ../../config/skhd/skhdrc;

    "yabai/yabairc" = {
      executable = true;
      source = ../../config/yabai/yabairc;
    };
  };

  launchd.agents = {
    "com.koekeishiya.skhd" = {
      enable = true;
      config = {
        ProgramArguments = [
          "/opt/homebrew/bin/skhd"
          "-c"
          "${config.xdg.configHome}/skhd/skhdrc"
        ];
        EnvironmentVariables = windowManagerEnvironment;
        KeepAlive = windowManagerKeepAlive;
        Label = "com.koekeishiya.skhd";
        Nice = -20;
        ProcessType = "Interactive";
        RunAtLoad = true;
        StandardOutPath = "${homeDirectory}/Library/Logs/skhd-launchd.log";
        StandardErrorPath = "${homeDirectory}/Library/Logs/skhd-launchd.log";
      };
    };

    "com.asmvik.yabai" = {
      enable = true;
      config = {
        ProgramArguments = [
          "/opt/homebrew/bin/yabai"
          "-c"
          "${config.xdg.configHome}/yabai/yabairc"
        ];
        EnvironmentVariables = windowManagerEnvironment;
        KeepAlive = windowManagerKeepAlive;
        Label = "com.asmvik.yabai";
        Nice = -20;
        ProcessType = "Interactive";
        RunAtLoad = true;
        StandardOutPath = "${homeDirectory}/Library/Logs/yabai-launchd.log";
        StandardErrorPath = "${homeDirectory}/Library/Logs/yabai-launchd.log";
      };
    };
  };
}
