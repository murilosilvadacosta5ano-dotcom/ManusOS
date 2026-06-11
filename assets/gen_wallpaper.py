#!/usr/bin/env python3
"""ManusOS - Gerador de Wallpaper"""
import sys
import os
from PIL import Image, ImageDraw, ImageFont, ImageFilter
import math
import random

if len(sys.argv) < 2:
    print("Uso: gen_wallpaper.py <output_dir>")
    sys.exit(1)

output_dir = sys.argv[1]
os.makedirs(output_dir, exist_ok=True)

WIDTH, HEIGHT = 1920, 1080

# Criar imagem base com gradiente
img = Image.new('RGB', (WIDTH, HEIGHT))

for y in range(HEIGHT):
    for x in range(WIDTH):
        nx = x / WIDTH
        ny = y / HEIGHT
        diag = (nx + ny) / 2
        r = int(15 + 25 * (1 - diag))
        g = int(10 + 20 * (1 - diag * 0.8))
        b = int(40 + 60 * (1 - diag * 0.5))
        img.putpixel((x, y), (r, g, b))

# Estrelas
random.seed(42)
for _ in range(200):
    x = random.randint(0, WIDTH-1)
    y = random.randint(0, HEIGHT-1)
    size = random.randint(1, 3)
    opacity = random.randint(80, 200)
    for dx in range(-size, size+1):
        for dy in range(-size, size+1):
            if 0 <= x+dx < WIDTH and 0 <= y+dy < HEIGHT:
                dist = math.sqrt(dx*dx + dy*dy)
                if dist <= size:
                    factor = 1 - dist/size
                    px = img.getpixel((x+dx, y+dy))
                    new_val = tuple(min(255, int(c + opacity * factor)) for c in px)
                    img.putpixel((x+dx, y+dy), new_val)

# Bokeh
overlay = Image.new('RGBA', (WIDTH, HEIGHT), (0, 0, 0, 0))
overlay_draw = ImageDraw.Draw(overlay)

bokeh_colors = [
    (89, 180, 250, 15),
    (203, 166, 247, 12),
    (148, 226, 213, 10),
    (245, 194, 231, 8),
]

for _ in range(30):
    x = random.randint(-100, WIDTH+100)
    y = random.randint(-100, HEIGHT+100)
    radius = random.randint(50, 200)
    color = random.choice(bokeh_colors)
    for r in range(radius, 0, -2):
        alpha = int(color[3] * (1 - r/radius))
        overlay_draw.ellipse([x-r, y-r, x+r, y+r], fill=(color[0], color[1], color[2], alpha))

img = img.convert('RGBA')
img = Image.alpha_composite(img, overlay)
img = img.convert('RGB')
img = img.filter(ImageFilter.GaussianBlur(radius=1))

# Texto
draw = ImageDraw.Draw(img)
try:
    font = ImageFont.truetype("/usr/share/fonts/truetype/noto/NotoSans-Bold.ttf", 28)
except:
    try:
        font = ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf", 28)
    except:
        font = ImageFont.load_default()

text = "ManusOS"
bbox = draw.textbbox((0, 0), text, font=font)
tw = bbox[2] - bbox[0]
x_pos = (WIDTH - tw) // 2
y_pos = HEIGHT - 80
draw.text((x_pos, y_pos), text, fill=(255, 255, 255), font=font)

output_path = os.path.join(output_dir, "wallpaper.png")
img.save(output_path, 'PNG')
print(f"[ManusOS] Wallpaper gerado: {output_path}")
