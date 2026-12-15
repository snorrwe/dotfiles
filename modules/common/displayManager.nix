{
  flake.modules.nixos.common = { lib, ... }: {
    services.displayManager.ly = {
      enable = true;
      # Workaround to
      #                    error: attribute 'tty' missing
      #        at /nix/store/vgmdc5mrvn9byp027m0pyj4rixgciw5r-source/nixos/modules/services/display-managers/ly.nix:231:41:
      #           230|           StandardInput = "tty";
      #           231|           TTYPath = "/dev/tty${toString finalConfig.tty}";
      #              |                                         ^
      #           232|           TTYReset = "yes";
      # ╺━ Exited with 1 Nix error(s) after 5s
      # Error: Command exited with status ExitStatus(Exited(1))
      settings.tty = lib.mkDefault 1;
    };
  };
}
