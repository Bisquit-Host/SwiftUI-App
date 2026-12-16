#!/bin/zsh
# Builds the iOS app to every screenshot simulator, runs ScreenshotTests on all of them in parallel
# and generates a comparison page in ~/Downloads
#
# Usage: scripts/screenshots.sh [--screens calagopus-home,server-dashboard] [--devices "iPhone Duo,iPad Pro 13-inch (M5)"] [--skip-build]
#        scripts/screenshots.sh --page-only ~/Downloads/"Bisquit Screenshots <date>"   # regenerates the page, captures nothing

set -euo pipefail

SCRIPT_DIR=${0:A:h}
PROJECT_DIR=${SCRIPT_DIR:h}

DEVICES=("iPhone 18 Pro Max" "iPhone 13 mini" "iPhone Duo" "iPad Pro 13-inch (M5)")
LIGHT_DEVICES="iPhone 18 Pro Max"
SCREENS=""
SKIP_BUILD=0

while (( $# )); do
    case $1 in
        --screens) SCREENS=$2; shift 2 ;;
        --devices) DEVICES=("${(@s:,:)2}"); shift 2 ;;
        --skip-build) SKIP_BUILD=1; shift ;;
        --page-only)
            python3 -I "$SCRIPT_DIR/screenshots_page.py" --folder "${2:A}" && open "${2:A}/index.html"
            exit ;;
        *) echo "Unknown option: $1"; exit 64 ;;
    esac
done

RED=$'\e[31m'; GREEN=$'\e[32m'; BOLD=$'\e[1m'; RESET=$'\e[0m'
fail() { print -u2 "${RED}${BOLD}✖ $1${RESET}"; exit 1; }
step() { print "${BOLD}▸ $1${RESET}"; }

STAMP=$(date +"%Y-%m-%d %H.%M.%S")
OUTPUT_DIR="$HOME/Downloads/Bisquit Screenshots $STAMP"
WORK_DIR="${TMPDIR:-/tmp}/bisquit-screenshots/$STAMP"
DERIVED_DATA="$HOME/Library/Developer/Xcode/DerivedData/Bisquit-Host-Screenshots"
mkdir -p "$WORK_DIR"

# MARK: Simulators

step "Resolving simulators"
typeset -A UDIDS
DESTINATIONS=()

# Every simulator this script used is shut down when it exits, whether it succeeded or not
shutdown_simulators() {
    (( ${#UDIDS} )) || return 0
    print "${BOLD}▸ Shutting down simulators${RESET}"

    for udid in ${(v)UDIDS}; do
        xcrun simctl shutdown "$udid" 2>/dev/null || true
    done
}

trap shutdown_simulators EXIT

for name in $DEVICES; do
    udid=$(xcrun simctl list devices available -j | python3 -c '
import json, sys
name = sys.argv[1]
devices = json.load(sys.stdin)["devices"]
matches = [d["udid"] for runtime, list in devices.items() if "iOS" in runtime for d in list if d["name"] == name]
print(matches[-1] if matches else "")
' "$name")

    [[ -n $udid ]] || fail "Simulator \"$name\" doesn't exist"
    UDIDS[$name]=$udid
    DESTINATIONS+=(-destination "id=$udid")
    print "  $name → $udid"

    xcrun simctl boot "$udid" 2>/dev/null || true
done

for name in $DEVICES; do
    xcrun simctl bootstatus "${UDIDS[$name]}" -b >/dev/null
    xcrun simctl ui "${UDIDS[$name]}" appearance dark
    xcrun simctl status_bar "${UDIDS[$name]}" override --time "9:41" --batteryState charged --batteryLevel 100 \
        --cellularMode active --cellularBars 4 --wifiBars 3 --dataNetwork wifi 2>/dev/null || true

    if ! xcrun simctl listapps "${UDIDS[$name]}" | grep -q '"host.bisquit.Bisquit-host.debug"'; then
        fail "The Debug app isn't installed on \"$name\", so it can't be signed in. Install it, sign in and run again"
    fi
done

# MARK: Build

XCODEBUILD_ARGS=(
    -project "$PROJECT_DIR/Bisquit-Host.xcodeproj"
    -scheme Screenshots
    -configuration Debug
    -derivedDataPath "$DERIVED_DATA"
    -only-testing "UI Tests/ScreenshotTests"
    -enableCodeCoverage NO
)

if (( ! SKIP_BUILD )); then
    step "Building the iOS app and UI tests for ${#DEVICES} simulators"
    xcodebuild build-for-testing $XCODEBUILD_ARGS $DESTINATIONS > "$WORK_DIR/build.log" 2>&1 \
        || { tail -40 "$WORK_DIR/build.log"; fail "Build failed, full log: $WORK_DIR/build.log"; }
fi

# MARK: Test

# Appearance is switched with simctl, then each pass runs on its devices in parallel
TEST_STATUS=0
RESULT_BUNDLES=()

run_pass() {
    local appearance=$1
    shift
    local pass_destinations=()

    for name in "$@"; do
        xcrun simctl ui "${UDIDS[$name]}" appearance "$appearance"
        pass_destinations+=(-destination "id=${UDIDS[$name]}")
    done

    # The appearance change applies asynchronously
    sleep 3

    local bundle="$WORK_DIR/Screenshots-$appearance.xcresult"
    RESULT_BUNDLES+=("$bundle")

    TEST_RUNNER_SHOT_SCREENS="$SCREENS" \
    TEST_RUNNER_SHOT_APPEARANCE="$appearance" \
    xcodebuild test-without-building $XCODEBUILD_ARGS $pass_destinations \
        -resultBundlePath "$bundle" \
        -parallel-testing-enabled NO \
        -maximum-concurrent-test-simulator-destinations $# \
        >> "$WORK_DIR/test.log" 2>&1 || TEST_STATUS=$?
}

step "Capturing screenshots in dark"
run_pass dark $DEVICES

LIGHT_PASS=()

for name in "${(@s:,:)LIGHT_DEVICES}"; do
    if (( ${DEVICES[(Ie)$name]} )); then
        LIGHT_PASS+=("$name")
    fi
done

if (( ${#LIGHT_PASS} )); then
    step "Capturing screenshots in light on ${(j:, :)LIGHT_PASS}"
    run_pass light $LIGHT_PASS

    for name in $LIGHT_PASS; do
        xcrun simctl ui "${UDIDS[$name]}" appearance dark
    done
fi

shutdown_simulators
UDIDS=()

# MARK: Page

step "Exporting screenshots"
PAGE_ARGS=()

for bundle in $RESULT_BUNDLES; do
    export_dir="$WORK_DIR/attachments/${bundle:t:r}"
    mkdir -p "$export_dir"
    xcrun xcresulttool export attachments --path "$bundle" --output-path "$export_dir" >/dev/null 2>&1 || true
    PAGE_ARGS+=(--attachments "$export_dir" --result-bundle "$bundle")
done

mkdir -p "$OUTPUT_DIR"
PAGE_STATUS=0
python3 -I "$SCRIPT_DIR/screenshots_page.py" \
    $PAGE_ARGS \
    --output "$OUTPUT_DIR" \
    --devices "${(j:,:)DEVICES}" || PAGE_STATUS=$?

if (( TEST_STATUS != 0 || PAGE_STATUS != 0 )); then
    print -u2 "${RED}${BOLD}✖ Some devices failed, see the errors above. Test log: $WORK_DIR/test.log${RESET}"
fi

print "${GREEN}${BOLD}✔ $OUTPUT_DIR/index.html${RESET}"
open "$OUTPUT_DIR/index.html"
(( TEST_STATUS == 0 && PAGE_STATUS == 0 ))
