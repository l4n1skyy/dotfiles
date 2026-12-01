# The Penitent One for fetch (~/.local/bin/fetch): the capirote, the crown of thorns,
# the mask with its eyes and the cloak, as a silhouette fetch extrudes and spins.
# python3 fetch-logo.py > fetch-logo.txt
# Half-figure on a grid (row, distance from the centre line, 1 = next to it), mirrored.
N = 19
cells = set()
def fill(r, b, holes=()):
    for d in range(1, b + 1):
        if d not in holes: cells.add((r, d))
# capirote: a cone, 2 rows per step
for i in range(12):
    fill(i, 1 + i // 2)
# crown of thorns: a band two rows high, wider than the cone
fill(12, 9); fill(13, 9)
# thorns: short diagonal spikes from the band
for r, d in [(11, 8), (10, 9),        # up and out
             (11, 10), (10, 11),      # 2nd up
             (12, 10), (12, 11), (11, 12),  # side, rising
             (13, 10), (14, 11), (15, 12),  # side, falling
             (14, 8), (15, 9),        # down
             (11, 7)]:
    cells.add((r, d))
# face mask under the hood
fill(14, 7); fill(15, 7)
fill(16, 7, holes=(2, 3, 4))   # eyes
fill(17, 7); fill(18, 6); fill(19, 6, holes=(1,)) ; fill(20, 5)
# collar and the cloak over the shoulders
fill(21, 7); fill(22, 10); fill(23, 13); fill(24, 15); fill(25, 17); fill(26, 18)
rows = max(r for r, _ in cells) + 1
out = []
for r in range(rows):
    left = ''.join('#' if (r, d) in cells else ' ' for d in range(N, 0, -1))
    out.append((left + left[::-1]).rstrip())
# drop the common left margin
m = min(len(l) - len(l.lstrip()) for l in out if l.strip())
print('\n'.join(l[m:] for l in out))
