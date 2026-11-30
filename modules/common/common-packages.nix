{
  flake.modules.nixos.common =
    {
      pkgs,
      features,
      username,
      ...
    }:
    let
      inherit (pkgs.lib.lists) optionals;
    in
    {
      users.users.${username}.packages =
        with pkgs;
        [
          perf
          # quickly fire up VMs
          quickemu
          # nix linter
          statix
          # manages the nix inputs
          tack
        ]
        ++ optionals features.enableGui (
          with pkgs;
          [
            hotspot # perf GUI
            betterlockscreen
            thunar
            okteta
            # niri
            wl-clipboard
            xwayland-satellite
            swaylock
            brightnessctl
            gradia
            # run gui apps over ssh
            # usage: waypipe ssh ...
            waypipe
          ]
        )
        ++ optionals features.enableGamedev [
          pkgs.renderdoc
        ];
    };
}
