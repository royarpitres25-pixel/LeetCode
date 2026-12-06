import sys
from PIL import Image, ImageDraw, ImageFilter

S = 4096  # supersampled, downscaled to 1024
out = sys.argv[1]

# Diagonal gradient: app accent orange -> pink (same as the app's hero gradient)
a, b = (255, 107, 54), (255, 45, 120)
grad = Image.new("RGB", (S, S))
px = grad.load()
row = []
for i in range(2 * S):
    t = i / (2 * S - 1)
    row.append(tuple(int(a[k] + (b[k] - a[k]) * t) for k in range(3)))
for y in range(S):
    for x in range(S):
        px[x, y] = row[x + y]

img = grad.convert("RGBA")
layer = Image.new("RGBA", (S, S), (0, 0, 0, 0))
d = ImageDraw.Draw(layer)
W = (255, 255, 255, 255)

def poly(pts, w):
    d.line(pts, fill=W, width=w, joint="curve")
    r = w / 2
    for (x, y) in (pts[0], pts[-1]):
        d.ellipse([x - r, y - r, x + r, y + r], fill=W)

u = S / 1024
def P(x, y): return (x * u, y * u)

# Pull-up bar
poly([P(170, 250), P(854, 250)], int(44 * u))
# Arms: hand on bar -> elbow -> shoulder
lw = int(58 * u)
poly([P(330, 250), P(318, 420), P(430, 462)], lw)
poly([P(694, 250), P(706, 420), P(594, 462)], lw)
# Head (chin over the bar)
d.ellipse([*P(452, 280), *P(572, 400)], fill=W)
# Torso: tapered shape with rounded corners
torso = [P(418, 455), P(606, 455), P(572, 628), P(452, 628)]
d.polygon(torso, fill=W)
d.line(torso + [torso[0]], fill=W, width=int(44 * u), joint="curve")
# Legs: hip -> knee -> foot, feet together
lw = int(62 * u)
poly([P(472, 620), P(454, 760), P(484, 858)], lw)
poly([P(552, 620), P(570, 760), P(540, 858)], lw)

# Soft drop shadow for depth
shadow = Image.new("RGBA", (S, S), (0, 0, 0, 0))
shadow.paste((90, 0, 30, 90), (0, int(14 * u)), layer)
shadow = shadow.filter(ImageFilter.GaussianBlur(18 * u))
img = Image.alpha_composite(img, shadow)
img = Image.alpha_composite(img, layer)

img.convert("RGB").resize((1024, 1024), Image.LANCZOS).save(out)
