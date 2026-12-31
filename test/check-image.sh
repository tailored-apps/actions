#!/usr/bin/env bash
# check-image.sh <image:tag> <tag>: the module, the build argument and the label name the same release.
set -euo pipefail
expected="$2+$GITHUB_SHA $2+${GITHUB_SHA:0:7} $GITHUB_SHA"
actual="$(docker run --rm "$1") $(docker image inspect "$1" --format '{{index .Config.Labels "org.opencontainers.image.revision"}}')"
echo "expected: $expected"
echo "actual:   $actual"
[[ "$actual" == "$expected" ]]
