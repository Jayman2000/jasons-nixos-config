# SPDX-License-Identifier: CC0-1.0
# SPDX-FileCopyrightText: 2026 Jason Yundt <jason@jasonyundt.email>
{
  flake,
  pkgs,
  pname,
}:
let
  dotnetPackages = pkgs.dotnetCorePackages.dotnet_10;
in
pkgs.buildDotnetModule (finalAttrs: {
  inherit pname;
  version = "1.1.1";

  src = pkgs.fetchFromGitHub {
    owner = "vadimtrifonov";
    repo = "nexusmods-cli";
    tag = "v${finalAttrs.version}";
    hash = "sha256-mYeFyxaCNqXJdENLzjSWl6W0ejyeU4Y1aU8y4PfJY9w=";
  };

  dotnet-sdk = dotnetPackages.sdk;
  dotnet-runtime = dotnetPackages.runtime;
  projectFile = "src/NexusMods/NexusMods.csproj";
  nugetDeps = ./nuget-dependencies.json;

  # TODO: I should be able to just do something like this:
  #
  #   passthru.updateScript = pkgs.nix-update-script { };
  #
  # I can’t do that at the moment because of this Nixpkgs bug [1]. If that
  # Nixpkgs bug ever gets fixed, then I should get rid of everything in
  # passthru, and replace it with something along the lines of that above line
  # of code.
  #
  # [1]: <https://github.com/NixOS/nixpkgs/issues/596164>
  passthru = {
    fetch-depsBin =
      pkgs.runCommand "${finalAttrs.finalPackage.fetch-deps.name}-bin"
        {
          passthru.binlore.out = pkgs.binlore.synthesize finalAttrs.finalPackage.fetch-depsBin ''
            execer cannot bin/fetch-deps
          '';
        }
        ''
          mkdir --parents -- "$out/bin"
          ln \
            --symbolic \
            -- \
            ${pkgs.lib.strings.escapeShellArg finalAttrs.finalPackage.fetch-deps} \
            "$out/bin/fetch-deps"
        '';
    updateScript =
      let
        nugetDepsRelativePath = pkgs.lib.strings.removePrefix "${flake}/" (
          pkgs.lib.toString finalAttrs.nugetDeps
        );
      in
      pkgs.resholve.writeScript "${finalAttrs.pname}-update-script"
        {
          interpreter = pkgs.lib.meta.getExe pkgs.bash;
          inputs = [
            pkgs.nix-update
            finalAttrs.finalPackage.fetch-depsBin
          ];
          execer = [ "cannot:${pkgs.lib.meta.getExe pkgs.nix-update}" ];
        }
        ''
          set -o errexit -o nounset -o pipefail
          nix-update --flake --src-only
          exec fetch-deps ${pkgs.lib.strings.escapeShellArg nugetDepsRelativePath}
        '';
  };

  meta = {
    mainProgram = "nexusmods";
    sourceProvenance = pkgs.lib.sourceTypes.fromSource;
    license = pkgs.lib.licenses.mit;
  };
})
