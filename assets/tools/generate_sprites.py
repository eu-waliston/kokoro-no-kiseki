#!/usr/bin/env python3
"""Folhas 4x4 (células 48x64): linhas baixo, esquerda, direita, cima; colunas = passos."""
from PIL import Image, ImageDraw

OUT, SKIN = (30, 22, 38, 255), '#f2c7a0'
CHARS = {  # cabelo, roupa, roupa escura, detalhe, pernas, estilo
    'akira':    ('#2b2a45', '#c8434a', '#8e2c3c', '#f2d16b', '#34406b', 'spiky'),
    'hikari':   ('#f0b85a', '#f4f1ea', '#c9c3d4', '#d9475a', '#c8434a', 'long'),
    'raiden':   ('#d8dbe6', '#3d5a80', '#293e5c', '#e0a84e', '#2a2e3f', 'tail'),
    'yume':     ('#e486b0', '#7d5ab5', '#58408a', '#8fe0d0', '#3b3158', 'ears'),
    'elder':    ('#e8e6e0', '#6f7a4f', '#4f5839', '#c29a66', '#4a3b32', 'bald'),
    'merchant': ('#5a3a2a', '#b5793f', '#875529', '#4f8a7a', '#3f342e', 'hat'),
}

def frame(spec, facing, step):
    hair, cloth, shade, trim, legs, style = spec
    im = Image.new('RGBA', (24, 32)); d = ImageDraw.Draw(im)
    R = lambda x0, y0, x1, y1, c: d.rectangle([x0, y0, x1, y1], fill=c)
    side = facing in ('left', 'right')
    bob = step % 2
    lift = {1: (2, 0), 3: (0, 2)}.get(step, (0, 0))
    xs = ((9, 11), (12, 14))
    if side and step % 2: xs = ((7, 9), (14, 16))  # passada aberta de perfil
    for (a, b), up in zip(xs, lift):
        R(a, 24, b, 30 - up, legs); R(a, 29 - up, b, 30 - up, '#3a2a2e')
    y = bob
    if style == 'long' and facing != 'down': R(7, 8 + y, 16, 22 + y, hair)
    R(8, 15 + y, 15, 25 + y, cloth); R(8, 23 + y, 15, 25 + y, shade); R(8, 21 + y, 15, 21 + y, trim)
    if facing == 'down': d.line([(10, 15 + y), (12, 19 + y), (14, 15 + y)], fill=trim)
    if side:
        R(11, 16 + y, 13, 21 + y, shade); R(11, 22 + y, 13, 23 + y, SKIN)
    else:
        for a in (6, 16):
            R(a, 16 + y, a + 1, 21 + y, shade); R(a, 22 + y, a + 1, 23 + y, SKIN)
    d.ellipse([6, 3 + y, 17, 15 + y], fill=SKIN)
    d.chord([6, 2 + y, 17, 13 + y], 180, 360, fill=hair)
    if facing == 'up': d.ellipse([6, 3 + y, 17, 14 + y], fill=hair)
    elif facing == 'down':
        R(6, 7 + y, 7, 12 + y, hair); R(16, 7 + y, 17, 12 + y, hair); R(8, 6 + y, 12, 7 + y, hair)
        R(9, 10 + y, 9, 11 + y, OUT); R(14, 10 + y, 14, 11 + y, OUT)
    else:  # desenhado olhando para a esquerda
        R(12, 6 + y, 17, 12 + y, hair); R(8, 10 + y, 8, 11 + y, OUT)
    if style == 'spiky':
        for x in (7, 10, 13, 16): d.polygon([(x - 1, 5 + y), (x, 1 + y), (x + 2, 4 + y)], fill=hair)
        R(7, 6 + y, 16, 6 + y, trim)
    if style == 'long' and facing == 'down': R(5, 8 + y, 6, 20 + y, hair); R(17, 8 + y, 18, 20 + y, hair)
    if style == 'long': R(15, 3 + y, 17, 4 + y, trim)
    if style == 'tail': R(15 if side else 11, 1 + y, 18 if side else 13, 5 + y, hair); R(11, 4 + y, 13, 4 + y, trim)
    if style == 'ears':
        for x in (6, 14): d.polygon([(x, 6 + y), (x + 1, y), (x + 4, 4 + y)], fill=hair, outline=trim)
    if style == 'bald':
        R(9, 2 + y, 14, 4 + y, SKIN)
        if facing != 'up': R(9, 13 + y, 13, 18 + y, hair)
    if style == 'hat':
        d.polygon([(4, 7 + y), (11, 1 + y), (19, 7 + y)], fill=trim); R(4, 7 + y, 19, 7 + y, shade)
    if facing == 'right': im = im.transpose(Image.FLIP_LEFT_RIGHT)
    edge = Image.new('RGBA', im.size)  # contorno escuro
    for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
        edge.paste(OUT, (dx, dy), im.getchannel('A'))
    edge.alpha_composite(im)
    return edge.resize((48, 64), Image.NEAREST)

sheets = Image.new('RGBA', (192, 256 * len(CHARS)))
for i, (name, spec) in enumerate(CHARS.items()):
    sheet = Image.new('RGBA', (192, 256))
    for row, facing in enumerate(('down', 'left', 'right', 'up')):
        for col in range(4): sheet.paste(frame(spec, facing, col), (col * 48, row * 64))
    sheet.save(f'assets/sprites/{name}_directional.png')
    frame(spec, 'down', 0).save(f'assets/sprites/{name}.png')
    sheets.paste(sheet, (0, 256 * i))
prev = Image.new('RGBA', (192 * 3, 512), '#4f7350')
for i in range(6):
    prev.alpha_composite(sheets.crop((0, 256 * i, 192, 256 * (i + 1))), (192 * (i % 3), 256 * (i // 3)))
prev.save('/tmp/sprites.png')
