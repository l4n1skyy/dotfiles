# The picture fetch shows, still (no spinning logo): a hooded penitent of our
# own, a tall capirote with a wreath of thorns, slit eye holes that bleed, the
# bib over a dark red cloak, a gold rope at the waist. No background.
# python3 fetch-art.py > fetch-art.ans   (skyyapptheme puts it in
# ~/.config/fetch/art.ans; skyyfetch shows it beside fetch's info.)
# Each terminal cell holds two pixels (upper and lower half block).
W, H = 26, 42
g = [['.'] * W for _ in range(H)]
cx = (W - 1) / 2
def put(x, y, c):
    if 0 <= x < W and 0 <= y < H: g[y][x] = c
def span(y, hw, shade):
    l = int(round(cx - hw)); r = int(round(cx + hw))
    for x in range(l, r + 1):
        f = (x - l) / max(1, r - l)
        put(x, y, shade(f, x, y))
bone = lambda f, x, y: 'B' if f < 0.4 else ('b' if f < 0.78 else 'd')
cloak = lambda f, x, y: 'L' if f < 0.2 else ('C' if f < 0.7 else 'c')
# cloak (behind everything): shoulders to the hem
for y in range(27, H):
    hw = min(12.0, 7 + (y - 27) * 0.9)
    span(y, hw, cloak)
# capirote cone
for y in range(0, 17):
    span(y, 0.5 + y * 0.36, bone)
# hood face and bib, widening, then narrowing to a point on the chest
for y in range(17, 27):
    span(y, 6.3 + (y - 17) * 0.12, bone)
for y in range(27, 36):
    span(y, max(0.5, 7.3 - (y - 27) * 0.85), bone)
# eye holes, slanted slits, rimmed with blood
for x, y in [(8, 20), (9, 20), (10, 21), (9, 21), (17, 20), (16, 20), (15, 21), (16, 21)]:
    put(x, y, 'K')
for x, y in [(8, 21), (17, 21), (10, 20), (15, 20)]:
    put(x, y, 'r')
# blood running from the eyes: thin drips of uneven length, darker as they run
streaks = [(9, 22, 4), (10, 22, 9), (8, 22, 2), (15, 22, 10), (16, 22, 5), (17, 22, 2)]
for x, y0, n in streaks:
    for i in range(n):
        put(x, y0 + i, 'H' if i == 0 else ('R' if i < n - 2 else 'r'))
put(10, 31, 'r'); put(15, 32, 'R'); put(15, 33, 'r')
# thorn wreath round the base of the cone
for y in (14, 15):
    span(y, 7.2, lambda f, x, y: 'T' if (x + y) % 3 else 't')
for x, y in [(5, 13), (8, 12), (12, 13), (16, 12), (19, 13), (20, 16), (6, 16), (11, 16), (15, 16), (4, 15), (21, 14)]:
    put(x, y, 'T')
for x, y in [(8, 11), (16, 11), (21, 13), (3, 16)]:
    put(x, y, 't')
# rope at the waist with a knot and a hanging end
for x in range(3, 23):
    put(x, 37, 'G' if x % 2 else 'g')
for y in range(38, 42):
    put(13, y, 'g' if y % 2 else 'G')
pal = {'B': (226, 214, 188), 'b': (196, 182, 152), 'd': (138, 124, 102),   # bone hood
       'K': (12, 10, 12),                                                  # eye holes
       'H': (232, 84, 90), 'R': (196, 54, 63), 'r': (122, 28, 36),         # blood
       'T': (64, 46, 34), 't': (150, 112, 62),                             # thorns
       'L': (110, 40, 44), 'C': (78, 26, 30), 'c': (48, 16, 20),           # cloak
       'G': (201, 164, 92), 'g': (150, 118, 60)}                           # rope
if H % 2: g.append(['.'] * W)
out = []
for y in range(0, len(g), 2):
    line = ''
    for x in range(W):
        top, low = pal.get(g[y][x]), pal.get(g[y + 1][x])
        if top and low:
            line += '\x1b[38;2;%d;%d;%dm\x1b[48;2;%d;%d;%dm▀\x1b[0m' % (top + low)
        elif top:
            line += '\x1b[38;2;%d;%d;%dm▀\x1b[0m' % top
        elif low:
            line += '\x1b[38;2;%d;%d;%dm▄\x1b[0m' % low
        else:
            line += ' '
    out.append(line)
print('\n'.join(out))
