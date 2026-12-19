# artcraft-check: compare the ACTIVATED ArtCraft versions with the newest GitHub release.
# Writes $XDG_STATE_HOME/artcraft/status.json for the Quickshell widget and artcraft-upgrade.
# Env (set by the Nix module): ARTCRAFT_VERSIONS_FILE, ARTCRAFT_INSTALLED_FILE
#
# status.json shape:
#   { checked, count, errors, error,
#     apps:     [ { app, displayName, repo, kind, installed, latest, url, state } ],
#     outdated: [ ...same rows where state == "outdated" ] }
# state: current | outdated | waiting | error | unknown
#
# Two kinds of rows, both in versions.json:
#   appimage (default)  built by the Nix module. The ACTIVATED version comes from
#                       installed.json; UPDATE downloads the new AppImage.
#   flake               pinned as a flake input instead, not built here (rust-anything).
#                       Needs displayName / repo / kind / bin, plus `input`
#                       (the flake input name) and `updatable` when
#                       artcraft-upgrade may bump it: the installed version is
#                       what the activated `<bin> --version` prints, and the
#                       release tag is the update. A flake row without
#                       `updatable` stays check-only (UPDATE BY HAND in the
#                       popup). Skipped without an error while `bin` is not
#                       installed; a `bin` missing from versions.json or
#                       printing no version is an error row.
#
# Every row carries `updatable` to the popup, so the panel never has to know
# which kinds artcraft-upgrade can act on: appimage rows always can, flake rows
# only when versions.json says so.

versions_file="${ARTCRAFT_VERSIONS_FILE:?ARTCRAFT_VERSIONS_FILE not set}"
installed_file="${ARTCRAFT_INSTALLED_FILE:?ARTCRAFT_INSTALLED_FILE not set}"
state_dir="${XDG_STATE_HOME:-$HOME/.local/state}/artcraft"
status_file="$state_dir/status.json"
mkdir -p "$state_dir"

prev='{}'
if [ -f "$status_file" ]; then
  prev=$(cat "$status_file" 2>/dev/null || echo '{}')
fi
previous_count=$(jq -r '.count // 0' <<<"$prev" 2>/dev/null || echo 0)

installed='{}'
if [ -f "$installed_file" ]; then
  installed=$(cat "$installed_file")
fi

apps='[]'
outdated='[]'
errors=0
error_msg=""

while read -r app; do
  display=$(jq -r --arg a "$app" '.[$a].displayName // $a' "$versions_file")
  repo=$(jq -r --arg a "$app" '.[$a].repo // ""' "$versions_file")
  kind=$(jq -r --arg a "$app" '.[$a].kind // "appimage"' "$versions_file")
  # The popup offers UPDATE for any row this is true on; artcraft-upgrade reads
  # the same field before acting, so the two can never disagree.
  if [ "$kind" = "flake" ]; then
    updatable=$(jq -r --arg a "$app" '.[$a].updatable // false' "$versions_file")
  else
    updatable=true
  fi
  prev_app=$(jq -c --arg a "$app" \
    '((.apps // []) + (.outdated // [])) | map(select(.app == $a)) | .[0] // empty' \
    <<<"$prev" 2>/dev/null || true)

  # Set when a flake row's binary cannot name its version (becomes an error row).
  ver_error=""
  if [ "$kind" = "flake" ]; then
    # The activated binary is the truth here, as installed.json is for the
    # AppImage apps. `<bin> --version` prints the binary's name followed by its
    # version: the version is the last word. Not installed -> not watched (no
    # row, no error). A missing or silent binary is a configuration error,
    # reported as an error row below.
    bin=$(jq -r --arg a "$app" '.[$a].bin // ""' "$versions_file")
    ver=""
    if [ -z "$bin" ]; then
      ver_error="flake entry $app has no bin"
    elif command -v "$bin" >/dev/null 2>&1; then
      ver=$("$bin" --version 2>/dev/null) || ver=""
      [ -n "$ver" ] || ver_error="$bin --version printed no version"
    else
      echo "artcraft-check: $app: '$bin' is not installed, skipping" >&2
      continue
    fi
    current="${ver##* }"
  else
    current=$(jq -r --arg a "$app" '.[$a] // ""' <<<"$installed")
  fi

  if [ -z "$repo" ]; then
    errors=$((errors + 1))
    error_msg="missing repo for $app"
    apps=$(jq -c --arg app "$app" --arg dn "$display" --arg repo "$repo" --arg kind "$kind" --arg cur "$current" --argjson upd "$updatable" \
      '. + [{app:$app, displayName:$dn, repo:$repo, kind:$kind, updatable:$upd, installed:$cur, latest:"", url:"", state:"error"}]' <<<"$apps")
    continue
  fi

  # /releases?per_page=1 (not /releases/latest) so pre-releases count: these apps are still beta.
  if ! release=$(curl -fsSL --max-time 20 \
        -H 'Accept: application/vnd.github+json' \
        "https://api.github.com/repos/$repo/releases?per_page=1" | jq -c '.[0] // empty'); then
    echo "artcraft-check: could not query $repo" >&2
    errors=$((errors + 1))
    error_msg="could not query $repo"
    if [ -n "$prev_app" ]; then
      apps=$(jq -c --argjson e "$prev_app" '. + [$e]' <<<"$apps")
    else
      apps=$(jq -c --arg app "$app" --arg dn "$display" --arg repo "$repo" --arg kind "$kind" --arg cur "$current" --argjson upd "$updatable" \
        '. + [{app:$app, displayName:$dn, repo:$repo, kind:$kind, updatable:$upd, installed:$cur, latest:"", url:"", state:"error"}]' <<<"$apps")
    fi
    continue
  fi

  latest=$(jq -r '.tag_name // "" | ltrimstr("v")' <<<"$release")
  # Match *.AppImage only; this deliberately excludes the .AppImage.zsync companion file.
  url=$(jq -r '[.assets[]? | select(.name | test("linux-x86_64\\.AppImage$"))][0].browser_download_url // ""' <<<"$release")

  if [ -z "$latest" ]; then
    errors=$((errors + 1))
    error_msg="$repo has no release tag"
    state="error"
  elif [ -n "$ver_error" ]; then
    # Never "outdated" on an unknown version: nothing could be judged.
    errors=$((errors + 1))
    error_msg="$app: $ver_error"
    state="error"
  elif [ "$kind" = "flake" ]; then
    # No asset to wait for — the release tag IS the update.
    if [ "$current" != "$latest" ]; then
      state="outdated"
    else
      state="current"
    fi
  elif [ -z "$url" ]; then
    # Release exists but CI has not uploaded the Linux AppImage yet; try again next run.
    echo "artcraft-check: $app has no Linux x86_64 AppImage yet, skipping" >&2
    state="waiting"
  elif [ -z "$current" ] || [ "$current" != "$latest" ]; then
    state="outdated"
  else
    state="current"
  fi

  entry=$(jq -cn --arg app "$app" --arg dn "$display" --arg repo "$repo" --arg kind "$kind" \
    --arg cur "$current" --arg lat "$latest" --arg url "$url" --arg state "$state" --argjson upd "$updatable" \
    '{app:$app, displayName:$dn, repo:$repo, kind:$kind, updatable:$upd, installed:$cur, latest:$lat, url:$url, state:$state}')
  apps=$(jq -c --argjson e "$entry" '. + [$e]' <<<"$apps")
  if [ "$state" = "outdated" ]; then
    outdated=$(jq -c --argjson e "$entry" '. + [$e]' <<<"$outdated")
  fi
done < <(jq -r 'keys_unsorted[]' "$versions_file")

count=$(jq 'length' <<<"$outdated")

jq -n --argjson apps "$apps" --argjson outdated "$outdated" \
  --argjson count "$count" --argjson errors "$errors" --arg error "$error_msg" \
  --argjson checked "$(date +%s)" \
  '{checked:$checked, count:$count, errors:$errors, error:$error, apps:$apps, outdated:$outdated}' \
  >"$status_file.tmp"
mv "$status_file.tmp" "$status_file"

if [ "$count" -gt 0 ] && [ "$count" -ne "$previous_count" ]; then
  names=$(jq -r 'map(.displayName + " " + .latest) | join(", ")' <<<"$outdated")
  if command -v notify-send >/dev/null 2>&1; then
    notify-send -a ArtCraft "ArtCraft updates available" "$names" || true
  fi
fi

echo "artcraft-check: $count update(s) available"
