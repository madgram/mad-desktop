#!/usr/bin/env bash
# macos libraries live in ghcr instead of the actions cache: they're too big for it and ghcr isn't scoped to a branch
set -euo pipefail

action=$1
shift

owner=$(printf '%s' "$GITHUB_REPOSITORY_OWNER" | tr '[:upper:]' '[:lower:]')
repo="ghcr.io/$owner/tele-macos-libs"
work="$RUNNER_TEMP/macos-libs"
printf '%s' "$GH_TOKEN" | oras login ghcr.io -u "$GITHUB_ACTOR" --password-stdin > /dev/null
rm -rf "$work"
mkdir -p "$work"

case "$action" in
  exists)
    oras resolve "$repo:$1" > /dev/null
    ;;
  pull)
    for tag in "$@"; do
      if oras pull --output "$work" "$repo:$tag" > /dev/null 2>&1; then
        cat "$work"/libs.tar.zst.part-* | zstd -d -q | tar -xf -
        rm -rf "$work"
        echo "restored $repo:$tag"
        exit 0
      fi
      rm -rf "$work"
      mkdir -p "$work"
    done
    echo "no libraries in $repo for: $*"
    exit 1
    ;;
  push)
    key=$1
    tar -cf - Libraries ThirdParty | zstd -q -T0 -3 | (cd "$work" && split -b 1900m - libs.tar.zst.part-)
    (cd "$work" && oras push "$repo:$key" --artifact-type application/vnd.tele.macos-libs libs.tar.zst.part-*)
    if [ "$#" -gt 1 ]; then
      oras tag "$repo:$key" "$2"
    fi
    rm -rf "$work"
    ;;
  *)
    echo "usage: $0 exists TAG | pull TAG... | push TAG [ALIAS]" >&2
    exit 2
    ;;
esac
