# SPDX-License-Identifier: CC0-1.0
# SPDX-FileCopyrightText: 2026 Jason Yundt <jason@jasonyundt.email>
{
  flake,
  pkgs,
  pname,
  ...
}:
# TODO: If this feature request [1] ever gets implemented, switch away from
# using mkNexusModsPackage.
#
# [1]: <https://github.com/ShizCalev/MGSHDFix/issues/463>
flake.lib.mkNexusModsPackage {
  inherit
    flake
    pkgs
    pname
    ;

  version = "0-unstable-2026-10-18";
  nexusModsGameName = "metalgearandmetalgear2mc";
  nexusModsModID = "15";
  archiveFilename = "MG1-MG2 Restored Audio Mod 15 1 2026-10-18T19-01Z b77DYhekv.zip";
  archiveHash = "sha256-geHPk8nDSPbIAKZBxOpzRx8PrHuIPKqjBq/19aR1C4o=";

  packageDir = ./.;
  license = pkgs.lib.licenses.unfree;
}
