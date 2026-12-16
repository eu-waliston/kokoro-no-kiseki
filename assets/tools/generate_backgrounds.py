#!/usr/bin/env python3
"""Gera os três fundos (desenhados em 320x180, ampliados 2x). Coordenadas em 640x360.
Os obstáculos aqui devem coincidir com _is_blocked() em scripts/main.gd."""
import random, math
from PIL import Image, ImageDraw

def new(base, specks):
    im = Image.new('RGB', (320, 180), base); d = ImageDraw.Draw(im)
    for _ in range(2600):
        x, y = random.randrange(320), random.randrange(180)
        d.line([x, y, x + random.choice((0, 1)), y], fill=random.choice(specks))
    return im, d
def S(*v): return [n // 2 for n in v]
def rect(d, x, y, w, h, c, o=None): d.rectangle(S(x, y, x + w - 2, y + h - 2), fill=c, outline=o)
def oval(d, x, y, rx, ry, c): d.ellipse(S(x - rx, y - ry, x + rx, y + ry), fill=c)
def poly(d, pts, c): d.polygon([(x // 2, y // 2) for x, y in pts], fill=c)
def path(d, pts, edge, fill):
    for w, c in ((22, edge), (18, fill)):
        d.line([(x // 2, y // 2) for x, y in pts], fill=c, width=w, joint='curve')
    for x, y in pts[1:-1]: oval(d, x, y, 18, 18, fill)
def tree(d, x, y, r, dark, mid, light):
    oval(d, x, y + 4, r, r // 3, '#14241f')
    rect(d, x - 6, y - r, 12, r + 4, '#4a3029')
    for dx, dy, k, c in ((0, 0, 1, dark), (-.3, -.2, .75, mid), (-.4, -.4, .35, light)):
        oval(d, x + int(dx * r), y - r - 10 + int(dy * r), int(r * k), int(r * k * .85), c)
    for _ in range(r):
        px, py = x + random.randint(-r, r) * 7 // 10, y - r - 10 + random.randint(-r, r) * 6 // 10
        rect(d, px, py, 4, 4, random.choice((mid, light)))
def torii(d, x, y):
    for px in (x - 34, x + 26): rect(d, px, y - 66, 10, 68, '#a93a36', '#5c1f26')
    rect(d, x - 48, y - 76, 98, 10, '#c94b40', '#5c1f26'); rect(d, x - 40, y - 56, 82, 8, '#a93a36')
def house(d, x, y, w, h):
    rect(d, x, y, w, h, '#9a6e4c', '#3b2628')
    for px in range(x + 8, x + w - 6, 24): rect(d, px, y + 4, 4, h - 6, '#6f4a38')
    rect(d, x + w // 2 - 12, y + h - 34, 24, 34, '#3b2628')
    for px in (x + 14, x + w - 34): rect(d, px, y + 18, 20, 18, '#ffcf7a', '#4a3029')
    poly(d, [(x - 12, y + 10), (x + 16, y - 36), (x + w - 16, y - 36), (x + w + 12, y + 10)], '#4d3352')
    for row in range(y - 30, y + 8, 8): rect(d, x + 4, row, w - 8, 2, '#6b4a70')
    rect(d, x + 14, y - 40, w - 28, 6, '#7d5a7c')

def village():
    im, d = new('#4f7350', ('#5d855a', '#446548', '#6a915f'))
    path(d, [(120, 160), (240, 185), (380, 178), (660, 182)], '#8a6c4c', '#b79568')
    path(d, [(320, 180), (335, 80), (360, 20)], '#8a6c4c', '#b79568')
    path(d, [(300, 190), (290, 290), (300, 370)], '#8a6c4c', '#b79568')
    for x, y in ((30, 80), (480, 80), (60, 250)): house(d, x, y, 110, 60)
    oval(d, 550, 292, 58, 34, '#b9c4a0'); oval(d, 550, 292, 52, 29, '#3f7894')
    for x, y in ((525, 282), (560, 300), (545, 310)): rect(d, x, y, 20, 3, '#8fc3d0')
    torii(d, 345, 84)
    for x, y in ((52, 113), (570, 101), (448, 225)): rect(d, x - 3, y, 6, 30, '#3b2628')
    for x, y, r in ((225, 100, 32), (430, 115, 30), (215, 300, 30), (620, 75, 34), (5, 190, 30)):
        tree(d, x, y, r, '#b85c84', '#e58fad', '#ffc4d4')
    for _ in range(90): rect(d, random.randrange(640), random.randrange(60, 355), 4, 3, '#f2a9c0')
    return im

def forest():
    im, d = new('#1f4a3c', ('#2a5c47', '#183c34', '#35704f'))
    path(d, [(-20, 180), (120, 175), (230, 205), (360, 160), (480, 180), (660, 168)], '#4d4536', '#776749')
    path(d, [(360, 165), (430, 100), (492, 92)], '#4d4536', '#776749')
    oval(d, 492, 90, 46, 24, '#3a3050'); torii(d, 600, 150)
    for x, y in ((135, 86), (270, 245), (500, 80)):
        for dx in (-10, 8): oval(d, x + dx, y + 4, 8, 4, '#4f9d5c')
    for x in range(10, 660, 62):
        tree(d, x, 52 + random.randint(-8, 8), 34, '#123329', '#1d4d38', '#2f6b48')
    for x, y, r in ((35, 110, 30), (200, 130, 34), (70, 300, 36), (170, 330, 30), (400, 300, 34), (480, 335, 32), (585, 290, 36), (315, 115, 26)):
        tree(d, x, y, r, '#17402f', '#27603f', '#47875a')
    for _ in range(40):
        x, y = random.randrange(640), random.randrange(230, 350)
        oval(d, x, y, 6, 3, '#2f7a57'); rect(d, x, y - 4, 3, 3, random.choice(('#9fe8d0', '#d7b8ff')))
    return im

def shrine():
    im, d = new('#2b2740', ('#332e4b', '#242036'))
    for row, y in enumerate(range(60, 360, 30)):
        for x in range(-20 * (row % 2), 640, 40): rect(d, x, y, 40, 30, '#3d3856', '#2b2740')
    rect(d, 0, 0, 640, 60, '#1d1930')
    for x in range(20, 640, 80):
        rect(d, x, 8, 40, 44, '#3a2b45', '#6b4a58'); rect(d, x + 17, 8, 4, 44, '#6b4a58')
    rect(d, 0, 54, 640, 8, '#8a6a66')
    rect(d, 0, 158, 560, 48, '#7a2f49'); rect(d, 0, 162, 560, 3, '#d1a35e'); rect(d, 0, 199, 560, 3, '#d1a35e')
    oval(d, 318, 174, 72, 52, '#4a3d70'); oval(d, 318, 174, 62, 44, '#342c52')
    for k, c in ((0, '#57506f'), (1, '#6c6488'), (2, '#80789c')):
        rect(d, 548 + k * 10, 118 + k * 10, 92 - k * 10, 124 - k * 20, c, '#2b2740')
    poly(d, [(600, 120), (618, 148), (608, 182), (592, 182), (582, 148)], '#b06be0')
    poly(d, [(600, 126), (606, 150), (600, 176), (594, 150)], '#e7c4ff')
    for x in (100, 250, 390, 500):
        for y in (110, 290):
            oval(d, x, y + 2, 20, 8, '#1d1930'); rect(d, x - 12, y - 58, 24, 60, '#8c3f46', '#3d1f30')
            rect(d, x - 8, y - 56, 4, 54, '#b65a55'); rect(d, x - 16, y - 66, 32, 10, '#c29a66')
    for x in (175, 445):
        for y in (90, 260):
            oval(d, x, y, 14, 14, '#6e4a52'); rect(d, x - 5, y - 8, 10, 14, '#ffcf7a', '#3d1f30')
    return im

for name, fn in (('village', village), ('forest', forest), ('shrine', shrine)):
    random.seed(name)
    fn().resize((640, 360), Image.NEAREST).save(f'assets/backgrounds/{name}.png')
