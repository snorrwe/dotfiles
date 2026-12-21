{
  flake.modules.homeManager.linux =
    {
      pkgs,
      host,
      ...
    }:
    let
      inherit (pkgs.lib.lists) optionals;
    in
    {
      programs.topgrade = {
        enable = true;
        package = pkgs.topgrade;
        settings = {
          commands = builtins.listToAttrs (
            optionals (host != "agent") [
              {
                name = "Agent Box update";
                value = "agent-box --no-cwd -- topgrade";
              }
            ]
          );
          misc = {
            assume_yes = true;
            cleanup = true;
            disable = [
              "system"
              "nix"
              "home_manager"
              "rustup"
              "tailscale"
              "git_repos"
            ]
            ++ optionals (host != "agent") [
              "pi"
              "claude_code"
              "claude_code_plugins"
              "codex"
              "cursor"
              "cursor_agent"
            ];
            pre_sudo = false;
            notify_end = "always";
          };
        };

      };
    };
}
