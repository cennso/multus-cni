#!/usr/bin/env bash
# Builds the thin image of a commit and checks it. Used by the build and build-dev tasks of mise.toml.
# Usage: build-image.sh <commit> <version> <image> <push|load>
#   push: build linux/amd64 and linux/arm64, push <image>:<version>, print the digest
#   load: build linux/amd64 into the local Docker as multus-cni:<version>, push nothing
set -euo pipefail
commit="$1" version="$2" image="$3" mode="$4"

tmp="$(mktemp -d)"
trap 'git worktree remove --force "$tmp/src" >/dev/null 2>&1 || true; rm -rf "$tmp"' EXIT
git worktree add -q --detach "$tmp/src" "$commit"
mkdir "$tmp/ctx"
cp images/Dockerfile.thin "$tmp/ctx/Dockerfile"
cp "$tmp/src/LICENSE" "$tmp/ctx/LICENSE"

arches="amd64 arm64"
[ "$mode" = push ] || arches="amd64"
go="go@$(awk '/^go /{print $2}' "$tmp/src/go.mod")"
for arch in $arches; do
  (cd "$tmp/src" && rm -rf bin && TARGETPLATFORM="linux/$arch" VERSION="$version" mise x "$go" -- ./hack/build-go.sh >/dev/null)
  mv "$tmp/src/bin" "$tmp/ctx/bin-$arch"
done

if [ "$mode" = push ]; then
  docker buildx build --platform linux/amd64,linux/arm64 --provenance=false --push \
    --metadata-file "$tmp/meta.json" -t "$image:$version" "$tmp/ctx"
  ref="$image@$(jq -r '."containerimage.digest"' "$tmp/meta.json")"
else
  ref="multus-cni:$version"
  docker buildx build -q --platform linux/amd64 --provenance=false --load -t "$ref" "$tmp/ctx" >/dev/null
fi

user="$(docker image inspect --format '{{.Config.User}}' "$ref")"
[ "$user" = 0 ] || { echo "the image runs as user '$user', Multus needs root" >&2; exit 1; }
help="$(docker run --rm "$ref" --help 2>&1 || true)"
grep -q -- --pod-request-timeout-ms <<<"$help" || { echo "the image has no --pod-request-timeout-ms" >&2; exit 1; }
docker run --rm --entrypoint /usr/src/multus-cni/bin/multus "$ref" -version
echo "built $ref"
