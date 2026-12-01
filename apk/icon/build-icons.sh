#!/bin/sh
# Genera los íconos (web y Android) desde art.svg. Uso: sh apk/icon/build-icons.sh
set -e
cd "$(dirname "$0")"
T=$(mktemp -d)
sed 's/SCALE/0.92/' art.svg > $T/full.svg
sed 's/SCALE/0.66/' art.svg > $T/mask.svg
sed 's/SCALE/0.66/; s|<rect width="512" height="512" fill="url(#bg)"/>||' art.svg > $T/fg.svg
node render.js $T/full.svg $T/full.png 1024
node render.js $T/mask.svg $T/mask.png 1024
node render.js $T/fg.svg $T/fg.png 1024
python3 - "$T" <<'PY'
import sys, os
from PIL import Image, ImageDraw
T = sys.argv[1]
R = '../../android/app/src/main/res'
full, mask, fg = (Image.open(f'{T}/{n}.png').convert('RGBA') for n in ('full', 'mask', 'fg'))
def rounded(im, size, radius):
    im = im.resize((size, size), Image.LANCZOS)
    m = Image.new('L', (size, size), 0); ImageDraw.Draw(m).rounded_rectangle((0, 0, size - 1, size - 1), radius=radius, fill=255)
    out = Image.new('RGBA', (size, size)); out.paste(im, (0, 0), m); return out
def circle(im, size):
    im = im.resize((size, size), Image.LANCZOS)
    m = Image.new('L', (size, size), 0); ImageDraw.Draw(m).ellipse((0, 0, size - 1, size - 1), fill=255)
    out = Image.new('RGBA', (size, size)); out.paste(im, (0, 0), m); return out
dens = {'mdpi': 1, 'hdpi': 1.5, 'xhdpi': 2, 'xxhdpi': 3, 'xxxhdpi': 4}
for d, k in dens.items():
    L = int(48 * k); F = int(108 * k)
    rounded(mask, L, int(L * .2)).save(f'{R}/mipmap-{d}/ic_launcher.png')
    circle(mask, L).save(f'{R}/mipmap-{d}/ic_launcher_round.png')
    fg.resize((F, F), Image.LANCZOS).save(f'{R}/mipmap-{d}/ic_launcher_foreground.png')
# Splash (pantallas viejas): fondo oscuro con el oso al centro
for root, dirs, files in os.walk(R):
    for f in files:
        if f == 'splash.png':
            p = os.path.join(root, f); w, h = Image.open(p).size
            bg = Image.new('RGBA', (w, h), (18, 21, 18, 255)); s = int(min(w, h) * .42)
            bg.alpha_composite(fg.resize((s, s), Image.LANCZOS), ((w - s) // 2, (h - s) // 2)); bg.convert('RGB').save(p)
# Web / PWA
W = '../..'
mask.resize((512, 512), Image.LANCZOS).save(f'{W}/icon-maskable-512.png')
rounded(full, 512, 110).save(f'{W}/icon-512.png')
rounded(full, 192, 42).save(f'{W}/icon-192.png')
full.resize((180, 180), Image.LANCZOS).convert('RGB').save(f'{W}/apple-touch-icon.png')
rounded(full, 32, 7).save(f'{W}/favicon-32.png')
print('íconos listos')
PY
sed 's/SCALE/0.92/' art.svg > ../../icon.svg
rm -rf $T
