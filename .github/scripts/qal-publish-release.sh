#!/usr/bin/env bash
# Publishes the installers in $DIST to a GitHub Release of $REPO (the public repo the website reads its downloads from).
#  - makes the repo's first commit when it is still empty (a release needs a commit to hang its tag on)
#  - creates the release when it does not exist yet, otherwise adds to it (so Windows, Linux and macOS builds can share one release)
#  - when the same kind of file is already there with an older build number, that old file is replaced instead of piling up
# Needs: gh, and GH_TOKEN with Contents: write on $REPO.   Env: REPO TAG DIST [TITLE] [PRERELEASE=true|false] [NOTES]
set -euo pipefail

: "${GH_TOKEN:?QAL_RELEASE_TOKEN is not set: add it as an Actions secret (fine-grained token, repo qal-studio only, Contents: Read and write)}"
: "${REPO:?REPO is required}" "${TAG:?TAG is required}" "${DIST:?DIST is required}"
TITLE="${TITLE:-$TAG}"
PRERELEASE="${PRERELEASE:-false}"
NOTES="${NOTES:-Installers for QAL Studio. These builds are not code-signed yet, so Windows may show \"Unknown publisher\" the first time.}"
[[ "$TAG" =~ ^[A-Za-z0-9._+-]{1,64}$ ]] || { echo "Bad tag: $TAG" >&2; exit 1; }

shopt -s nullglob
files=("$DIST"/*.exe "$DIST"/*.dmg "$DIST"/*darwin*.zip "$DIST"/*.deb "$DIST"/*.rpm "$DIST"/*.AppImage)   # the Windows .zip is not offered; the unsigned macOS build only exists as a .zip
if [ "${#files[@]}" -eq 0 ]; then echo "No installers (.exe .dmg macOS .zip .deb .rpm .AppImage) found in $DIST" >&2; exit 1; fi

# 1) the repo needs at least one commit
if ! gh api "repos/$REPO/commits?per_page=1" >/dev/null 2>&1; then
  echo "Repository $REPO is empty: creating its first commit"
  readme="$(printf '# QAL Studio\n\nInstallers for QAL Studio by ANUNEX. This repository only hosts the downloads (see Releases).\n' | base64 | tr -d '\n')"
  gh api -X PUT "repos/$REPO/contents/README.md" -f message="Add README" -f content="$readme" >/dev/null
fi

# 2) the release
if ! gh release view "$TAG" --repo "$REPO" >/dev/null 2>&1; then
  args=(release create "$TAG" --repo "$REPO" --title "$TITLE" --notes "$NOTES")
  [ "$PRERELEASE" = "true" ] && args+=(--prerelease)
  # another platform's job may have created it a moment ago: that is fine
  gh "${args[@]}" || gh release view "$TAG" --repo "$REPO" >/dev/null
fi

# 3) replace older builds of the same kind of file (same name once the version number is ignored)
norm() { printf '%s' "$1" | sed -E 's/[0-9]+(\.[0-9]+)+/#/g'; }
existing="$(gh release view "$TAG" --repo "$REPO" --json assets --jq '.assets[].name')"
for f in "${files[@]}"; do
  name="$(basename "$f")"
  while IFS= read -r old; do
    [ -z "$old" ] && continue
    if [ "$old" != "$name" ] && [ "$(norm "$old")" = "$(norm "$name")" ]; then
      echo "Replacing older file $old"
      gh release delete-asset "$TAG" "$old" --repo "$REPO" --yes
    fi
  done <<< "$existing"
done

# 4) upload
gh release upload "$TAG" "${files[@]}" --repo "$REPO" --clobber
url="https://github.com/$REPO/releases/tag/$TAG"
echo "Published ${#files[@]} file(s) to $url"
if [ -n "${GITHUB_STEP_SUMMARY:-}" ]; then
  { echo "### Published to $url"; for f in "${files[@]}"; do echo "- $(basename "$f")"; done; } >> "$GITHUB_STEP_SUMMARY"
fi
