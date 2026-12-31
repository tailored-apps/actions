#!/usr/bin/env bash
# Run: bash test/version.test.sh
set -euo pipefail
script="$(dirname "$0")/../publish-image/version.sh"
failed=0

# check <ref> <ref name> <extra tags> <expected tag> <expected image tags>
check() {
  local out; out="$(mktemp)"
  GITHUB_OUTPUT="$out" GITHUB_REF="$1" GITHUB_REF_NAME="$2" EXTRA_TAGS="$3" GITHUB_SHA=0123456789abcdef \
    GITHUB_SERVER_URL=https://github.com GITHUB_REPOSITORY=acme/shop IMAGE=acme/shop PUSH=true CONTEXT=. \
    DOCKERFILE=Dockerfile bash "$script" >/dev/null
  local tag version tags
  tag="$(sed -n 's/^tag=//p' "$out")"
  version="$(sed -n 's/^version=//p' "$out")"
  tags="$(sed -n '/^tags<</,/^END_OF_LIST$/p' "$out" | sed '1d;$d' | paste -sd' ')"
  if [[ "$tag" == "$4" && "$version" == "$4+0123456" && "$tags" == "$5" ]]; then
    echo "ok   $1"
  else
    echo "FAIL $1: tag=$tag version=$version tags=$tags"; failed=1
  fi
  rm -f "$out"
}

check refs/heads/main          main          ''                   latest       'acme/shop:latest'
check refs/heads/master        master        $'latest\n0123abc\n' latest       'acme/shop:latest acme/shop:0123abc'
check refs/heads/develop       develop       ''                   develop      'acme/shop:develop'
check refs/heads/release/2.1   release/2.1   ''                   2.1          'acme/shop:2.1'
check refs/heads/feat/a#b      feat/a#b      ''                   feat-a-b     'acme/shop:feat-a-b'
check refs/heads/very/main     very/main     ''                   very-main    'acme/shop:very-main'
check refs/tags/v1.2.3         v1.2.3        latest               1.2.3        'acme/shop:1.2.3 acme/shop:latest'
check refs/tags/v1.2.3-rc.1    v1.2.3-rc.1   ''                   1.2.3-rc.1   'acme/shop:1.2.3-rc.1'
check refs/pull/7/merge        7/merge       ''                   7-merge      'acme/shop:7-merge'
exit "$failed"
