#!/usr/bin/env bash
set -euo pipefail

plugin_link="linux/flutter/ephemeral/.plugin_symlinks/fvp"
if [[ ! -e "$plugin_link" ]]; then
  echo "FVP plugin not found at $plugin_link; run 'flutter pub get' first." >&2
  exit 1
fi

plugin_dir="$(realpath "$plugin_link")"
fvp_linux_dir="$plugin_dir/linux"
sdk_marker="$fvp_linux_dir/mdk-sdk/lib/cmake/FindMDK.cmake"
sdk_archive="$fvp_linux_dir/mdk-sdk-linux-x64.tar.xz"

if [[ -f "$sdk_marker" ]]; then
  echo "Using cached FVP Linux SDK at $fvp_linux_dir/mdk-sdk"
  exit 0
fi

if [[ -s "$sdk_archive" ]] && tar -tJf "$sdk_archive" >/dev/null 2>&1; then
  echo "Using cached FVP SDK archive at $sdk_archive"
  exit 0
fi

rm -f "$sdk_archive"
partial_archive="$sdk_archive.part"
trap 'rm -f "$partial_archive"' EXIT
sdk_url="https://sourceforge.net/projects/mdk-sdk/files/nightly/mdk-sdk-linux-x64.tar.xz"

echo "Downloading FVP SDK with retries: $sdk_url"
curl \
  --fail \
  --location \
  --show-error \
  --retry 5 \
  --retry-all-errors \
  --retry-delay 10 \
  --connect-timeout 30 \
  --max-time 600 \
  "$sdk_url" \
  --output "$partial_archive"

tar -tJf "$partial_archive" >/dev/null
mv "$partial_archive" "$sdk_archive"
trap - EXIT
