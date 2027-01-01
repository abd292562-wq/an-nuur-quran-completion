"""Sawirrada galka ka dooro kuwa kala duwan oo hal sawir isugu keen.

    python3 tool/contact_sheet.py GALKA NATIIJO.jpg
"""
import pathlib
import sys

from PIL import Image, ImageChops, ImageStat

keep = []
for f in sorted(pathlib.Path(sys.argv[1]).glob('*.png')):
    image = Image.open(f).convert('RGB')
    small = image.resize((60, 130))
    if not keep or sum(ImageStat.Stat(ImageChops.difference(small, keep[-1][1])).mean) / 3 > 2.5:
        keep.append((image, small))
keep = [image for image, _ in keep][-24:]
w = 300
h = w * keep[0].height // keep[0].width
sheet = Image.new('RGB', (w * 8, h * ((len(keep) + 7) // 8)), 'white')
for i, image in enumerate(keep):
    sheet.paste(image.resize((w, h), Image.LANCZOS), (w * (i % 8), h * (i // 8)))
sheet.save(sys.argv[2], quality=72)
print(len(keep), 'sawir', sheet.size)
