#!/bin/sh
set -eu

test_root=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
test_build=$(mktemp -d)
trap 'rm -rf "$test_build"' EXIT HUP INT TERM
test_library="$test_root/AVFoundation/AVFoundation.framework/Versions/0"

${CC:-clang} $(gnustep-config --objc-flags) -I"$test_root" \
  "$test_root/Tests/asset-download-configuration.m" \
  -o "$test_build/asset-download-configuration" \
  -L"$test_library" -Wl,-rpath,"$test_library" -lAVFoundation \
  $(gnustep-config --base-libs)
LD_LIBRARY_PATH="$test_library${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}" \
  "$test_build/asset-download-configuration"
