{
  flake.modules.homeManager.cli =
    {
      pkgs,
      ...
    }:
    {
      programs = {
        git = {
          enable = true;
          settings = {
            user = {
              name = "Daniel Kiss";
              email = "littlesnorrboy@gmail.com";
            };
            merge = {
              ours.driver = true;
              union.driver = true;
            };
            push.autoSetupRemote = true;
          };
          lfs.enable = true;
        };
        difftastic = {
          enable = true;
          options = {
            background = "dark";
            display = "inline";
          };
          git.enable = true;
        };
        lazygit = {
          enable = true;
          enableZshIntegration = true;
          enableNushellIntegration = true;
          settings = {
            update.method = "never";
            gui = {
              nerdFontsVersion = "3";
            };
            git = {
              log = {
                showWholeGraph = false;
              };
              diffRenderers = [
                {
                  command = "${pkgs.difftastic}/bin/difft --color=always";
                  type = "extDiff";
                }
              ];
            };
          };
        };
        gh = {
          enable = true;
          settings = {
            editor = "nvim";
          };
          extensions = with pkgs; [
            gh-dash
            gh-stack
          ];
        };
        gh-dash = {
          enable = true;
          settings = {
            smartFilteringAtLaunch = false;
            pager = {
              diff = "${pkgs.delta}/bin/delta -s --paging always";
            };
          };
        };
        mergiraf = {
          enable = true;
          enableGitIntegration = true;
        };
      };
    };
}
