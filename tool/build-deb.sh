#!/usr/bin/env bash
# Builds the GUI and the CLI and packs them into one deb in dist/.
# The GUI runs as carbonado and the CLI as carbonado-cli.
# The package needs the glibc version of the build machine, or newer.
# Example:
#   ./tool/build-deb.sh

set -euo pipefail

root_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
gui_dir="$root_dir/carbonado_gui"
cli_dir="$root_dir/carbonado_cli"
gui_bundle_dir="$gui_dir/build/linux/x64/release/bundle"
cli_bundle_dir="$cli_dir/build/cli/bundle"
dist_dir="$root_dir/dist"
app_id='org.carbonadobudget.carbonado'
icon_view_box='56 36 400 400'
version="$(sed -nE "s/.*current = '([0-9.]+)'.*/\1/p" "$root_dir/packages/carbonado_platform/lib/config/app_version.dart")"

(cd "$gui_dir" && flutter build linux --release)
(cd "$cli_dir" && dart build cli -o build/cli)

stage_dir="$(mktemp -d)"
trap 'rm -rf "$stage_dir"' EXIT
app_dir="$stage_dir/usr/lib/carbonado"
icon_dir="$stage_dir/usr/share/icons/hicolor/scalable/apps"
doc_dir="$stage_dir/usr/share/doc/carbonado"

mkdir -p "$app_dir" "$stage_dir/usr/bin" "$stage_dir/usr/share/applications" "$icon_dir" "$doc_dir" "$stage_dir/DEBIAN" "$dist_dir"
cp -r "$gui_bundle_dir/." "$app_dir"
cp -r "$cli_bundle_dir" "$app_dir/cli"
ln -s ../lib/carbonado/carbonado "$stage_dir/usr/bin/carbonado"
ln -s ../lib/carbonado/cli/bin/carbonado_cli "$stage_dir/usr/bin/carbonado-cli"
cp "$root_dir/packaging/linux/$app_id.desktop" "$stage_dir/usr/share/applications"
sed "s/viewBox=\"[^\"]*\"/viewBox=\"$icon_view_box\"/" "$root_dir/assets/logo/carbonado.svg" > "$icon_dir/$app_id.svg"
tr -d '\r' < "$root_dir/LICENSE" > "$doc_dir/copyright"

glibc_version="$(find "$app_dir" -type f \( -perm -u+x -o -name '*.so' \) -exec grep -aohE 'GLIBC_[0-9.]+' {} + | sed 's/GLIBC_//' | sort -uV | tail -1)"

cat > "$stage_dir/DEBIAN/control" <<CONTROL
Package: carbonado
Version: $version
Architecture: amd64
Maintainer: Carbonado
Section: misc
Priority: optional
Installed-Size: $(du -sk "$stage_dir/usr" | cut -f1)
Depends: libc6 (>= $glibc_version), libstdc++6, libgtk-3-0t64 | libgtk-3-0
Description: Personal budget
 Plan each month and compare it with real spending.
 Includes the desktop app and the carbonado-cli command.
CONTROL

chmod -R u=rwX,go=rX "$stage_dir"
dpkg-deb --root-owner-group --build "$stage_dir" "$dist_dir/carbonado_${version}_amd64.deb"
