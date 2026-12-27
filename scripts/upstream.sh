#!/usr/bin/env bash
# Print a candidate source.lock without changing the pinned build.
set -euo pipefail
while read -r name old; do
    branch=openwrt-24.10
    case "$name" in
        immortalwrt) repo=padavanonly/immortalwrt-mt798x-6.6; branch=openwrt-24.10-6.6 ;;
        packages|luci) repo=immortalwrt/$name ;;
        routing|telephony) repo=openwrt/$name ;;
        *) exit 1 ;;
    esac
    sha=$(gh api "repos/$repo/commits/$branch" --jq .sha)
    [[ $sha =~ ^[0-9a-f]{40}$ ]]
    printf '%s %s\n' "$name" "$sha"
    if [[ $sha != "$old" ]]; then
        echo "- [$name · ${old:0:10} → ${sha:0:10}](https://github.com/$repo/compare/$old...$sha)" >> "${GITHUB_STEP_SUMMARY:-/dev/stderr}"
    fi
done < source.lock
