"""Turns the screenshots exported from the ScreenshotTests result bundle into a comparison page

Regenerate the page of an existing run without capturing anything:
    python3 scripts/screenshots_page.py --folder ~/Downloads/"Bisquit Screenshots <date>"

Attachments are named `shot|<device>|<pose>|<appearance>|<order>|<screen>` by the test
"""

import argparse
import json
import re
import shutil
import subprocess
import sys
from datetime import datetime
from pathlib import Path

POSE_ORDER = ["default", "folded", "unfolded"]
APPEARANCE_ORDER = ["dark", "light"]
DATA_FILE = "screenshots.json"
THUMBNAIL_HEIGHT = 1280
SHOT_PATTERN = re.compile(r"shot\|([^|]+)\|([^|]+)\|([^|]+)\|(\d+)\|([A-Za-z0-9-]+)")


# Physical specs used to draw each device at its real size inside a frame
# ppi: pixels per inch of the display, radius: display corner radius in points, bezel: border around the display in millimetres
# Screen corner radii come from the Simulator's screen masks (/Library/Developer/CoreSimulator/Profiles/DeviceTypes)
# The iPhone Duo's ppi isn't published, so it uses the same density as other current 3x iPhones
DEVICE_SPECS = {
    "iPhone 13 mini": {"kind": "phone", "ppi": 476, "scale": 3, "radius": 44, "bezel": 2.6},
    "iPhone 18 Pro Max": {"kind": "phone", "ppi": 460, "scale": 3, "radius": 55.7, "bezel": 1.9},
    "iPad Pro 13-inch (M5)": {"kind": "tablet", "ppi": 264, "scale": 2, "radius": 25.2, "bezel": 6.5},
    "iPhone Duo": {
        "kind": "foldable", "ppi": 460, "scale": 3, "bezel": 2.2,
        # Outer display (folded) and inner display, told apart by the screenshot's stored pixel width
        # The inner display's screenshots are stored portrait with an EXIF tag that rotates them to landscape
        "displays": {1398: {"radius": 49.5}, 2006: {"radius": 44.8}},
    },
}


def device_spec(device):
    if device in DEVICE_SPECS:
        return DEVICE_SPECS[device]

    if device.startswith("iPad"):
        return {"kind": "tablet", "ppi": 264, "scale": 2, "radius": 25, "bezel": 6.5}

    return {"kind": "phone", "ppi": 460, "scale": 3, "radius": 50, "bezel": 2.2}


def png_orientation(data):
    """EXIF orientation from a PNG's eXIf chunk, 1 when there is none"""
    index = 8

    while index + 8 <= len(data):
        length = int.from_bytes(data[index:index + 4], "big")
        kind = data[index + 4:index + 8]

        if kind == b"eXIf":
            exif = data[index + 8:index + 8 + length]
            order = "big" if exif[:2] == b"MM" else "little"
            ifd = int.from_bytes(exif[4:8], order)
            count = int.from_bytes(exif[ifd:ifd + 2], order)

            for entry in range(count):
                start = ifd + 2 + entry * 12

                if int.from_bytes(exif[start:start + 2], order) == 0x0112:
                    return int.from_bytes(exif[start + 8:start + 10], order)

            return 1

        if kind == b"IDAT":
            return 1

        index += 12 + length

    return 1


def png_size(path):
    """Stored pixel size and the size it's shown at once its EXIF rotation is applied"""
    data = Path(path).read_bytes()
    width, height = int.from_bytes(data[16:20], "big"), int.from_bytes(data[20:24], "big")
    rotated = png_orientation(data) in (5, 6, 7, 8)
    return (width, height), (height, width) if rotated else (width, height)


def make_frames(data, output_dir):
    """Physical size of each device variant in inches, measured from one of its screenshots"""
    frames = {}

    for variant in data["variants"]:
        path = next((data["images"][key] for key in data["images"] if key.endswith(f'/{variant["id"]}')), None)

        if not path or not (output_dir / path).exists():
            continue

        (stored_width, _), (width, height) = png_size(output_dir / path)
        spec = device_spec(variant["device"])
        display = spec.get("displays", {}).get(stored_width, {})
        radius_points = display.get("radius", spec.get("radius", 40))

        frames[variant["id"]] = {
            "kind": spec["kind"],
            "width": width / spec["ppi"],
            "height": height / spec["ppi"],
            "radius": radius_points * spec["scale"] / spec["ppi"],
            "bezel": spec["bezel"] / 25.4,
        }

    return frames


def slug(text):
    return re.sub(r"[^a-z0-9]+", "-", text.lower()).strip("-")


def find_shot_name(attachment):
    for value in attachment.values():
        if isinstance(value, str) and (match := SHOT_PATTERN.search(value)):
            return match

    return None


def load_shots(attachments_dir):
    manifest_path = attachments_dir / "manifest.json"

    if not manifest_path.exists():
        return []

    shots = []

    for test in json.loads(manifest_path.read_text()):
        for attachment in test.get("attachments", []):
            match = find_shot_name(attachment)

            if not match:
                continue

            device, pose, appearance, order, screen = match.groups()
            shots.append({
                "device": device,
                "pose": pose,
                "appearance": appearance,
                "order": int(order),
                "screen": screen,
                "source": attachments_dir / attachment["exportedFileName"],
            })

    return shots


def load_errors(result_bundle):
    if not result_bundle.exists():
        return [f"No test results were produced ({result_bundle.name} is missing), check the test log"]

    # The summary merges identical failures across devices, so read the per-device test tree
    try:
        output = subprocess.run(
            ["xcrun", "xcresulttool", "get", "test-results", "tests", "--path", str(result_bundle)],
            capture_output=True, text=True, check=True,
        ).stdout
        tree = json.loads(output)
    except (subprocess.CalledProcessError, json.JSONDecodeError) as error:
        return [f"Couldn't read the test results: {error}"]

    errors = []

    def walk(node, device):
        if node.get("nodeType") == "Device":
            device = node.get("name", device)

        if node.get("nodeType") == "Failure Message":
            text = node.get("name", "Unknown failure")

            if "SCREENSHOT_ERROR: " in text:
                text = text.split("SCREENSHOT_ERROR: ", 1)[1]
            else:
                # XCTest failures carry a long element dump, the first line is enough
                text = f"{device}: {text.splitlines()[0]}" if device else text.splitlines()[0]

            if text not in errors:
                errors.append(text)

        for child in node.get("children", []):
            walk(child, device)

    for node in tree.get("testNodes", []):
        walk(node, None)

    return errors


def variant_key(shot, devices):
    device_index = devices.index(shot["device"]) if shot["device"] in devices else len(devices)
    pose_index = POSE_ORDER.index(shot["pose"]) if shot["pose"] in POSE_ORDER else len(POSE_ORDER)
    appearance_index = APPEARANCE_ORDER.index(shot["appearance"]) if shot["appearance"] in APPEARANCE_ORDER else 9
    return (device_index, pose_index, appearance_index, shot["device"], shot["pose"], shot["appearance"])


def build(shots, errors, devices, output_dir):
    images_dir = output_dir / "images"
    variants = {}
    screens = {}
    captured_devices = set()

    for shot in shots:
        variant_id = f'{slug(shot["device"])}__{shot["pose"]}__{shot["appearance"]}'
        variants[variant_id] = shot
        screens.setdefault(shot["screen"], shot["order"])
        captured_devices.add(shot["device"])

        target = images_dir / shot["screen"] / f"{variant_id}.png"
        target.parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(shot["source"], target)
        shot["path"] = f'images/{shot["screen"]}/{variant_id}.png'
        shot["variant"] = variant_id

    for device in devices:
        if device not in captured_devices:
            errors.append(f"No screenshots were captured on {device}")

    ordered_variants = sorted(variants.values(), key=lambda shot: variant_key(shot, devices))
    variant_list = [{
        "id": shot["variant"],
        "device": shot["device"],
        "pose": shot["pose"] if shot["pose"] != "default" else "",
        "appearance": shot["appearance"],
    } for shot in ordered_variants]

    data = {
        "screens": [name for name, _ in sorted(screens.items(), key=lambda item: item[1])],
        "variants": variant_list,
        "images": {f'{shot["screen"]}/{shot["variant"]}': shot["path"] for shot in shots},
        "errors": errors,
        "date": datetime.now().strftime("%d %b %Y, %H:%M"),
    }

    (output_dir / DATA_FILE).write_text(json.dumps(data, indent=2))
    render(data, output_dir)
    return data


def make_thumbnails(data, output_dir):
    """Downscaled copies keep the whiteboard light enough to move around at full frame rate"""
    thumbnails = {}

    for key, path in data["images"].items():
        source = output_dir / path
        thumbnail = output_dir / "thumbs" / Path(path).relative_to("images")

        if source.exists() and not thumbnail.exists():
            thumbnail.parent.mkdir(parents=True, exist_ok=True)
            subprocess.run(
                ["sips", "--resampleHeight", str(THUMBNAIL_HEIGHT), str(source), "--out", str(thumbnail)],
                capture_output=True, check=False,
            )

        thumbnails[key] = thumbnail.relative_to(output_dir).as_posix() if thumbnail.exists() else path

    return thumbnails


def render(data, output_dir):
    data = {**data, "thumbnails": make_thumbnails(data, output_dir), "frames": make_frames(data, output_dir)}
    template = (Path(__file__).parent / "screenshots_page.html").read_text()
    page = template.replace("/*DATA*/null", json.dumps(data))
    (output_dir / "index.html").write_text(page)


def main():
    parser = argparse.ArgumentParser(description="Generates the screenshot comparison page")
    parser.add_argument("--folder", type=Path, help="Regenerate index.html for an existing screenshots folder, nothing is captured")
    parser.add_argument("--attachments", type=Path, action="append", default=[])
    parser.add_argument("--result-bundle", type=Path, action="append", default=[])
    parser.add_argument("--output", type=Path)
    parser.add_argument("--devices", default="")
    args = parser.parse_args()

    if args.folder:
        data_path = args.folder / DATA_FILE

        if not data_path.exists():
            print(f"\033[31m\033[1m✖ {data_path} doesn't exist, so this folder wasn't made by screenshots.sh\033[0m", file=sys.stderr)
            return 1

        data = json.loads(data_path.read_text())
        render(data, args.folder)
        print(f"✔ {args.folder / 'index.html'}")
        return 0

    if not (args.attachments and args.result_bundle and args.output):
        parser.error("pass --folder, or --attachments, --result-bundle and --output")

    devices = [device for device in args.devices.split(",") if device]
    shots = [shot for folder in args.attachments for shot in load_shots(folder)]
    errors = [error for bundle in args.result_bundle for error in load_errors(bundle)]
    data = build(shots, errors, devices, args.output)

    print(f'  {len(shots)} screenshots, {len(data["screens"])} screens, {len(data["variants"])} device variants')

    for error in data["errors"]:
        print(f"\033[31m\033[1m  ✖ {error}\033[0m", file=sys.stderr)

    return 1 if data["errors"] else 0


if __name__ == "__main__":
    sys.exit(main())
