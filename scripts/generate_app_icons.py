#!/usr/bin/env python3
"""Generate Android and iOS launcher icons from assets/branding/app_icon.svg.

Install the one-time generator dependencies with:
    python -m pip install pillow cairosvg
Run from the repository root (or invoke this script by path):
    python scripts/generate_app_icons.py
"""
from __future__ import annotations

import json
from io import BytesIO
from pathlib import Path

import cairosvg
from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
SOURCE = ROOT / "assets" / "branding" / "app_icon.svg"

ANDROID_SIZES = {
    "mipmap-mdpi": 48,
    "mipmap-hdpi": 72,
    "mipmap-xhdpi": 96,
    "mipmap-xxhdpi": 144,
    "mipmap-xxxhdpi": 192,
}

IOS_OUTPUTS = [
    ("Icon-App-20x20@1x.png", 20),
    ("Icon-App-20x20@2x.png", 40),
    ("Icon-App-20x20@3x.png", 60),
    ("Icon-App-29x29@1x.png", 29),
    ("Icon-App-29x29@2x.png", 58),
    ("Icon-App-29x29@3x.png", 87),
    ("Icon-App-40x40@1x.png", 40),
    ("Icon-App-40x40@2x.png", 80),
    ("Icon-App-40x40@3x.png", 120),
    ("Icon-App-60x60@2x.png", 120),
    ("Icon-App-60x60@3x.png", 180),
    ("Icon-App-76x76@1x.png", 76),
    ("Icon-App-76x76@2x.png", 152),
    ("Icon-App-83.5x83.5@2x.png", 167),
    ("Icon-App-1024x1024@1x.png", 1024),
]

# Keep the iPhone/iPad idiom mappings used by the project's AppIcon catalog.
IOS_ENTRIES = [
    ("20x20", "iphone", "Icon-App-20x20@2x.png", "2x"),
    ("20x20", "iphone", "Icon-App-20x20@3x.png", "3x"),
    ("29x29", "iphone", "Icon-App-29x29@1x.png", "1x"),
    ("29x29", "iphone", "Icon-App-29x29@2x.png", "2x"),
    ("29x29", "iphone", "Icon-App-29x29@3x.png", "3x"),
    ("40x40", "iphone", "Icon-App-40x40@2x.png", "2x"),
    ("40x40", "iphone", "Icon-App-40x40@3x.png", "3x"),
    ("60x60", "iphone", "Icon-App-60x60@2x.png", "2x"),
    ("60x60", "iphone", "Icon-App-60x60@3x.png", "3x"),
    ("20x20", "ipad", "Icon-App-20x20@1x.png", "1x"),
    ("20x20", "ipad", "Icon-App-20x20@2x.png", "2x"),
    ("29x29", "ipad", "Icon-App-29x29@1x.png", "1x"),
    ("29x29", "ipad", "Icon-App-29x29@2x.png", "2x"),
    ("40x40", "ipad", "Icon-App-40x40@1x.png", "1x"),
    ("40x40", "ipad", "Icon-App-40x40@2x.png", "2x"),
    ("76x76", "ipad", "Icon-App-76x76@1x.png", "1x"),
    ("76x76", "ipad", "Icon-App-76x76@2x.png", "2x"),
    ("83.5x83.5", "ipad", "Icon-App-83.5x83.5@2x.png", "2x"),
    ("1024x1024", "ios-marketing", "Icon-App-1024x1024@1x.png", "1x"),
]


def main() -> None:
    if not SOURCE.is_file():
        raise FileNotFoundError(f"Icon source not found: {SOURCE}")

    rendered = cairosvg.svg2png(
        url=str(SOURCE), output_width=1024, output_height=1024
    )
    master = Image.open(BytesIO(rendered)).convert("RGBA")
    branding_dir = ROOT / "assets" / "branding"
    master.save(branding_dir / "app_icon.png", optimize=True)

    android_root = ROOT / "android" / "app" / "src" / "main" / "res"
    for folder, size in ANDROID_SIZES.items():
        output_dir = android_root / folder
        output_dir.mkdir(parents=True, exist_ok=True)
        master.resize((size, size), Image.Resampling.LANCZOS).save(
            output_dir / "ic_launcher.png", optimize=True
        )

    ios_root = ROOT / "ios" / "Runner" / "Assets.xcassets" / "AppIcon.appiconset"
    ios_root.mkdir(parents=True, exist_ok=True)
    for filename, pixel_size in IOS_OUTPUTS:
        master.resize((pixel_size, pixel_size), Image.Resampling.LANCZOS).save(
            ios_root / filename, optimize=True
        )

    image_entries = [
        {"size": logical_size, "idiom": idiom, "filename": filename, "scale": scale}
        for logical_size, idiom, filename, scale in IOS_ENTRIES
    ]
    contents = {"images": image_entries, "info": {"version": 1, "author": "xcode"}}
    (ios_root / "Contents.json").write_text(
        json.dumps(contents, ensure_ascii=False, indent=2) + "\n", encoding="utf-8"
    )
    print(
        "Generated the 1024px master, Android launcher icons (5 densities), "
        "and iOS AppIcon assets (19 catalog entries)."
    )


if __name__ == "__main__":
    main()
