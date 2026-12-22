{ ... }:

{
  nixos.modules = { ... }: {
    # The account password unlocks the disk; the first-boot PAM hooks are done.
    aurora.firstboot.passwordHooks = false;
  };
}
