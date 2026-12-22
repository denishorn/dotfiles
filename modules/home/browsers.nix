{ ... }:

{
  home.modules = { config, lib, pkgs, ... }:
    let
      outOfStore = path: config.lib.file.mkOutOfStoreSymlink path;
      dotfiles = "${config.home.homeDirectory}/dotfiles";
      heliumPrefs = pkgs.writeText "helium-prefs.json" (builtins.toJSON {
        helium.browser = {
          layout = 2; # vertical tabs
          vertical_right_aligned = false;
        };
        vertical_tabs.expand_on_hover = false;
        browser.theme = {
          color_scheme2 = 2; # dark
          color_variant2 = 2; # neutral Material variant
        };
      });
    in
    {
      # Waterfox uses a fixed writable profile (passed by the Nix wrapper).
      # Only the ricing files are links; prefs.js/cookies stay user-owned.
      home.file = {
        ".local/share/waterfox/profile/user.js".source =
          outOfStore "${dotfiles}/config/waterfox/user.js";
        ".local/share/waterfox/profile/chrome/userChrome.css".source =
          outOfStore "${dotfiles}/config/waterfox/chrome/userChrome.css";
        ".local/share/waterfox/profile/chrome/matugen.css".source =
          outOfStore "${config.home.homeDirectory}/.local/state/matugen/browser/colors.css";
      };

      # Helium stores per-profile prefs in a mutable JSON file. Merge only the
      # keys we own, preserving everything else the browser wrote.
      home.activation.heliumPrefs = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
        prefs="${config.home.homeDirectory}/.config/net.imput.helium/Default/Preferences"
        mkdir -p "$(dirname "$prefs")"
        if [ ! -s "$prefs" ]; then printf '{}\n' > "$prefs"; fi
        tmp="$(mktemp)"
        if ${pkgs.jq}/bin/jq --slurp '.[0] * .[1]' "$prefs" ${heliumPrefs} > "$tmp"; then
          mv "$tmp" "$prefs"
        else
          rm -f "$tmp"
        fi
      '';
    };
}
