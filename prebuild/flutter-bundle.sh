#!/usr/bin/env bash
# For snaps whose snapcraft.yaml dumps a prebuilt Flutter bundle
# (`plugin: dump`, `source: ./bundle`): build the Linux release bundle on the
# runner and put it at <snap project>/bundle.
#
# Usage: flutter-bundle.sh <app checkout> <snap project dir, relative>
# Needs Flutter on PATH (the workflow installs it).
set -euo pipefail
src=$1
project=$2

sudo apt-get update
sudo apt-get install -y clang cmake ninja-build pkg-config libgtk-3-dev libmpv-dev

cd "$src"
flutter config --no-analytics --enable-linux-desktop
flutter pub get
flutter build linux --release

bundle=$(ls -d build/linux/*/release/bundle | head -n 1)
rm -rf "$project/bundle"
cp -a "$bundle" "$project/bundle"
ls -l "$project/bundle"
