# SPDX-License-Identifier: CC0-1.0
# SPDX-FileCopyrightText: 2025–2026 Jason Yundt <jason@jasonyundt.email>
{
  description = "Tools for deploying NixOS the way that I do";
  inputs = {
    # TODO: Switch from using NixOS Unstable to using NixOS 26.11 after the
    # NixOS 26.11 branch-off has happened.
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    blueprint = {
      url = "github:numtide/blueprint";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        systems.follows = "jasons-nix-flake-style-guide/systems";
      };
    };
    jasons-nix-flake-style-guide = {
      # editorconfig-checker-disable
      # TODO: Switch back to using jasons-nix-flake-style-guide’s default
      # branch once the multiple-blueprints branch has been merged into
      # jasons-nix-flake-style-guide’s default branch.
      url = "git+https://codeberg.org/JasonYundt/jasons-nix-flake-style-guide.git?ref=refs/heads/multiple-blueprints";
      # editorconfig-checker-enable
      inputs = {
        blueprint.follows = "blueprint";
        nixpkgs.follows = "nixpkgs";
      };
    };
    systems.follows = "jasons-nix-flake-style-guide/systems";
    disko = {
      # TODO: Once the pull request gets merged, switch this URL to:
      #
      # "github:nix-community/disko"
      #
      # Once the changes from the pull request end up in a stable release of
      # disko, switch this URL to:
      #
      # "github:nix-community/disko?ref=refs/tags/latest"
      url = "github:nix-community/disko?ref=refs/pull/1272/head";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    forge-view-preview = {
      # editorconfig-checker-disable
      url = "git+https://codeberg.org/JasonYundt/forge-view-preview.git";
      # editorconfig-checker-disable
      inputs = {
        blueprint.follows = "blueprint";
        jasons-nix-flake-style-guide.follows = "jasons-nix-flake-style-guide";
        nixpkgs.follows = "nixpkgs";
        systems.follows = "systems";
      };
    };
    treefmt-nix = {
      url = "github:numtide/treefmt-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    flake-parts = {
      url = "github:hercules-ci/flake-parts";
      inputs.nixpkgs-lib.follows = "nixpkgs";
    };
    nur = {
      url = "github:nix-community/NUR";
      inputs = {
        flake-parts.follows = "flake-parts";
        nixpkgs.follows = "nixpkgs";
      };
    };
    plasma-manager = {
      url = "github:nix-community/plasma-manager";
      inputs = {
        home-manager.follows = "home-manager";
        nixpkgs.follows = "nixpkgs";
      };
    };
    steam-config-nix = {
      url = "github:different-name/steam-config-nix?ref=refs/tags/v0.6.0";
      inputs = {
        flake-parts.follows = "flake-parts";
        nixpkgs.follows = "nixpkgs";
        systems.follows = "systems";
      };
    };
  };
  outputs =
    inputs:
    let
      blueprintArg = {
        inherit inputs;
        prefix = "flake-blueprints/regular";
        nixpkgs.config = {
          allowBroken = false;
          # Unfortunately, services.couldflare-warp depends on unfree packages.
          # services.cloudflare-warp is enabled in
          # flake-blueprints/regular/modules/nixos/workstation.nix.
          allowUnfree = true;
          # Unfortunately, this is needed in order to cross build packages for
          # Windows.
          microsoftVisualStudioLicenseAccepted = true;
          warnUndeclaredOptions = true;
        };
      };
      regularOutputs = inputs.blueprint blueprintArg;

      createCrossOutput =
        hostSystem:
        let
          modifiedInputs = inputs // {
            # This is needed or else blueprint will generate checks for the
            # regular outputs (the ones that aren’t cross-built). We need to do
            # “inputs.self // <whatever>” instead of doing just “<whatever”
            # because self contains some extra things that aren’t outputs like
            # lastModifiedDate.
            self = inputs.self // inputs.self.crossOutputs."${hostSystem}";
          };
        in
        {
          "${hostSystem}" = modifiedInputs.blueprint (
            blueprintArg
            // {
              inputs = modifiedInputs;
              prefix = "flake-blueprints/cross/${hostSystem}";
            }
          );
        };
    in
    regularOutputs
    // {
      crossOutputs = createCrossOutput "x86_64-windows";
    };
}
