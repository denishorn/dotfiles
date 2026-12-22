{ ... }:

{
  home.modules = { ... }: {
    xdg.configFile."kxkbrc".text = ''
      [Layout]
      DisplayNames=,
      LayoutList=us,ru
      Model=pc104
      Options=grp:alt_shift_toggle
      Use=true
      VariantList=,
    '';
  };
}
