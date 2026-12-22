{ ... }:

let
  defaultWallpaper = ../../wallpapers/default.png;
in
{
  home.modules = { config, lib, pkgs, ... }:
    let
      themeApply = pkgs.writeShellApplication {
        name = "theme-apply";
        runtimeInputs = with pkgs; [
          matugen
          hyprpaper
          hyprland
          kitty
          procps
          coreutils
          util-linux
        ];
        text = ''
          state_dir="''${XDG_STATE_HOME:-$HOME/.local/state}"
          wallpaper_state="$state_dir/theme/wallpaper"
          mkdir -p "$(dirname "$wallpaper_state")"
          reload=1

          if [[ "''${1:-}" == "--seed" ]]; then
            reload=0
          fi

          if [[ "''${1:-}" == "--restore" || "''${1:-}" == "--seed" || $# -eq 0 ]]; then
            if [[ -s "$wallpaper_state" ]]; then
              wallpaper="$(<"$wallpaper_state")"
            else
              wallpaper="${defaultWallpaper}"
            fi
          else
            wallpaper="$(realpath "$1")"
            printf '%s\n' "$wallpaper" > "$wallpaper_state"
          fi

          if [[ ! -f "$wallpaper" ]]; then
            echo "theme-apply: wallpaper not found: $wallpaper" >&2
            exit 1
          fi

          matugen image "$wallpaper" -m dark -q

          if [[ $reload -eq 1 ]]; then
            # Hyprland: reload the compositor and (re)start hyprpaper with the
            # freshly templated config. Skipped when not inside a Hyprland session.
            if hyprctl version >/dev/null 2>&1; then
              pkill -x hyprpaper 2>/dev/null || true
              setsid -f hyprpaper -c "$state_dir/matugen/hyprpaper.conf" >/dev/null 2>&1 || true
              hyprctl reload >/dev/null 2>&1 || true
            fi

            # kitty picks up the templated include on SIGUSR1.
            pkill -SIGUSR1 kitty 2>/dev/null || true
          fi
        '';
      };
    in
    {
      xdg.configFile."matugen".source =
        config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/dotfiles/config/matugen";

      home.packages = [ themeApply ];

      # Seed ~/.local/state/matugen on activation so every app config has a
      # generated include to read before the first Hyprland login.
      home.activation.themeSeed =
        lib.hm.dag.entryAfter [ "writeBoundary" ] "$DRY_RUN_CMD ${themeApply}/bin/theme-apply --seed";
    };
}
