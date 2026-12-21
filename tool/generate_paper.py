"""Generates the warm watercolour paper grain overlay used by every scene.
Output: assets/textures/paper.png (512x512, tileable, RGBA, mostly transparent grain)."""
import random, sys
from PIL import Image, ImageFilter, ImageChops

def main(out):
    random.seed(7)
    n = 512
    noise = Image.effect_noise((n, n), 40).filter(ImageFilter.GaussianBlur(0.8))
    coarse = Image.effect_noise((n // 8, n // 8), 60).resize((n, n), Image.BICUBIC).filter(ImageFilter.GaussianBlur(6))
    mix = ImageChops.blend(noise, coarse, 0.45)
    # make it tileable by mirroring blend of offset copy
    off = ImageChops.offset(mix, n // 2, n // 2)
    mask = Image.new('L', (n, n))
    px = mask.load()
    for y in range(n):
        for x in range(n):
            dx = min(x, n - 1 - x) / (n / 2)
            dy = min(y, n - 1 - y) / (n / 2)
            px[x, y] = int(255 * min(dx, dy))
    tile = Image.composite(mix, off, mask)
    # fibres
    img = Image.new('RGBA', (n, n), (0, 0, 0, 0))
    tp = tile.load()
    ip = img.load()
    for y in range(n):
        for x in range(n):
            v = tp[x, y]
            d = v - 128
            if d > 0:
                ip[x, y] = (255, 250, 240, min(60, d))
            else:
                ip[x, y] = (150, 120, 90, min(46, -d))
    from PIL import ImageDraw
    dr = ImageDraw.Draw(img)
    for _ in range(140):
        x, y = random.randrange(n), random.randrange(n)
        l = random.randint(6, 22)
        dx, dy = random.uniform(-1, 1), random.uniform(-1, 1)
        dr.line([(x, y), (x + dx * l, y + dy * l)], fill=(140, 110, 80, 26), width=1)
    img.save(out)

if __name__ == '__main__':
    main(sys.argv[1])
