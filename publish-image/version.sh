#!/usr/bin/env bash
# Which release this build is: writes the tag, the version, the image tags and the OCI labels to $GITHUB_OUTPUT.
#   tag vX.Y.Z -> X.Y.Z    main, master -> latest    release/X -> X    other branches -> their name, "/" as "-"
set -euo pipefail

case "$GITHUB_REF" in
  refs/tags/v[0-9]*)                 tag="${GITHUB_REF#refs/tags/v}" ;;
  refs/heads/main|refs/heads/master) tag=latest ;;
  refs/heads/release/*)              tag="${GITHUB_REF#refs/heads/release/}" ;;
  *)                                 tag="$GITHUB_REF_NAME" ;;
esac
# A Docker tag takes only these characters: feat/x -> feat-x, 1.2.3+4 -> 1.2.3-4.
tag="${tag//[^A-Za-z0-9_.-]/-}"

{
  echo "tag=$tag"
  echo "version=$tag+${GITHUB_SHA:0:7}"
  echo "push=$PUSH"
  echo "context=$CONTEXT"
  echo "dockerfile=$DOCKERFILE"
  echo "tags<<END_OF_LIST"
  printf '%s\n' "$tag" "${EXTRA_TAGS:-}" | tr -d ' \r' | awk -v image="$IMAGE" 'NF && !seen[$0]++ { print image ":" $0 }'
  echo "END_OF_LIST"
  echo "labels<<END_OF_LIST"
  echo "org.opencontainers.image.version=$tag"
  echo "org.opencontainers.image.revision=$GITHUB_SHA"
  echo "org.opencontainers.image.source=$GITHUB_SERVER_URL/$GITHUB_REPOSITORY"
  echo "org.opencontainers.image.ref.name=$GITHUB_REF_NAME"
  echo "org.opencontainers.image.created=$(date -u +%Y-%m-%dT%H:%M:%SZ)"
  echo "END_OF_LIST"
} >> "$GITHUB_OUTPUT"

if [[ "$PUSH" == true ]]; then
  echo "Building $IMAGE as $tag (commit ${GITHUB_SHA:0:7})"
elif [[ "$GITHUB_REF" == refs/pull/* ]]; then
  echo "Building $IMAGE without pushing it (pull request)"
else
  echo "::warning title=Image not pushed::$IMAGE is only built: no registry password (a fork, Dependabot or a missing secret)"
fi
