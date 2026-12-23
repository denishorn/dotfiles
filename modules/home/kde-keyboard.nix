{ ... }:

{
  home.modules = { ... }: {
    xdg.configFile."kxkbrc".text = ''
      [Layout]
      DisplayNames=,
      LayoutList=us,ru
      Model=pc104
      Options=grp:menu_toggle
      Use=true
      VariantList=,
    '';
  };
}
