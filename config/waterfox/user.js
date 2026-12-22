// Waterfox profile defaults (applied on every start).
// The profile itself is launched with --profile by the Nix wrapper, so these
// files live at a fixed, writable path outside the Nix store.

// Load chrome/userChrome.css (already locked true in Waterfox, kept explicit).
user_pref("toolkit.legacyUserProfileCustomizations.stylesheets", true);

// Vertical tabs (Waterfox 6.7 / Gecko 153 sidebar).
user_pref("sidebar.revamp", true);
user_pref("sidebar.verticalTabs", true);
user_pref("sidebar.visibility", "always-show");
user_pref("sidebar.position_start", true);
user_pref("sidebar.main.tools", "history,bookmarks,opentabs");
user_pref("browser.tabs.verticalTabs.tree.enabled", true);
user_pref("browser.tabs.verticalTabs.tree.autoCollapse.onSelect", false);

// Follow the dark Material You look.
user_pref("browser.theme.waterfox.mode", "dark");
user_pref("layout.css.prefers-color-scheme.content-override", 0);

// Keep the page content opaque; glass is applied to chrome + compositor.
user_pref("browser.tabs.allow_transparent_browser", false);
