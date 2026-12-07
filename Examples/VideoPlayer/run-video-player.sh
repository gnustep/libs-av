#!/bin/sh
set -eu
example_root=$(CDPATH= cd -- "$(dirname -- "$0")/../.." && pwd)
example_library="$example_root/AVFoundation/AVFoundation.framework/Versions/0"
export LD_LIBRARY_PATH="$example_library${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
exec "$example_root/Examples/VideoPlayer/VideoPlayer.app/VideoPlayer" "$@"
