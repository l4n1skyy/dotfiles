// The smooth frame (plugin:skyyframe:smooth): the ramp is read across the frame's
// thickness, outer edge first, and blended per screen pixel, with a light that
// falls from the top left, slow drifts of tone along each side and a little
// frost (fine slanted strokes and specks, strongest near the outer edge).
// No Hyprland headers, so it can be rendered on its own.
#pragma once
#include <algorithm>
#include <cmath>
#include <cstdint>
#include <vector>

namespace smooth {

inline double noiseAt(int64_t a, int64_t b) { // 0 .. 1, fixed per (a, b)
    uint32_t x = (uint32_t)a * 0x85EBCA6Bu ^ (uint32_t)b * 0xC2B2AE35u ^ 0x9E3779B9u;
    x ^= x >> 15;
    x *= 0x2C1B3C6Du;
    x ^= x >> 13;
    return (x & 0xFFFF) / 65535.0;
}

inline double wave(double s, double period, int64_t key) { // smooth value noise
    const double  p = s / period;
    const int64_t i = (int64_t)std::floor(p);
    double        f = p - (double)i;
    f               = f * f * (3 - 2 * f);
    return noiseAt(i, key) * (1 - f) + noiseAt(i + 1, key) * f;
}

// Colour of screen pixel (x, y) of a W x H frame t pixels thick, or -1.
inline int64_t colourAt(const std::vector<uint32_t>& ramp, uint32_t outline, int W, int H, int t, int64_t seed, int x, int y) {
    constexpr int EDGE = 2; // outline, screen px
    const int     dl = x, dt = y, dr = W - 1 - x, db = H - 1 - y;
    const int     d = std::min({dl, dt, dr, db});
    if (d >= t || ramp.empty())
        return -1;
    if (d < EDGE)
        return outline;

    const int    side = d == dt ? 0 : d == dl ? 1 : d == db ? 2 : 3;
    const int    s    = side == 0 || side == 2 ? x : y;
    const double u    = std::clamp((d - EDGE + 0.5) / std::max(1, t - EDGE), 0.0, 1.0);

    const int    n = (int)ramp.size();
    const double p = u * (n - 1);
    const int    i = std::min((int)p, std::max(0, n - 2));
    const double f = n > 1 ? p - i : 0.0;
    const uint32_t a = ramp[i], b = ramp[std::min(i + 1, n - 1)];

    const int64_t key   = seed * 7 + side;
    double        light = 1.22 - 0.44 * (double)(x + y) / std::max(1, W + H - 2);
    light *= 0.74 + 0.36 * wave(s, 140, key) + 0.22 * wave(s, 37, key + 11);

    // frost: slanted strokes, then single specks
    const double stroke = wave(s + d * 2.0, 4, key + 23);
    double       frost  = std::max(0.0, stroke - 0.62) * 1.6 * wave(s, 61, key + 31);
    if (noiseAt(s * 31 + d, key + 41) > 0.955)
        frost += 0.35;
    frost *= 1.0 - 0.65 * u;

    uint32_t out = 0;
    for (int shift = 16; shift >= 0; shift -= 8) {
        double c = ((a >> shift) & 0xFF) * (1 - f) + ((b >> shift) & 0xFF) * f;
        c *= light;
        c += (215 - c) * std::clamp(frost, 0.0, 0.8);
        out |= (uint32_t)std::clamp(std::lround(c), 0L, 255L) << shift;
    }
    return out;
}

// A group bar tab as an engraved blade (plugin:skyyframe:tab_blade): the ramp
// top to bottom with brushed-metal streaks, the right end cut to a curved sword
// point, and a line of small runes cut into it. `rune` is the engraving colour.
inline int64_t bladeColourAt(const std::vector<uint32_t>& ramp, uint32_t outline, uint32_t rune, int W, int H, int64_t seed, int x, int y) {
    constexpr int EDGE = 2;
    if (x < 0 || y < 0 || x >= W || y >= H || ramp.empty())
        return -1;

    // the point: the lower edge sweeps up to meet the back at the right end
    const int tip = std::min(H * 3, W / 3);
    auto      bottomAt = [&](int px) {
        if (tip <= 0 || px < W - tip)
            return H;
        const double k = (double)(px - (W - tip)) / tip; // 0 .. 1
        return (int)std::lround(H - (H - 2 * EDGE - 1) * k * k);
    };
    const int bottom = bottomAt(x);
    if (y >= bottom)
        return -1;
    if (y < EDGE || y >= bottom - EDGE || x < EDGE || x >= W - EDGE)
        return outline;

    const int    inner = std::max(1, H - 2 * EDGE);
    const double u     = std::clamp((y - EDGE + 0.5) / inner, 0.0, 1.0);
    const int    n     = (int)ramp.size();
    const double p     = u * (n - 1);
    const int    i     = std::min((int)p, std::max(0, n - 2));
    const double f     = n > 1 ? p - i : 0.0;
    const uint32_t a = ramp[i], b = ramp[std::min(i + 1, n - 1)];

    const double light = 0.84 + 0.24 * wave(x, 170, seed + 3) + 0.10 * wave(x, 13, seed + y * 17);

    // runes: 4x6 marks, one every 7 px, between the left end and the point
    static constexpr uint8_t GLYPHS[][6] = {
        {0x9, 0xD, 0xB, 0x9, 0x9, 0x1}, {0x4, 0xA, 0x9, 0x1, 0x2, 0xC}, {0x8, 0x9, 0xA, 0xC, 0xA, 0x9}, {0x2, 0x6, 0xA, 0x2, 0x3, 0x2},
        {0x9, 0x5, 0x2, 0x4, 0xA, 0x9}, {0x6, 0x9, 0x2, 0x4, 0x8, 0x7}, {0x1, 0x9, 0x5, 0x3, 0x5, 0x9}, {0xA, 0xD, 0x9, 0x9, 0x9, 0x1},
    };
    constexpr int START = 10, STEP = 7;
    const int     gy = y - (H - 6) / 2;
    auto          cut = [&](int px, int py) {
        if (py < 0 || py >= 6 || px < START)
            return false;
        const int cell = (px - START) / STEP, gx = (px - START) % STEP;
        if (gx >= 4 || START + cell * STEP + 4 > W - tip)
            return false;
        const int g = (int)(noiseAt(cell, seed + 53) * 7.99);
        return (GLYPHS[g][py] >> (3 - gx) & 1) != 0;
    };
    if (cut(x, gy))
        return rune;
    const double catchLight = cut(x, gy - 1) ? 1.18 : 1.0; // the lower lip of a cut

    uint32_t out = 0;
    for (int shift = 16; shift >= 0; shift -= 8) {
        const double c = (((a >> shift) & 0xFF) * (1 - f) + ((b >> shift) & 0xFF) * f) * light * catchLight;
        out |= (uint32_t)std::clamp(std::lround(c), 0L, 255L) << shift;
    }
    return out;
}

}
