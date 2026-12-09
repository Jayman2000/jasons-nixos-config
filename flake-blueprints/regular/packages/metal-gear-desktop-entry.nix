# SPDX-License-Identifier: CC0-1.0
# SPDX-FileCopyrightText: 2026 Jason Yundt <jason@jasonyundt.email>
{ pkgs, pname }:
pkgs.stdenvNoCC.mkDerivation {
  name = pname;

  dontUnpack = true;
  nativeBuildInputs = [ pkgs.copyDesktopItems ];

  desktopItems = [
    (pkgs.makeDesktopItem {
      name = "metal-gear";
      # Official sources write this game’s name in all caps [1].
      #
      # [1]: <https://store.steampowered.com/app/2131680/METAL_GEAR_METAL_GEAR_2_Solid_Snake>
      desktopName = "METAL GEAR";
      genericName = "Video Game";
      comment = "GO AHEAD SOLID SNAKE!";
      icon = pkgs.fetchurl {
        url = "https://cdn.mobygames.com/covers/8450573-metal-gear-msx-front-cover.jpg";
        hash = "sha256-idlz+fC4CZPv5G/1e5zS9ToN491yRXEV8eKpO4h1PQ0=";
      };
      exec = "steam -applaunch 2131680";
      categories = [
        "Game"
        "ActionGame"
      ];
      keywords = [ "MG" ];
      singleMainWindow = true;
    })
  ];
}
