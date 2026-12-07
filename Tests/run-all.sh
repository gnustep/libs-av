#!/bin/sh
set -eu

test_root=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
make -C "$test_root" -j2
python3 "$test_root/Tests/audit-empty-classes.py"
for test_name in asset-cache asset-download-configuration asset-download-task \
                 asset-download-session portable-models
do
  sh "$test_root/Tests/run-$test_name.sh"
done
