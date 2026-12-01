# SPDX-License-Identifier: CC0-1.0
# SPDX-FileCopyrightText: 2026 Jason Yundt <jason@jasonyundt.email>
{
  flake,
  pkgs,
  pname,
  ...
}:
flake.lib.mkNexusModsPackage {
  inherit
    flake
    pkgs
    pname
    ;

  version = "0-unstable-2023-12-04";
  nexusModsGameName = "metalgearandmetalgear2mc";
  nexusModsModID = "2";
  archiveFilename = "Save Menus - MSX-2-1-1701731907.7z";
  archiveHash = "sha256-v9uEBtmY2DzFTpFd7EFobfNQYEHBOYFrf+eMOxanVYs=";

  packageDir = ./.;
  license = pkgs.lib.licenses.unfree;
}
