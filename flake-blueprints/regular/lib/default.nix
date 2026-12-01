# SPDX-License-Identifier: CC0-1.0
# SPDX-FileCopyrightText: 2026 Jason Yundt <jason@jasonyundt.email>
{ flake, inputs, ... }@outerArgs:
{
  mkNexusModsPackage =
    {
      pkgs,
      pname,
      version,

      archiveFilename,
      archiveHash,
      flake,
      license,
      nexusModsGameName,
      nexusModsModID,
      packageDir,
    }@innerArgs:
    pkgs.stdenvNoCC.mkDerivation (finalAttrs: {
      inherit pname version;
      src =
        let
          url = inputs.jasons-nix-flake-style-guide.lib.buildURI-reference {
            scheme = "https";
            host = "www.nexusmods.com";
            path = [
              ""
              nexusModsGameName
              "mods"
              nexusModsModID
            ];
            query = "tab=files";
          };
          sanitizedArchiveFilename = pkgs.lib.strings.sanitizeDerivationName archiveFilename;
          archiveHashAlgo = pkgs.lib.lists.head (pkgs.lib.strings.splitString "-" archiveHash);
          # We’re not actually writing a shell script, so we don’t actually need to
          # shell escape strings, but doing so will make things clearer.
          inherit (pkgs.lib.strings) escapeShellArg;
        in
        pkgs.requireFile {
          name = sanitizedArchiveFilename;
          hash = archiveHash;
          message = ''
            The file ${escapeShellArg archiveFilename} must be manually downloaded and added to the Nix store by doing the following:

            • Download ${escapeShellArg archiveFilename} from <${url}>.

          ''
          + pkgs.lib.strings.optionalString (archiveFilename != sanitizedArchiveFilename) ''
            • Rename the newly downloaded ${escapeShellArg archiveFilename} file to ${escapeShellArg sanitizedArchiveFilename}

          ''
          + ''
            • Add ${escapeShellArg sanitizedArchiveFilename} to the Nix store by running this command:

              nix-store --add-fixed ${escapeShellArg archiveHashAlgo} ${escapeShellArg sanitizedArchiveFilename}
          '';
        };

      nativeBuildInputs = [
        pkgs.p7zip
        pkgs.unzip
      ];
      sourceRoot = ".";
      preUnpack = ''
        mkdir archive-unpacked
        cd archive-unpacked
        archive_unpacked_location="$PWD"
      '';
      dontBuild = true;
      installPhase = ''
        runHook preInstall

        cp --recursive -- "$archive_unpacked_location" "$out"

        runHook postInstall
      '';

      passthru.updateScript =
        let
          inherit (outerArgs.flake.packages."${pkgs.stdenv.hostPlatform.system}") nexus-mods-update-script;
        in
        [
          (pkgs.lib.meta.getExe nexus-mods-update-script)
          (pkgs.lib.strings.removePrefix "${innerArgs.flake}/" (toString packageDir))
          nexusModsGameName
          nexusModsModID
        ];

      meta = {
        inherit license;
        sourceProvenance = pkgs.lib.sourceTypes.binaryNativeCode;
      };
    });
}
