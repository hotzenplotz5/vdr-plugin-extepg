#!/bin/bash
# Prepare an unsigned, source-only Launchpad candidate. No signing/upload.
set -euo pipefail
if [[ $# != 1 ]]; then
    echo "Usage: $0 NEW_OUTPUT_DIRECTORY" >&2
    exit 2
fi
if [[ $(id -u) == 0 ]]; then
    echo "Run as an unprivileged user on a packaging host." >&2
    exit 2
fi
repo=$(git -C "$(dirname -- "$0")" rev-parse --show-toplevel)
upstream=5378d22f334136bbd8a85bd28a78af116f8f848a
if [[ -n $(git -C "$repo" status --porcelain -- debian) ]]; then
    echo "Commit or discard changes to debian/ first." >&2
    exit 2
fi
version=$(cd "$repo"; dpkg-parsechangelog -SVersion)
distribution=$(cd "$repo"; dpkg-parsechangelog -SDistribution)
[[ "$distribution" == resolute ]] || { echo "Expected resolute changelog" >&2; exit 2; }
[[ "$version" == 0.0.1+git20261216.5378d22-* ]] || { echo "Version does not match pinned upstream" >&2; exit 2; }
mkdir -- "$1"
out=$(realpath -- "$1")
src="$out/vdr-plugin-extepg"
mkdir -- "$src"
orig="$out/vdr-plugin-extepg_${version%-*}.orig.tar.gz"
git -C "$repo" archive --format=tar --prefix=vdr-plugin-extepg/ "$upstream" | gzip -n >"$orig"
tar -xzf "$orig" -C "$src" --strip-components=1
cp -a "$repo/debian" "$src/"
(cd "$src"; dpkg-buildpackage -S -sa -us -uc)
changes="$out/vdr-plugin-extepg_${version}_source.changes"
test -s "$changes"
test -s "$out/vdr-plugin-extepg_${version}.dsc"
grep -F "$(basename "$orig")" "$changes" >/dev/null
printf 'Unsigned source candidate: %s\n' "$changes"
