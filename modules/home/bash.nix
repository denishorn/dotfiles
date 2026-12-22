{ ... }:

{
  home.modules = { ... }: {
    # Keep Home Manager's shell bootstrap (session variables) while sourcing
    # the NixOS-wide interactive config (aliases, zoxide, fzf) from /etc/bashrc.
    programs.bash = {
      enable = true;
      bashrcExtra = ''
        if [ -r /etc/bashrc ]; then . /etc/bashrc; fi
      '';
    };
  };
}
