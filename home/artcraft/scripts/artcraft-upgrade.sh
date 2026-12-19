# artcraft-upgrade: bump versions.json / flake pins for the selected apps, then rebuild.
# Usage: artcraft-upgrade [app ...]     (no args = every outdated app)
#
# Progress is written atomically to $XDG_STATE_HOME/artcraft/progress.json:
#   { running, active, overall, message, error, updated,
#     apps: { <app>: { phase, percent, message } } }
# Download percent is real; hash/pin/rebuild are phase-based. The Quickshell
# service reads this file, so it survives a bar restart during the rebuild.
#
# status.json rows carry a "kind" and an "updatable" flag (both from
# versions.json / artcraft-check); only rows with updatable == true are targets:
#   appimage  download, hash and pin the new AppImage in versions.json.
#   flake     tag-pinned flake input (rust-anything): rewrite its release tag in
#             <flakeRoot>/flake.nix, `nix flake update <input>`, stage both
#             files (the rebuild evaluates the git index), then rebuild once
#             for the whole batch. A flake row without "updatable" is left
#             alone and reported as a manual bump.
#
# Env (set by the Nix module): ARTCRAFT_VERSIONS_FILE, ARTCRAFT_SWITCH,
#                              ARTCRAFT_FLAKE_ROOT

versions_file="${ARTCRAFT_VERSIONS_FILE:?ARTCRAFT_VERSIONS_FILE not set}"
switch_cmd="${ARTCRAFT_SWITCH:-/etc/artcraft-switch}"
flake_root="${ARTCRAFT_FLAKE_ROOT:-}"
state_dir="${XDG_STATE_HOME:-$HOME/.local/state}/artcraft"
status_file="$state_dir/status.json"
progress_file="$state_dir/progress.json"
mkdir -p "$state_dir" "$state_dir/downloads"

# One upgrade at a time (timer + manual click could otherwise overlap).
exec 9>"$state_dir/upgrade.lock"
if ! flock -n 9; then
  echo "another upgrade is already running"
  exit 1
fi

apps_progress='{}'
count=0
# Copy of flake.nix + flake.lock taken before the first tag rewrite, so any
# failure can put the checkout back. Empty until a flake row is actually bumped.
flake_backup=""

# Also restore on an unexpected exit (a signal, a killed timer): an interrupted
# run must not leave a half-bumped pin staged for the next rebuild. Silent when
# nothing was bumped, so the success path (which clears flake_backup) is a no-op.
trap restore_flake_pins EXIT

progress_write() {
  local running="$1" active="$2" overall="$3" message="$4" error="$5"
  jq -n --argjson running "$running" --arg active "$active" \
    --argjson overall "$overall" --arg message "$message" --arg error "$error" \
    --argjson updated "$(date +%s)" --argjson apps "$apps_progress" \
    '{running:$running, active:$active, overall:$overall, message:$message,
      error:$error, updated:$updated, apps:$apps}' >"$progress_file.tmp"
  mv "$progress_file.tmp" "$progress_file"
}

set_app() {
  local app="$1" phase="$2" percent="$3" message="$4"
  apps_progress=$(jq -c --arg a "$app" --arg ph "$phase" --argjson pct "$percent" --arg msg "$message" \
    '.[$a] = {phase:$ph, percent:$pct, message:$msg}' <<<"$apps_progress")
}

overall_for() {
  local completed="$1" pct="$2" total="$3"
  if [ "$total" -le 0 ]; then echo 0; return; fi
  echo $(( (completed * 100 + pct) * 80 / (total * 100) ))
}

# The rebuild reads flake.nix and flake.lock from the git index, so a rewrite
# is not visible to nixos-rebuild until it is staged. Only touch git when the
# checkout really is a work tree (a plain directory flake still evaluates).
stage_flake_files() {
  git -C "$flake_root" rev-parse --is-inside-work-tree >/dev/null 2>&1 || return 0
  git -C "$flake_root" add flake.nix flake.lock
}

begin_flake_backup() {
  [ -n "$flake_backup" ] && return 0
  flake_backup=$(mktemp -d)
  cp "$flake_root/flake.nix" "$flake_backup/flake.nix"
  cp "$flake_root/flake.lock" "$flake_backup/flake.lock"
}

# A tag that does not build must not wedge every later rebuild: restore the
# previous flake.nix + flake.lock (and re-stage them) on the way out.
restore_flake_pins() {
  [ -n "$flake_backup" ] || return 0
  cp "$flake_backup/flake.nix" "$flake_root/flake.nix"
  cp "$flake_backup/flake.lock" "$flake_root/flake.lock"
  stage_flake_files || true
  rm -rf "$flake_backup"
  flake_backup=""
  echo "==> restored the previous flake pin" >&2
}

fail_all() {
  local message="$1"
  local app
  for app in $(jq -r 'keys[]' <<<"$apps_progress" 2>/dev/null || true); do
    set_app "$app" error 100 "$message"
  done
  restore_flake_pins
  progress_write false "" 100 "Failed" "$message"
  echo "==> $message" >&2
}

download_app() {
  local app="$1" url="$2" display="$3" latest="$4" completed="$5"
  local tmpfile="$state_dir/downloads/$app.AppImage"
  local total size pct overall

  rm -f "$tmpfile"
  total=$(curl -fsIL --max-time 30 "$url" 2>/dev/null \
    | awk 'BEGIN{IGNORECASE=1}/^content-length:/{gsub("\r","",$2); v=$2}END{print v+0}')

  echo "==> $app: downloading $url"
  set_app "$app" download 0 "Downloading $display $latest"
  progress_write true "$app" "$(overall_for "$completed" 0 "$count")" \
    "Downloading $display $latest" ""

  curl -fL --retry 2 --silent --show-error -o "$tmpfile" "$url" &
  local pid=$!

  while kill -0 "$pid" 2>/dev/null; do
    size=$(stat -c%s "$tmpfile" 2>/dev/null || echo 0)
    if [ "$total" -gt 0 ]; then pct=$((size * 100 / total)); else pct=0; fi
    [ "$pct" -gt 100 ] && pct=100
    set_app "$app" download "$pct" "Downloading $display $latest"
    overall=$(overall_for "$completed" "$pct" "$count")
    progress_write true "$app" "$overall" "Downloading $display $latest" ""
    sleep 0.5
  done

  if ! wait "$pid"; then
    fail_all "download failed for $app"
    return 1
  fi

  set_app "$app" download 100 "Downloaded $display $latest"
  progress_write true "$app" "$(overall_for "$completed" 100 "$count")" \
    "Downloaded $display $latest" ""
}

# Move a tag-pinned flake input to the release tag artcraft-check found.
# The tag is taken from the input's own URL (so a `v` prefix is kept) and only
# that one occurrence is rewritten; anything ambiguous aborts before writing.
bump_flake_pin() {
  local app="$1" input="$2" repo="$3" latest="$4" display="$5" completed="$6"
  local flake_file="$flake_root/flake.nix"
  local prefix="github:${repo}/"
  local matches line current_url current_tag new_tag tmp
  local rewritten_line rewritten_url rewritten_tag

  if [ -z "$flake_root" ] || [ ! -f "$flake_file" ]; then
    fail_all "ARTCRAFT_FLAKE_ROOT does not point at the flake checkout"
    return 1
  fi
  if [ -z "$input" ]; then
    fail_all "$app: no flake input name in versions.json"
    return 1
  fi

  matches=$(grep -cF -- "$prefix" "$flake_file" || true)
  if [ "$matches" -ne 1 ]; then
    fail_all "$app: expected one '$prefix<tag>' in flake.nix, found $matches"
    return 1
  fi
  line=$(grep -F -- "$prefix" "$flake_file" | head -n1 || true)
  current_url=${line#*"$prefix"}
  current_tag=${current_url%%[!A-Za-z0-9._-]*}
  if [ -z "$current_tag" ]; then
    fail_all "$app: could not read the current tag from flake.nix"
    return 1
  fi
  case "$current_tag" in
    v[0-9]*) new_tag="v${latest}" ;;
    *)       new_tag="${latest}" ;;
  esac

  echo "==> $app: $current_tag -> $new_tag (flake input $input)"
  set_app "$app" pin 90 "Bumping $display to $new_tag"
  progress_write true "$app" "$(overall_for "$completed" 90 "$count")" \
    "Bumping $display to $new_tag" ""

  if [ "$current_tag" != "$new_tag" ]; then
    begin_flake_backup
    tmp=$(mktemp)
    sed "s|${prefix}${current_tag}|${prefix}${new_tag}|" "$flake_file" >"$tmp"
    cat "$tmp" >"$flake_file"
    rm -f "$tmp"
    # Verify by re-reading the tag rather than grepping for the old one: the old
    # tag is a literal prefix of the new one in some bumps (v0.9 -> v0.9.1), so
    # "old tag absent" would fail a correct rewrite.
    rewritten_line=$(grep -F -- "$prefix" "$flake_file" | head -n1 || true)
    rewritten_url=${rewritten_line#*"$prefix"}
    rewritten_tag=${rewritten_url%%[!A-Za-z0-9._-]*}
    if [ "$rewritten_tag" != "$new_tag" ]; then
      fail_all "$app: could not rewrite the tag in flake.nix"
      return 1
    fi
  fi

  # Re-lock even when the tag was already right: a previous run may have been
  # interrupted between the rewrite and the lock write.
  if ! ( cd "$flake_root" && nix flake update "$input" ); then
    fail_all "could not re-lock flake input $input"
    return 1
  fi
  if ! stage_flake_files; then
    fail_all "could not stage flake.nix / flake.lock"
    return 1
  fi
}

echo "==> checking GitHub releases"
if ! artcraft-check; then
  fail_all "artcraft-check failed"
  exit 1
fi

# Rows artcraft-upgrade may act on: every AppImage row plus flake rows that
# versions.json marked updatable.
target_filter='[.outdated[] | select(.updatable == true)]'
manual_filter='[.outdated[] | select(.updatable != true) | .app] | join(", ")'

if [ "$#" -gt 0 ]; then
  names_json=$(printf '%s\n' "$@" | jq -R . | jq -s .)
  targets_json=$(jq -c --argjson names "$names_json" \
    '[.outdated[] | select(.updatable == true) | select(.app as $a | $names | index($a))]' "$status_file")
  manual=$(jq -r --argjson names "$names_json" \
    '[.outdated[] | select(.updatable != true) | select(.app as $a | $names | index($a)) | .app] | join(", ")' \
    "$status_file")
else
  targets_json=$(jq -c "$target_filter" "$status_file")
  manual=$(jq -r "$manual_filter" "$status_file")
fi

if [ -n "$manual" ]; then
  # Outdated but not marked updatable: never a target. Say what to do instead.
  echo "==> $manual is not updatable here: bump it by hand, then omni-apply"
fi

count=$(jq 'length' <<<"$targets_json")
if [ "$count" -eq 0 ]; then
  if [ -n "$manual" ]; then
    progress_write false "" 100 "$manual: bump it by hand, then omni-apply" ""
  else
    echo "==> everything is up to date"
    progress_write false "" 100 "Everything is up to date" ""
  fi
  exit 0
fi

apps_progress=$(jq -c '[.[] | {key:.app, value:{phase:"pending", percent:0, message:""}}] | from_entries' \
  <<<"$targets_json")
progress_write true "" 0 "Starting" ""

completed=0
while read -r entry; do
  app=$(jq -r '.app' <<<"$entry")
  display=$(jq -r '.displayName // .app' <<<"$entry")
  installed=$(jq -r '.installed | if . == "" then "none" else . end' <<<"$entry")
  latest=$(jq -r '.latest' <<<"$entry")
  kind=$(jq -r '.kind // "appimage"' <<<"$entry")

  echo "==> $app: $installed -> $latest"

  if [ "$kind" = "flake" ]; then
    input=$(jq -r --arg a "$app" '.[$a].input // ""' "$versions_file")
    repo=$(jq -r '.repo // ""' <<<"$entry")
    if ! bump_flake_pin "$app" "$input" "$repo" "$latest" "$display" "$completed"; then
      exit 1
    fi
    completed=$((completed + 1))
    set_app "$app" "done" 100 "Pinned $display $latest"
    progress_write true "$app" "$(overall_for "$completed" 0 "$count")" \
      "Pinned $display $latest" ""
    continue
  fi

  url=$(jq -r '.url' <<<"$entry")
  pinned_version=$(jq -r --arg a "$app" '.[$a].version // ""' "$versions_file")
  pinned_url=$(jq -r --arg a "$app" '.[$a].url // ""' "$versions_file")
  pinned_hash=$(jq -r --arg a "$app" '.[$a].hash // ""' "$versions_file")

  if [ "$pinned_version" = "$latest" ] && [ "$pinned_url" = "$url" ] && [ -n "$pinned_hash" ]; then
    echo "    already pinned at $latest — skipping download"
    set_app "$app" pin 90 "Already pinned $display $latest"
    progress_write true "$app" "$(overall_for "$completed" 100 "$count")" \
      "Pinned $display $latest" ""
  else
    if ! download_app "$app" "$url" "$display" "$latest" "$completed"; then
      exit 1
    fi

    echo "    hashing $app"
    set_app "$app" hash 85 "Hashing $display $latest"
    progress_write true "$app" "$(overall_for "$completed" 100 "$count")" \
      "Hashing $display $latest" ""
    hash=$(nix hash file --type sha256 --sri "$state_dir/downloads/$app.AppImage")

    echo "    pinning $app $latest ($hash)"
    set_app "$app" pin 90 "Pinning $display $latest"
    progress_write true "$app" "$(overall_for "$completed" 100 "$count")" \
      "Pinning $display $latest" ""

    tmp=$(mktemp)
    jq --arg a "$app" --arg v "$latest" --arg u "$url" --arg h "$hash" \
      '.[$a] |= (.version = $v | .url = $u | .hash = $h)' "$versions_file" >"$tmp"
    cat "$tmp" >"$versions_file"
    rm -f "$tmp" "$state_dir/downloads/$app.AppImage"
  fi

  completed=$((completed + 1))
  set_app "$app" "done" 100 "Installed $display $latest"
  progress_write true "$app" "$(overall_for "$completed" 0 "$count")" \
    "Pinned $display $latest" ""
done < <(jq -c '.[]' <<<"$targets_json")

echo "==> rebuilding system with $switch_cmd"
progress_write true "" 82 "Rebuilding system" ""

if ! command -v sudo >/dev/null 2>&1; then
  fail_all "sudo not found"
  exit 1
fi

if sudo -n "$switch_cmd"; then
  echo "==> switch complete"
  if [ -n "$flake_backup" ]; then
    rm -rf "$flake_backup"
    flake_backup=""
  fi
  progress_write true "" 95 "Re-checking versions" ""
  artcraft-check >/dev/null || true
  progress_write false "" 100 "Done" ""
  echo "==> done"
else
  fail_all "rebuild failed — flake pin restored; see the build output"
  exit 1
fi
