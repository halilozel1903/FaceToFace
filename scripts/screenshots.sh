#!/usr/bin/env bash
# Captures the README screenshots of the example app on iPhone Duo, iPhone and iPad simulators.
# Usage: HINGE=<path to the hinge tool> scripts/screenshots.sh duo
#        scripts/screenshots.sh others    # iPhone and iPad
#
# simctl can't fold a simulator, so the Duo captures use the hinge tool from
# artemnovichkov/iPhone-Duo-by-Examples (MIT), which CI checks out.
#
# The app writes tmp/screenshot-ready once a scene is on screen. A capture that is blank, or the
# same as the home screen, fails the script instead of being saved.
set -euo pipefail

# A simulator call can hang on a fresh runner. Every simctl call gets a time limit and is tried again when it runs out,
# and a boot that never finishes is retried once from a clean shutdown.
limit() { perl -e 'alarm shift; exec @ARGV or die "$!"' "$@"; }
xcrun() {
  if [ "${1:-}" != simctl ]; then command xcrun "$@"; return; fi
  if [ "${2:-}" != bootstatus ]; then
    local attempt status=0
    for attempt in 1 2 3; do
      status=0
      limit 180 /usr/bin/xcrun "$@" || status=$?
      [ "$status" -eq 142 ] || return "$status" # 142: stopped by the time limit
      echo "$(date +%T) no answer to: simctl ${*:2}" >&2
    done
    return "$status"
  fi
  echo "$(date +%T) waiting for the simulator to boot" >&2
  limit 420 /usr/bin/xcrun "$@" && return
  echo "$(date +%T) the simulator did not boot in time, starting it again" >&2
  limit 60 /usr/bin/xcrun simctl shutdown "$3" || true
  limit 420 /usr/bin/xcrun "$@"
}

SCHEME=AcrossTheTable
BUNDLE_ID=io.github.halilozel1903.AcrossTheTable
OUT=docs/screenshots
MIN_BYTES=40000
TARGET="${1:-duo}"
if [ "$TARGET" = duo ]; then : "${HINGE:?Set HINGE to the hinge tool}"; fi
mkdir -p "$OUT"

# pick_device <name pattern>...: the newest available simulator matching the first pattern that has one.
pick_device() {
  local pattern udid
  for pattern in "$@"; do
    udid=$(xcrun simctl list devices available -j | jq -r --arg pattern "$pattern" '
      [.devices | to_entries | sort_by(.key) | reverse | .[] | .value[] | select(.name | test($pattern))]
      | .[0].udid // empty')
    if [ -n "$udid" ]; then echo "$udid"; return; fi
  done
  echo "No simulator matches: $*" >&2
  exit 1
}

xcodebuild build -project "Example/$SCHEME.xcodeproj" -scheme "$SCHEME" \
  -destination 'generic/platform=iOS Simulator' -derivedDataPath build \
  CODE_SIGN_IDENTITY=- CODE_SIGNING_REQUIRED=NO DEVELOPMENT_TEAM= | tail -n 5
APP=$(find build/Build/Products -maxdepth 2 -name "$SCHEME.app" | head -n 1)
[ -n "$APP" ] || { echo "$SCHEME.app was not built" >&2; exit 1; }

# The hinge tool talks to the simulator as well, so it gets the same treatment.
hinge() {
  local attempt status=0
  for attempt in 1 2 3; do
    echo "$(date +%T) hinge ${*:3}" >&2
    status=0
    limit 120 "$HINGE" "$@" || status=$?
    [ "$status" -ne 0 ] || return 0
    echo "$(date +%T) hinge ended with status $status (attempt $attempt)" >&2
    sleep 5
  done
  return "$status"
}

UDID=""; IS_DUO=""; HOME_SHOT=$(mktemp -d)/home.png

screenshot() {
  if [ -n "$IS_DUO" ]; then hinge -d "$UDID" screenshot "$1"; else xcrun simctl io "$UDID" screenshot "$1"; fi
}

# start <udid> [duo]
start() {
  UDID="$1"; IS_DUO="${2:-}"
  xcrun simctl shutdown all > /dev/null 2>&1 || true
  xcrun simctl boot "$UDID"
  xcrun simctl bootstatus "$UDID" -b
  xcrun simctl status_bar "$UDID" override --time "9:41" --batteryState charged --batteryLevel 100 || true
  xcrun simctl install "$UDID" "$APP"
  if [ -n "$IS_DUO" ]; then hinge -d "$UDID" open; fi
  # System banners show up shortly after the first boot. Let them pass.
  sleep 45
  screenshot "$HOME_SHOT"
}

# capture <scene> <file name>
capture() {
  local scene="$1" file="$OUT/$2.png" container marker attempt waited
  container=$(xcrun simctl get_app_container "$UDID" "$BUNDLE_ID" data)
  marker="$container/tmp/screenshot-ready"
  for attempt in 1 2 3; do
    xcrun simctl terminate "$UDID" "$BUNDLE_ID" 2> /dev/null || true
    rm -f "$marker"
    xcrun simctl launch "$UDID" "$BUNDLE_ID" -screenshot "$scene"
    waited=0
    while [ ! -f "$marker" ] && [ "$waited" -lt 60 ]; do sleep 1; waited=$((waited + 1)); done
    sleep $((attempt * 3))
    screenshot "$file"
    if [ -f "$marker" ] && [ "$(wc -c < "$file")" -gt "$MIN_BYTES" ] && ! cmp -s "$file" "$HOME_SHOT"; then
      echo "Captured $file ($(wc -c < "$file") bytes)"
      return
    fi
    echo "$2 is not on screen yet (attempt $attempt)"
  done
  rm -f "$file"
  echo "Could not capture $2" >&2
  exit 1
}

case "$TARGET" in
  duo)
    start "$(pick_device '^iPhone Duo$')" duo
    hinge -d "$UDID" posture
    capture phrasebook duo-flat
    capture scoreboard duo-scoreboard
    hinge -d "$UDID" 110
    sleep 4
    hinge -d "$UDID" posture
    capture phrasebook duo-folded
    ;;
  others)
    start "$(pick_device '^iPhone [0-9]+ Pro$' '^iPhone [0-9]+$')"
    capture duel iphone-duel

    start "$(pick_device '^iPad Pro 11' '^iPad Air 11' '^iPad')"
    capture scoreboard ipad-scoreboard
    ;;
  *) echo "Unknown target: $TARGET (use duo or others)" >&2; exit 1 ;;
esac
