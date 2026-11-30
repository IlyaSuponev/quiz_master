#!/usr/bin/env bash
set -euo pipefail

version="${1:?Usage: build-deb.sh <version>}"
version="${version#v}"
version="${version%%+*}"
if [[ ! "$version" =~ ^[0-9][A-Za-z0-9.+:~_-]*$ ]]; then
  echo "Invalid Debian package version: $version" >&2
  exit 2
fi

bundle_dir="build/linux/x64/release/bundle"
package_root="build/deb-root"
package_file="build/quiz-master_${version}_amd64.deb"
icon_source="assets/icon.png"

if [[ ! -d "$bundle_dir" ]]; then
  echo "Linux release bundle not found: $bundle_dir" >&2
  echo "Run 'flutter build linux --release' first." >&2
  exit 1
fi

rm -rf "$package_root"
install -d \
  "$package_root/DEBIAN" \
  "$package_root/opt/quiz-master" \
  "$package_root/usr/share/applications" \
  "$package_root/usr/share/icons/hicolor/512x512/apps" \
  "$package_root/usr/share/pixmaps"
cp -a "$bundle_dir/." "$package_root/opt/quiz-master/"
find "$package_root/opt/quiz-master" -type d -exec chmod 0755 {} +
find "$package_root/opt/quiz-master" -type f -exec chmod 0644 {} +
chmod 0755 "$package_root/opt/quiz-master/quiz_master"
sed "s/@VERSION@/$version/" packaging/linux/control > "$package_root/DEBIAN/control"
install -m 0644 packaging/linux/quiz-master.desktop \
  "$package_root/usr/share/applications/quiz-master.desktop"
install -m 0644 "$icon_source" \
  "$package_root/usr/share/icons/hicolor/512x512/apps/quiz-master.png"
install -m 0644 "$icon_source" \
  "$package_root/usr/share/pixmaps/quiz-master.png"

mkdir -p build
rm -f "$package_file"
dpkg-deb --root-owner-group --build "$package_root" "$package_file"
echo "Created $package_file"
