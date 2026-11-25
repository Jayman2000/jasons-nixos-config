# SPDX-License-Identifier: CC0-1.0
# SPDX-FileCopyrightText: 2025–2026 Jason Yundt <jason@jasonyundt.email>
{
  flake,
  inputs,
  lib,
  perSystem,
  pkgs,
  ...
}:
{
  imports = [ inputs.steam-config-nix.nixosModules.default ];

  environment.systemPackages =
    let
      overrideAttrsFunc = finalAttrs: previousAttrs: {
        mesonFlags = (previousAttrs.mesonFlags or [ ]) ++ [
          "-Ddo_userdirs=enabled"
        ];
      };
      # TODO: This override won’t be necessary once we switch to a
      # version of Nixpkgs that has this pull request [1] merged into
      # it.
      #
      # [1]: <https://github.com/NixOS/nixpkgs/pull/430140>
      customVkquake = pkgs.vkquake.overrideAttrs overrideAttrsFunc;
    in
    [
      customVkquake
      pkgs.prismlauncher
      pkgs.vmtouch
    ];
  networking.firewall =
    let
      # editorconfig-checker-disable
      # See <https://www.iana.org/assignments/service-names-port-numbers/service-names-port-numbers.xhtml?search=26000>.
      # editorconfig-checker-enable
      portListForQuake = [ 26000 ];
    in
    {
      allowedTCPPorts = portListForQuake;
      allowedUDPPorts = portListForQuake;
    };
  programs.steam = {
    enable = true;
    protontricks.enable = true;

    config = {
      enable = true;
      defaultCompatTool = "proton-stable";
      displayRatesAsBits = false;

      apps."METAL GEAR & METAL GEAR 2: Solid Snake" =
        let
          buildSystem = pkgs.stdenv.buildPlatform.system;
          inherit (flake.crossOutputs.x86_64-windows.packages."${buildSystem}") mgshdfix;
          # TODO: Normally, I would create mg-and-mg2-solid-snake-mods using
          # pkgs.symlinkJoin, but I can’t in this situation because of this
          # Nixpkgs bug [1]. If we ever switch to a version of Nixpkgs where
          # that bug has been fixed, then we should switch to creating
          # mg-and-mg2-solid-snake-mods using pkgs.symlinkJoin.
          #
          # [1]: <https://github.com/NixOS/nixpkgs/issues/596699>
          mg-and-mg2-solid-snake-mods = pkgs.runCommand "mg-and-mg2-solid-snake-mods" {
            # TODO: if this works, explain it.
            __structuredAttrs = true;

            paths = [
              mgshdfix
              perSystem.self.mg1-mg2-restored-audio-mod
              "${perSystem.self.save-menu-sprite-change-msx}/OG Foxhound"
            ];
            nativeBuildInputs = [ pkgs.lndir ];
          } ''
            mkdir -- "$out"
            cd -- "$out"
            for path in "''${paths[@]}"
            do
              lndir -- "$path"
            done
          '';
        in
        {
          id = 2131680;
          dllOverrides = mgshdfix.dllOverrides;
          files.game.place = {
            mods = {
              source = mg-and-mg2-solid-snake-mods;
              target = ".";
            };
            mgshdfixConfigFile = {
              source = ./mgshdfix-config-files/mg-and-mg2-solid-snake.settings;
              target = "plugins/MGSHDFix.settings";
            };
            # TODO: File a <https://www.nexusmods.com/metalgearandmetalgear2mc/mods/15> feature request asking for there to be a way to download it without using Nexus Mods.
            # TODO: File a <https://www.nexusmods.com/metalgearandmetalgear2mc/mods/2> feature request asking for there to be a way to download it without using Nexus Mods.
          };
          preHook = ''
            ${lib.strings.escapeShellArg (lib.meta.getExe perSystem.self.work-around-mgshdfix-bug)}
          '';
        };
    };
  };
  hardware.steam-hardware.enable = true;
}
