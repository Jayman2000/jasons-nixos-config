# SPDX-License-Identifier: CC0-1.0
# SPDX-FileCopyrightText: 2025 Jason Yundt <jason@jasonyundt.email>
{ inputs, ... }:
{
  config,
  lib,
  pkgs,
  ...
}:
{
  imports = [ inputs.plasma-manager.homeModules.plasma-manager ];
  programs.plasma = {
    enable = true;
    overrideConfig = true;

    workspace.lookAndFeel = "org.kde.breezedark.desktop";

    fonts =
      let
        defaultFontSettings = {
          family = "Noto Serif";
          pointSize = 10;
        };
      in
      {
        general = defaultFontSettings;
        fixedWidth = defaultFontSettings // {
          family = "Source Code Pro";
        };
        small = defaultFontSettings // {
          pointSize = 8;
        };
        toolbar = defaultFontSettings;
        menu = defaultFontSettings;
        windowTitle = defaultFontSettings;
      };
    input.keyboard.options = [ "compose:menu" ];
    session.general.askForConfirmationOnLogout = false;
    panels = [
      {
        widgets = [
          "org.kde.plasma.kickoff"
          "org.kde.plasma.pager"
          "org.kde.plasma.icontasks"
          "org.kde.plasma.systemtray"
          {
            digitalClock = {
              date = {
                enable = true;
                format = "isoDate";
              };
            };
          }
        ];
      }
    ];
    kwin.nightLight = {
      enable = true;
      mode = "times";
      time = {
        morning = "05:30";
        evening = "21:00";
      };
      transitionTime = 60;
    };
  };
  # Disable the Baloo file indexer.
  systemd.user.services.disableBaloo = {
    Install.WantedBy = [ "default.target" ];
    Unit = {
      Before = [ "default.target" ];
      Description = "Disable KDE file indexing";
    };
    Service.ExecStart =
      pkgs.resholve.writeScript "disable-baloo"
        {
          interpreter = lib.meta.getExe pkgs.bash;
          inputs = [ pkgs.kdePackages.baloo ];
          # TODO: Contribute to Nixpkgs or resholve so that this isn’t
          # necessary.
          execer = [
            "cannot:${lib.meta.getExe' pkgs.kdePackages.baloo "balooctl6"}"
          ];
        }
        ''
          set -o errexit -o nounset -o pipefail
          set -o xtrace

          balooctl6 disable
          balooctl6 purge
        '';
  };
}
