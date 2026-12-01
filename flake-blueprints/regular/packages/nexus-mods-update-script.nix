# SPDX-License-Identifier: CC0-1.0
# SPDX-FileCopyrightText: 2026 Jason Yundt <jason@jasonyundt.email>
{
  flake,
  perSystem,
  pkgs,
  pname,
}:
let
  inherit (pkgs.lib.strings) escapeShellArg;
  inherit (pkgs) coreutils;
  rm = pkgs.lib.meta.getExe' coreutils "rm";
  tempSuffix = "-${pname}-new-file-list.json";
  package =
    (pkgs.resholve.writeScriptBin pname
      {
        interpreter = pkgs.lib.meta.getExe pkgs.bash;
        inputs = [
          coreutils
          perSystem.self.nexusmods-cli
          pkgs.diffutils
          pkgs.jq
        ];
        # TODO: If we ever switch to a version of Nixpkgs that has this pull
        # request [1] merged into it, then remove this next part.
        #
        # [1]: <https://github.com/NixOS/nixpkgs/pull/596727>
        execer = [
          "cannot:${pkgs.lib.meta.getExe' pkgs.diffutils "diff"}"
        ];
      }
      ''
        set -o errexit -o nounset -o pipefail

        readonly expected_arg_number=3
        if [ "$expected_arg_number" -ne "$#" ]
        then
          printf \
            'This program should have been run with %q arguments, but it was actually run with %q arguments.\n' \
            "$expected_arg_number" \
            "$#"
          # This is EX_USAGE from <man:sysexits.h(3head)>.
          exit 64
        fi
        readonly package_dir="$1"
        readonly nexus_mods_game_name="$2"
        readonly nexus_mods_mod_id="$3"

        temporary_file="$(mktemp --suffix=-${escapeShellArg package.name}"-for-$UPDATE_NIX_PNAME-new-file-list.json")"
        readonly temporary_file
        # TODO: We can stop manually resholving here if this bug [1] ever gets
        # fixed.
        #
        # [1]: <https://github.com/abathur/resholve/issues/123>
        trap ${escapeShellArg rm}" --force -- ''${temporary_file@Q}" EXIT

        readonly file_list="$package_dir/nexus-mods-file-list.json"

        nexusmods inspect --game "$nexus_mods_game_name" --mod "$nexus_mods_mod_id" \
            | jq --compact-output .data.files > "$temporary_file"
        if diff -- "$file_list" "$temporary_file"
        then
          printf 'It looks like the %q package is up to date.\n' "$UPDATE_NIX_PNAME"
        else
          cp --no-preserve=ownership,mode -- "$temporary_file" "$file_list"
          printf \
            'It looks like the %q package might be out of date. The %q file has automatically been updated for you. Please manually finish updating the package.\n' \
            "$UPDATE_NIX_PNAME" \
            "$file_list"
          exit 1
        fi
      ''
    ).overrideAttrs
      (
        finalAttrs: previousAttrs: {
          meta = (previousAttrs.meta or { }) // {
            # This prevents the JNC flake from outputting the versions of the
            # nexus-mods-update-script package for systems where
            # nexus-mods-update-script couldn’t possibly build successfully.
            platforms = [ "x86_64-linux" ];
          };
        }
      );
in
package
