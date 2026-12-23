#version 440
#extension GL_GOOGLE_include_directive : require
// The engraved bar of the Ryoku edition: a black plate with a sea cut in
// lines. The sun stands before the clock by day, the moon after it by
// night, and between them a light passes under the clock; what plays swells the sea out from the clock, and each beat runs along it.
// Output is premultiplied.

layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    vec2 size;
    vec2 gapL;      // the free stretches, x from and to
    vec2 gapR;
    vec2 box;       // the clock's, x from and to
    vec2 sun;       // where it stands, px
    vec2 moon;
    vec2 up;        // how far the sun and the moon are out of the sea, 0..1
    vec2 glow;      // the light between them: x px, strength
    float sunR;
    vec4 air;       // cloud, rain, snow, storm, 0..1
    vec2 haze;      // fog, wind
    vec4 season;    // spring, summer, autumn, winter, 0..1
    float t;
    float born;     // 0..1, how far the lines have been cut
    float solid;    // the plate's opacity
    float strength; // the lines' own, 0..1
    float act;
    float bass;
    float beat;
    vec4 l0; vec4 l1; vec4 l2; vec4 l3;
    vec4 paper;
    vec4 ink;
    vec4 accent;
};

#include "engrave.glsl"

float pick(vec4 v, float i) { return dot(v, step(abs(vec4(0.0, 1.0, 2.0, 3.0) - i), vec4(0.5))); }
float band(float i) { return pick(l0, i) + pick(l1, i - 4.0) + pick(l2, i - 8.0) + pick(l3, i - 12.0); }
float level(float u) {
    float f = clamp(u, 0.0, 1.0) * 15.0, i = floor(f), k = fract(f);
    k = k * k * (3.0 - 2.0 * k);
    return mix(band(i), band(min(15.0, i + 1.0)), k);
}
float inside(float x, vec2 r, float s) { return r.y - r.x < 24.0 ? 0.0 : smoothstep(r.x - 4.0, r.x + s, x) * smoothstep(r.y + 4.0, r.y - s, x); }

// A cloud of four puffs on a flat foot, s its size: px from its edge.
float puff(vec2 p, float s, float k) {
    float d = length(p - vec2(-19.0, -4.0) * s) - 7.0 * s;
    d = min(d, length(p - vec2(-6.0, -9.0 - 3.0 * k) * s) - 10.0 * s);
    d = min(d, length(p - vec2(9.0, -7.0 + 2.0 * k) * s) - 9.5 * s);
    d = min(d, length(p - vec2(21.0, -3.5) * s) - 6.0 * s);
    d = min(d, max(abs(p.x) - 21.0 * s, abs(p.y + 3.0 * s) - 3.0 * s));
    return max(d, p.y);
}
// One bank of clouds, cut in lines: x its ink, y how much it hides.
vec2 bank(vec2 px, float cell, float pace, float foot, float s, float seed, float h) {
    float x = px.x - t * pace;
    float i = floor(x / cell), d = 1e3, y = 0.0;
    for (int n = -1; n <= 1; n++) {
        float c = i + float(n), r = eHash(vec2(c, seed));
        if (r > air.x * 1.05) continue;
        float k = eHash(vec2(c, seed + 7.0)), z = s * (0.8 + 0.45 * k);
        vec2 p = vec2(x - (c + 0.5) * cell - (k - 0.5) * cell * 0.4, px.y - foot - 5.0 * (eHash(vec2(c, seed + 3.0)) - 0.5));
        float e = puff(p, z, k);
        if (e < d) { d = e; y = clamp(-p.y / (19.0 * z), 0.0, 1.0); }
    }
    float body = clamp(0.5 - d, 0.0, 1.0);
    float rim = clamp(1.0 - abs(d + 0.6), 0.0, 1.0);
    float heavy = max(air.y, air.w);
    float cut = burin(px.y + 0.6 * sin(px.x * 0.12), 3.0, (0.25 + 0.75 * y) * (0.62 - 0.30 * heavy) + 0.08);
    return vec2(max(rim * 0.95, cut * body * 0.75), body);
}

float seg(vec2 p, vec2 a, vec2 b) {
    vec2 q = p - a, d = b - a;
    return length(q - d * clamp(dot(q, d) / dot(d, d), 0.0, 1.0));
}
vec2 turn(vec2 p, float a) { float c = cos(a), s = sin(a); return vec2(c * p.x + s * p.y, c * p.y - s * p.x); }
vec4 over(vec4 o, vec3 c, float a) { return vec4(c * a, a) + o * (1.0 - a); }
// Distances to a cherry blossom, a maple leaf, a plain leaf and a petal,
// each about r px from its middle to its tip.
float blossom(vec2 p, float r) { return length(p) - r * (0.55 + 0.45 * sqrt(abs(cos(2.5 * atan(p.x, -p.y))))); }
float maple(vec2 p, float r) {
    float a = atan(p.x, -p.y), k = abs(cos(2.5 * a));
    float d = length(p) - r * (0.46 + 0.54 * k * k) * (0.76 + 0.24 * cos(a));
    return min(d, seg(p, vec2(0.0), vec2(0.0, r * 1.15)) - 0.45);
}
float leaf(vec2 p, float r) { return (length(vec2(abs(p.x) + r * 0.75, p.y)) - r * 1.25) * 0.9; }
float petal(vec2 p, float r) { return max(length(p * vec2(1.5, 1.0)) - r, r * 0.55 - length(p - vec2(0.0, -r * 1.15))); }

void main() {
    vec2 px = qt_TexCoord0 * size;
    float h = size.y - 4.0;
    vec4 o = vec4(paper.rgb, 1.0) * solid * step(px.y, h);
    float gap = max(inside(px.x, gapL, 26.0), inside(px.x, gapR, 26.0));
    float mid = (box.x + box.y) * 0.5;
    float far = abs(px.x - mid) - (box.y - box.x) * 0.5;
    // How far along its own side of the clock this place is.
    float reach = px.x < mid ? mid - gapL.x : gapR.y - mid;
    float u = clamp(far / max(60.0, reach), 0.0, 1.0);
    float lvl = level(pow(u, 0.8)) * act * gap;
    float run = beat < 0.0 ? 0.0 : (1.0 - beat) * act * exp(-pow((far - beat * reach) / 34.0, 2.0)) * gap;

    // The sea: slow swells, and the sound heaving the lines up.
    float low = smoothstep(2.0, h, px.y);
    float hump = exp(-pow((px.y - h * 0.72) / (h * 0.38), 2.0));
    float swell = 2.4 * sin(px.x * 0.019 + t * 0.40) + 1.5 * sin(px.x * 0.047 - t * 0.55 + px.y * 0.05) + 2.6 * (eNoise(vec2(px.x * 0.028 - t * 0.12, px.y * 0.05)) - 0.5);
    // Wind and storm raise the sea.
    swell *= 1.0 + 0.5 * haze.y + 0.7 * air.w;
    float chop = 0.72 + 0.28 * sin(px.x * 0.30 + sin(px.x * 0.071) * 3.0 + t * 1.2);
    // Dusk and dawn: a swell of light on its way to the other side.
    float dx = px.x - glow.x;
    float dusk = glow.y * exp(-dx * dx / 26000.0);
    float crest = glow.y * exp(-dx * dx / 2600.0);
    float q = px.y + swell * (0.4 + 0.6 * low) + (lvl * 19.0 * chop + run * 6.0 + crest * 7.0) * hump;
    // Summer: the air over the sea trembles under the sun.
    q += season.y * up.x * 1.5 * exp(-pow((px.x - sun.x) / 46.0, 2.0)) * sin(px.x * 0.55 + t * 3.1) * sin(px.y * 0.8 - t * 4.3);
    vec2 ps = px - sun, pm = px - moon;
    float ds = length(ps) - sunR, dm = length(pm) - sunR;
    float litS = up.x * exp(-max(ds, 0.0) / 34.0);
    float litM = up.y * exp(-max(dm, 0.0) / 26.0);
    // The road of light under each, broken by the waves.
    float glint = 0.55 + 0.45 * sin(q * 2.1 + t * 1.7 + sin(px.x * 0.4 + t) * 1.5);
    float road = low * glint * (up.x * exp(-ps.x * ps.x / 420.0) + up.y * exp(-pm.x * pm.x / 260.0));
    float light = max(litS, litM);
    float wide = 0.10 + 0.17 * low + 0.22 * eNoise(vec2(px.x * 0.013 + t * 0.05, q * 0.09));
    wide += 0.30 * light * (0.4 + 0.6 * low) + 0.26 * road + 0.42 * lvl * hump + 0.4 * run + 0.26 * dusk * (0.3 + 0.7 * low) + 0.2 * crest;
    // Groups stand on a quieter plate; the clock's own is bare.
    float quiet = mix(0.30, 1.0, gap) * smoothstep(-6.0, 10.0, far);
    wide *= strength * quiet;
    // Under a covered sky the upper lines thin out, so the weather reads.
    float foul = max(air.x * 0.75, max(air.y, max(air.z, haze.x)));
    wide *= 1.0 - 0.62 * foul * (1.0 - 0.75 * low) * (1.0 - 0.6 * light);
    // Cut outward from the clock when the bar appears.
    float cutAt = born * (size.x * 0.5 + 60.0);
    float cutting = smoothstep(cutAt, cutAt - 90.0, abs(px.x - mid));
    // Rings of light round the sun, cut into the lines and going outward.
    float rays = up.x * gap * smoothstep(1.0, 5.0, ds) * exp(-max(ds, 0.0) / 24.0) * smoothstep(0.55, 1.0, sin(ds * 0.72 - t * 1.3));
    wide *= 1.0 - 0.75 * rays;
    float line = burin(q, 3.0, wide * cutting) * step(px.y, h - 2.0) * step(1.0, px.y);
    vec3 red = mix(accent.rgb, ink.rgb, 0.22);
    vec3 col = mix(ink.rgb, red, clamp(litS * 0.95 + dusk * 0.95 + road * up.x * 0.6 + run * 0.6 * up.x, 0.0, 1.0));
    float a = line * mix(0.42, 0.80, clamp(gap * 0.7 + light * 0.3 + dusk * 0.3, 0.0, 1.0));
    o = vec4(col * a, a) + o * (1.0 - a);
    vec3 warm = accent.rgb * dusk * 0.16 * low * quiet * cutting * step(px.y, h);
    o.rgb += warm;

    // The night's stars, cut as small crosses over the sea.
    vec2 cell = vec2(23.0, 13.0), id = floor(px / cell), sp = px - (id + 0.5) * cell;
    float r1 = eHash(id + 3.7);
    sp -= (vec2(eHash(id + 9.1), eHash(id + 21.3)) - 0.5) * vec2(13.0, 5.0);
    sp = abs(sp);
    float arm = 1.0 + 1.6 * eHash(id + 5.0);
    float star = step(r1, 0.24) * step(px.y, h * 0.62) * max(step(sp.x, 0.5) * step(sp.y, arm), step(sp.y, 0.5) * step(sp.x, arm));
    star *= (1.0 - 0.85 * air.x) * (1.0 - haze.x) * up.y * gap * smoothstep(4.0, 12.0, dm) * (0.45 + 0.55 * sin(t * (0.5 + r1 * 4.0) + r1 * 80.0)) * strength * cutting;
    star = clamp(star, 0.0, 1.0) * (moon.x > mid ? step(mid, px.x) : 1.0);
    o = vec4(ink.rgb * star, star) + o * (1.0 - star);

    // Both discs go down behind the foot of the sea.
    float seen = mix(0.34, 1.0, gap) * smoothstep(-4.0, 4.0, far) * smoothstep(h - 1.0, h - 3.0, px.y) * strength * cutting;
    // The sun: its bars drift down it, wider toward the foot.
    float n = 2.5, sh = ps.y / sunR, g = (sh + 1.0) * n - t * 0.10;
    float open = 0.06 + 0.36 * clamp(sh * 0.5 + 0.5, 0.0, 1.0);
    float slat = clamp((abs(fract(g) - 0.5) * 2.0 - open) * sunR / n * 0.5 + 0.5, 0.0, 1.0);
    float sunA = clamp(0.5 - ds, 0.0, 1.0) * slat * seen;
    vec3 fire = accent.rgb * (1.0 + 0.22 * (0.5 - sh * 0.5) + 0.14 * bass * act) * (1.0 - 0.28 * max(air.y, max(air.z, haze.x)));
    o = vec4(fire * sunA, sunA) + o * (1.0 - sunA);
    // The moon: a crescent, its dark side hatched.
    float moonA = moonDisc(pm, sunR) * (1.0 - 0.30 * max(air.y, haze.x));
    float hatch = clamp(0.5 - dm, 0.0, 1.0) * (1.0 - moonA) * 0.34 * step(0.55, fract((pm.x + pm.y) / 3.5));
    float rim = clamp(1.0 - abs(dm), 0.0, 1.0) * 0.35;
    float dark = clamp(0.5 - dm, 0.0, 1.0) * seen * 0.85;
    o = vec4(paper.rgb * dark, dark) + o * (1.0 - dark);
    moonA = max(moonA, max(hatch, rim)) * seen;
    o = vec4(ink.rgb * moonA, moonA) + o * (1.0 - moonA);
    float beat2 = 1.0 + bass * act;
    o.rgb += accent.rgb * exp(-max(ds, 0.0) / 10.0) * step(0.0, ds) * 0.26 * seen * up.x * beat2;
    o.rgb += ink.rgb * exp(-max(dm, 0.0) / 11.0) * step(0.0, dm) * (0.13 + 0.03 * sin(t * 0.8)) * seen * up.y * beat2;

    // The weather, over the open stretches only: the figures stay clear.
    float open_ = gap * smoothstep(-4.0, 4.0, far) * strength * cutting * step(px.y, h - 1.0);
    float bolt = 0.0, flash = 0.0;
    if (air.w > 0.01) {
        // One stroke in every six seconds, at its own moment and place.
        float k = floor(t / 6.0), at = t - k * 6.0 - 4.5 * eHash(vec2(k, 2.0));
        flash = at < 0.0 ? 0.0 : air.w * exp(-at * 5.0) * (0.55 + 0.45 * step(0.0, sin(at * 38.0)));
        vec2 side = eHash(vec2(k, 5.0)) < 0.5 && gapL.y - gapL.x > 70.0 || gapR.y - gapR.x < 70.0 ? gapL : gapR;
        float bx = mix(side.x + 30.0, side.y - 30.0, eHash(vec2(k, 9.0)));
        float zig = (eNoise(vec2(px.y * 0.17, k)) - 0.5) * 30.0 + (eNoise(vec2(px.y * 0.6, k + 3.0)) - 0.5) * 7.0;
        float dl = abs(px.x - bx - zig);
        bolt = flash * step(11.0, px.y) * (clamp(1.5 - dl, 0.0, 1.0) + 0.35 * exp(-dl / 5.0));
    }
    if (air.x > 0.01) {
        float pace = 2.0 + 7.0 * haze.y;
        vec2 c1 = bank(px, 92.0, pace * 0.55, 19.0, 0.72, 11.0, h) * open_;
        vec2 c2 = bank(px, 128.0, pace, 27.0, 0.95, 37.0, h) * open_;
        // Near the sun or the moon the clouds take its light.
        vec3 lit = mix(ink.rgb, mix(accent.rgb, ink.rgb, 0.25), clamp(litS * 0.9 + dusk * 0.8, 0.0, 1.0));
        vec3 under = mix(paper.rgb, ink.rgb, 0.05 + 0.30 * flash);
        o = vec4(under * c1.y * 0.80, c1.y * 0.80) + o * (1.0 - c1.y * 0.80);
        o = vec4(lit * c1.x * 0.6, c1.x * 0.6) + o * (1.0 - c1.x * 0.6);
        o = vec4(under * c2.y * 0.88, c2.y * 0.88) + o * (1.0 - c2.y * 0.88);
        o = vec4(lit * c2.x, c2.x) + o * (1.0 - c2.x);
    }
    o = vec4(vec3(1.0) * bolt * open_, bolt * open_) + o * (1.0 - clamp(bolt * open_, 0.0, 1.0));
    o.rgb += ink.rgb * flash * 0.16 * open_;
    if (air.y > 0.01) {
        // Two sheets of strokes, slanted by the wind.
        float wet = 0.0;
        for (int n = 0; n < 2; n++) {
            float f = float(n), w = 6.0 + 3.0 * f;
            float x = px.x + px.y * (0.18 + 0.55 * haze.y) + f * 31.0, i = floor(x / w);
            float r = eHash(vec2(i, 51.0 + f)), run2 = fract((px.y - t * (62.0 + 40.0 * r + 22.0 * f)) / 34.0 + r * 9.0);
            float at = abs(x - (i + 0.2 + 0.6 * eHash(vec2(i, 77.0))) * w);
            wet += step(r, 0.25 + 0.7 * air.y) * clamp(1.05 - at, 0.0, 1.0) * smoothstep(0.62, 0.95, run2) * (0.85 - 0.3 * f);
        }
        // Rings where it meets the sea.
        vec2 rc = vec2(17.0, 5.0), ri = floor(px / rc), rp = px - (ri + 0.5) * rc;
        float beat3 = fract(t * 1.1 + eHash(ri + 4.0) * 7.0);
        wet += step(h - 11.0, px.y) * step(eHash(ri + 61.0), 0.5 * air.y) * clamp(1.0 - abs(length(rp * vec2(1.0, 2.6)) - 6.0 * beat3), 0.0, 1.0) * (1.0 - beat3) * 0.9;
        wet = clamp(wet, 0.0, 1.0) * open_ * smoothstep(8.0, 18.0, px.y) * 0.95;
        o = vec4(ink.rgb * wet, wet) + o * (1.0 - wet);
    }
    if (air.z > 0.01) {
        float white = 0.0;
        for (int n = 0; n < 2; n++) {
            float f = float(n);
            vec2 sc = vec2(15.0, 13.0) + 4.0 * f;
            vec2 p = px - vec2(t * (2.0 + 16.0 * haze.y) + 3.0 * sin(t * 0.7 + px.y * 0.12 + f * 2.0), t * (9.0 + 5.0 * f));
            vec2 i = floor(p / sc);
            vec2 c = (i + 0.25 + 0.5 * vec2(eHash(i + 13.0 + f), eHash(i + 29.0 + f))) * sc;
            white += step(eHash(i + 71.0 + f), 0.25 + 0.6 * air.z) * clamp(1.6 + 0.3 * f - length(p - c), 0.0, 1.0);
        }
        white = clamp(white, 0.0, 1.0) * open_ * 0.9;
        o = vec4(ink.rgb * white, white) + o * (1.0 - white);
    }
    // The season. One branch hangs in from the outer end of each side, the
    // same on both, and goes through the year: it blossoms, comes into leaf,
    // turns to red maple, and carries snow.
    vec3 pink = mix(ink.rgb, accent.rgb, 0.42), amber = vec3(0.95, 0.76, 0.36);
    float any = max(max(season.x, season.y), max(season.z, season.w));
    if (any > 0.01) {
        float edge = strength * cutting * step(px.y, h - 1.0) * smoothstep(-4.0, 4.0, far);
        float blow = 0.35 + haze.y;
        // Winter: slabs of ice on the sea, a glint of frost here and there.
        if (season.w > 0.01) {
            float x = px.x - t * 1.6, i = floor(x / 58.0), r = eHash(vec2(i, 301.0));
            vec2 p = vec2(x - (i + 0.5) * 58.0 - 8.0 * (r - 0.5), px.y - (h - 6.0) - 0.8 * sin(t * 0.8 + r * 6.0));
            float w = (12.0 + 10.0 * eHash(vec2(i, 303.0))) * season.w;
            float d = max(abs(p.x + p.y * 0.8) - w + 0.9 * p.y, max(-p.y, p.y - 4.5));
            float slab = clamp(0.5 - d, 0.0, 1.0) * step(r, 0.8) * open_;
            o = over(o, mix(paper.rgb, ink.rgb, p.y < 1.2 ? 0.95 : 0.30 + 0.25 * step(0.5, fract((p.x - p.y) / 5.0))), slab * 0.92);
            vec2 gc = vec2(19.0, 11.0), gi = floor(px / gc), gp = abs(px - (gi + 0.25 + 0.5 * vec2(eHash(gi + 311.0), eHash(gi + 317.0))) * gc);
            float gleam = pow(max(0.0, sin(t * (0.5 + eHash(gi + 319.0)) + 40.0 * eHash(gi + 323.0))), 14.0);
            float g = gleam * step(eHash(gi + 331.0), 0.5) * max(0.0, 1.0 - min(gp.x, gp.y) * 1.6) * max(0.0, 1.0 - max(gp.x, gp.y) / 3.6);
            o = over(o, vec3(1.0), clamp(g * season.w * open_, 0.0, 1.0));
            // A falling star, now and then, in a clear night.
            float k = floor(t / 13.0), at = (t - k * 13.0 - 9.0 * eHash(vec2(k, 341.0))) / 0.9;
            if (at > 0.0 && at < 1.0) {
                vec2 side = eHash(vec2(k, 343.0)) < 0.5 ? gapL : gapR;
                vec2 a = vec2(mix(side.x + 50.0, side.y - 20.0, eHash(vec2(k, 347.0))), 5.0), v = vec2(-58.0, 17.0);
                vec2 rel = px - a - v * at;
                float back = clamp(dot(rel, -v) / dot(v, v) / 0.5, 0.0, 1.0);
                float tr = clamp(1.4 - length(rel + v * 0.5 * back), 0.0, 1.0) * (1.0 - back) * sin(3.1416 * at);
                o = over(o, vec3(1.0), tr * up.y * (1.0 - air.x) * season.w * open_);
            }
        }
        // Summer: gulls by day, fireflies by night.
        if (season.y > 0.01) {
            float x = px.x - t * (5.0 + 6.0 * haze.y), i = floor(x / 74.0), r = eHash(vec2(i, 401.0));
            vec2 p = vec2(x - (i + 0.5) * 74.0 - 24.0 * (r - 0.5), px.y - 8.0 - 11.0 * eHash(vec2(i, 403.0)));
            float s = 4.0 + 2.5 * eHash(vec2(i, 407.0)), ax = abs(p.x) / s;
            float wing = -(2.6 + 1.8 * sin(t * 4.0 + r * 20.0)) * sin(min(ax, 1.0) * 2.2);
            float gull = clamp(1.25 - abs(p.y - wing), 0.0, 1.0) * step(ax, 1.0) * step(r, 0.62);
            o = over(o, ink.rgb, gull * up.x * season.y * open_ * 0.95);
            float fire = 0.0;
            for (int n = 0; n < 2; n++) {
                float f = float(n);
                vec2 c = vec2(37.0, 23.0), z = px + vec2(f * 17.0, f * 9.0), j = floor(z / c);
                float a = eHash(j + 411.0 + f), b = eHash(j + 419.0 + f);
                vec2 m = (j + 0.5) * c + vec2(11.0 * sin(t * (0.23 + 0.2 * a) + a * 40.0), 6.0 * sin(t * (0.31 + 0.2 * b) + b * 40.0));
                float d = length(z - m), on = pow(0.5 + 0.5 * sin(t * (0.9 + a) + b * 40.0), 3.0);
                fire += step(b, 0.72) * on * (clamp(1.7 - d, 0.0, 1.0) + 0.42 * exp(-d / 3.2));
            }
            fire = clamp(fire, 0.0, 1.0) * up.y * season.y * open_ * (1.0 - 0.8 * air.y) * smoothstep(3.0, 9.0, px.y);
            o = over(o, amber, fire);
        }
        // Petals and red leaves on the wind, and on the water.
        for (int n = 0; n < 3; n++) {
            float f = float(n), w = max(season.x, season.z);
            if (w < 0.01) break;
            vec2 c = vec2(46.0 + 9.0 * f, 31.0), z, m, j;
            float a, b;
            if (n < 2) {
                z = px - t * vec2(5.0 + 16.0 * blow, 6.5 + 2.5 * f) + vec2(f * 23.0, f * 13.0);
                j = floor(z / c); a = eHash(j + 501.0 + f); b = eHash(j + 509.0 + f);
                m = (j + 0.5) * c + vec2(14.0 * (a - 0.5) + 6.0 * sin(t * (0.8 + a) + b * 30.0), 12.0 * (b - 0.5));
            } else {
                z = vec2(px.x - t * 3.0, px.y); j = vec2(floor(z.x / c.x), 0.0);
                a = eHash(j + 521.0); b = eHash(j + 523.0);
                m = vec2((j.x + 0.5) * c.x + 20.0 * (a - 0.5), h - 6.0 + 1.3 * sin(t * 0.9 + a * 20.0));
            }
            float keep = step(eHash(j + 541.0 + f), 0.55), lie = n < 2 ? 0.45 + 0.55 * abs(sin(t * (0.9 + b) + a * 20.0)) : 0.5;
            vec2 p = z - m;
            p = n < 2 ? turn(p, t * (0.5 + a) * (b < 0.5 ? 1.0 : -1.0) + a * 6.28) * vec2(1.0, 1.0 / lie) : turn(p * vec2(1.0, 2.0), a * 6.28);
            float pe = clamp(0.5 - petal(p, 3.3) * lie, 0.0, 1.0) * season.x * keep;
            float ma = clamp(0.5 - maple(p, 5.6) * lie, 0.0, 1.0) * season.z * keep;
            float rim2 = clamp(1.6 - (season.z > season.x ? maple(p, 5.6) : petal(p, 3.3)) * lie, 0.0, 1.0) * w * keep;
            o = over(o, paper.rgb, rim2 * 0.55 * open_);
            o = over(o, mix(pink, ink.rgb, 0.35 * a), pe * open_);
            o = over(o, accent.rgb * (0.72 + 0.4 * b), ma * open_);
        }
        // The branch.
        bool onLeft = px.x < mid;
        float wideOf = onLeft ? gapL.y - gapL.x : gapR.y - gapR.x;
        vec2 e = vec2(onLeft ? px.x - gapL.x : gapR.y - px.x, px.y);
        if (wideOf > 150.0 && e.x > -8.0 && e.x < 104.0) {
            e.y -= (0.6 + 1.2 * haze.y) * sin(t * 0.9 + e.x * 0.03) * e.x / 60.0;
            float show = any * edge * smoothstep(-8.0, 8.0, e.x);
            float d = seg(e, vec2(-10.0, 3.0), vec2(20.0, 9.0)) - 1.5;
            d = min(d, seg(e, vec2(20.0, 9.0), vec2(45.0, 8.5)) - 1.15);
            d = min(d, seg(e, vec2(45.0, 8.5), vec2(74.0, 15.0)) - 0.75);
            d = min(d, seg(e, vec2(20.0, 9.0), vec2(38.0, 20.0)) - 0.8);
            d = min(d, seg(e, vec2(45.0, 8.5), vec2(60.0, 3.5)) - 0.65);
            d = min(d, seg(e, vec2(60.0, 11.8), vec2(68.0, 21.0)) - 0.5);
            o = over(o, paper.rgb, clamp(2.2 - d, 0.0, 1.0) * 0.8 * show);
            o = over(o, ink.rgb * (0.82 - 0.30 * season.w), clamp(0.5 - d, 0.0, 1.0) * show);
            // Snow along its upper side.
            float cap = min(min(seg(e, vec2(-10.0, 0.6), vec2(20.0, 6.6)), seg(e, vec2(20.0, 6.6), vec2(45.0, 6.3))) - 0.7, min(seg(e, vec2(45.0, 6.9), vec2(74.0, 13.4)), seg(e, vec2(23.0, 8.4), vec2(39.0, 18.6))) - 0.35);
            cap -= 1.5 * eNoise(vec2(e.x * 0.28, 3.0)) - 0.3;
            // It lies on the wood, not under it.
            cap = max(cap, -d - 0.7);
            o = over(o, vec3(0.96), clamp(0.5 - cap, 0.0, 1.0) * season.w * show);
            for (int n = 0; n < 9; n++) {
                float f = float(n), r = eHash(vec2(f, 601.0));
                vec2 c = n < 3 ? (n == 0 ? vec2(12.0, 9.0) : (n == 1 ? vec2(30.0, 14.5) : vec2(39.0, 21.0)))
                    : (n < 6 ? (n == 3 ? vec2(37.0, 7.0) : (n == 4 ? vec2(60.0, 4.5) : vec2(50.0, 11.0)))
                    : (n == 6 ? vec2(64.0, 13.5) : (n == 7 ? vec2(76.0, 16.5) : vec2(68.0, 22.0))));
                vec2 p = turn(e - c, (r - 0.5) * 2.4 + 0.12 * sin(t * (0.9 + r) + r * 9.0));
                if (season.x > 0.01) {
                    float z = (3.6 + 1.7 * r) * season.x, b = blossom(p, z);
                    o = over(o, paper.rgb, clamp(1.4 - b, 0.0, 1.0) * 0.7 * show * season.x);
                    o = over(o, mix(pink, ink.rgb, 0.45 * r + 0.25 * clamp(length(p) / z, 0.0, 1.0)), clamp(0.5 - b, 0.0, 1.0) * show);
                    o = over(o, accent.rgb * 0.75, clamp(1.4 - length(p), 0.0, 1.0) * show * season.x);
                }
                if (season.y > 0.01) {
                    for (int k = 0; k < 2; k++) {
                        vec2 g = turn(p - vec2(0.0, 2.0), k == 0 ? 0.9 : -0.8) - vec2(0.0, 3.4);
                        float z = (4.4 + 1.6 * r) * season.y, l = leaf(g, z);
                        o = over(o, paper.rgb, clamp(1.3 - l, 0.0, 1.0) * 0.75 * show * season.y);
                        o = over(o, mix(paper.rgb, ink.rgb, 0.62 + 0.3 * step(0.0, g.x)), clamp(0.5 - l, 0.0, 1.0) * show);
                    }
                }
                if (season.z > 0.01) {
                    float z = (5.4 + 2.2 * r) * season.z, b = maple(p, z);
                    o = over(o, paper.rgb, clamp(1.5 - b, 0.0, 1.0) * 0.75 * show * season.z);
                    o = over(o, accent.rgb * (0.66 + 0.5 * r), clamp(0.5 - b, 0.0, 1.0) * show);
                }
                if (season.w > 0.01) {
                    // An icicle under it, that catches the light.
                    vec2 g = e - c - vec2(0.0, 1.0);
                    float z = (5.0 + 6.0 * r) * season.w, l = max(abs(g.x) - 1.7 * (1.0 - g.y / z), max(-g.y, g.y - z));
                    float shine = 0.55 + 0.45 * pow(0.5 + 0.5 * sin(t * (0.6 + r) + r * 30.0), 6.0);
                    o = over(o, paper.rgb, clamp(1.6 - l, 0.0, 1.0) * 0.7 * show * season.w);
                    o = over(o, ink.rgb * 1.2, clamp(0.5 - l, 0.0, 1.0) * show * shine);
                }
            }
        }
    }
    if (haze.x > 0.01) {
        float m = eNoise(vec2(px.x * 0.011 - t * 0.10, px.y * 0.09 + 3.0)) * 0.6 + eNoise(vec2(px.x * 0.03 + t * 0.07, px.y * 0.16)) * 0.4;
        float mist = haze.x * smoothstep(0.30, 0.75, m) * 0.62 * open_;
        o = vec4(mix(paper.rgb, ink.rgb, 0.42) * mist, mist) + o * (1.0 - mist);
    }

    // The foot: a rule, a scale under it, and the rule's own beat.
    float rule = step(h - 1.0, px.y) * step(px.y, h) * (0.55 + 0.45 * run) * cutting;
    o = vec4(ink.rgb * rule, rule) + o * (1.0 - rule);
    float s = mod(abs(px.x - mid), 40.0);
    float tick = step(s, 1.0) * step(h, px.y) * step(px.y, h + 3.0) + step(mod(s, 8.0), 1.0) * step(h, px.y) * step(px.y, h + 1.5) * 0.5;
    tick *= 0.55 * cutting;
    o = vec4(ink.rgb * tick, tick) + o * (1.0 - tick);
    // The place of whichever is up, on the scale.
    float markS = step(abs(px.x - sun.x), max(0.6, 3.5 - (px.y - h))) * step(h, px.y) * smoothstep(0.0, 0.4, up.x);
    float markM = step(abs(px.x - moon.x), max(0.6, 3.5 - (px.y - h))) * step(h, px.y) * smoothstep(0.0, 0.4, up.y);
    o = vec4(accent.rgb * markS, markS) + o * (1.0 - markS);
    o = vec4(ink.rgb * markM, markM) + o * (1.0 - markM);
    fragColor = o * qt_Opacity;
}
