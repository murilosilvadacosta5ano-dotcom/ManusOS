#!/usr/bin/env python3
"""ManusOS - Gerador de imagens Plymouth (boot splash)"""
import sys
import os
from PIL import Image, ImageDraw, ImageFont
import math

if len(sys.argv) < 2:
    print("Uso: gen_plymouth.py <output_dir>")
    sys.exit(1)

output_dir = sys.argv[1]
os.makedirs(output_dir, exist_ok=True)

# === Logo ===
logo_size = (300, 120)
logo = Image.new('RGBA', logo_size, (0, 0, 0, 0))
draw = ImageDraw.Draw(logo)

# Círculo decorativo
cx, cy = 60, 60
for r in range(40, 0, -1):
    alpha = int(255 * (r / 40.0) * 0.8)
    color = (89, 180, 250, alpha)
    draw.ellipse([cx-r, cy-r, cx+r, cy+r], fill=color)

try:
    font = ImageFont.truetype("/usr/share/fonts/truetype/noto/NotoSans-Bold.ttf", 42)
except:
    try:
        font = ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf", 42)
    except:
        font = ImageFont.load_default()

draw.text((110, 35), "ManusOS", fill=(255, 255, 255, 240), font=font)
logo.save(os.path.join(output_dir, "logo.png"))

# === Progress Box ===
bar_width, bar_height = 400, 8
progress_box = Image.new('RGBA', (bar_width, bar_height), (0, 0, 0, 0))
draw = ImageDraw.Draw(progress_box)
draw.rounded_rectangle([0, 0, bar_width-1, bar_height-1], radius=4, fill=(50, 50, 70, 180))
progress_box.save(os.path.join(output_dir, "progress_box.png"))

# === Progress Bar ===
progress_bar = Image.new('RGBA', (bar_width, bar_height), (0, 0, 0, 0))
for x in range(bar_width):
    ratio = x / bar_width
    r = int(89 + (203 - 89) * ratio)
    g = int(180 + (166 - 180) * ratio)
    b = int(250 + (247 - 250) * ratio)
    for y in range(bar_height):
        progress_bar.putpixel((x, y), (r, g, b, 220))

mask = Image.new('L', (bar_width, bar_height), 0)
mask_draw = ImageDraw.Draw(mask)
mask_draw.rounded_rectangle([0, 0, bar_width-1, bar_height-1], radius=4, fill=255)
progress_bar.putalpha(mask)
progress_bar.save(os.path.join(output_dir, "progress_bar.png"))

print(f"[ManusOS] Plymouth images geradas em: {output_dir}")
