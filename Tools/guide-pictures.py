#!/usr/bin/env python3
"""Cuts the raw guide pictures (Tools/guide-shots.sh) into the asset catalogue.

    python3 Tools/guide-pictures.py <folder with day/ and night/>

The area of each part (top...bottom in points of the iPhone screen) is read from App/Sources/Guide.swift, so the
circles placed there always match the cut. Each picture becomes App/Resources/Assets.xcassets/guide-<name>.imageset
with a day and a night (dark appearance) JPEG at 2 pixels a point: the app follows the device's look with no code.
"""
import json, os, re, sys
from PIL import Image

root = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
raw = sys.argv[1]
guide = open(os.path.join(root, "App/Sources/Guide.swift")).read()
parts = re.findall(r'picture: "([a-z]+)", area: (\d+)\.\.\.(\d+)', guide)
assets = os.path.join(root, "App/Resources/Assets.xcassets")
for name, top, bottom in parts:
    top, bottom = int(top), int(bottom)
    if not os.path.exists(os.path.join(raw, 'day', f'{name}.png')): continue  # only retaken parts
    folder = os.path.join(assets, f"guide-{name}.imageset")
    os.makedirs(folder, exist_ok=True)
    images = []
    for look, file in (("day", f"{name}-day.jpg"), ("night", f"{name}-night.jpg")):
        im = Image.open(os.path.join(raw, look, f"{name}.png")).convert("RGB")
        k = im.width / 402
        cut = im.crop((0, round(top * k), im.width, round(bottom * k)))
        cut = cut.resize((804, round((bottom - top) * 2)), Image.LANCZOS)
        cut.save(os.path.join(folder, file), "JPEG", quality=80, optimize=True)
        entry = {"filename": file, "idiom": "universal"}
        if look == "night":
            entry["appearances"] = [{"appearance": "luminosity", "value": "dark"}]
        images.append(entry)
    json.dump({"images": images, "info": {"author": "xcode", "version": 1}},
              open(os.path.join(folder, "Contents.json"), "w"), indent=2)
    print(name, top, bottom)
