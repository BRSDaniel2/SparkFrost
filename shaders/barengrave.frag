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
    float chop = 0.72 + 0.28 * sin(px.x * 0.30 + sin(px.x * 0.071) * 3.0 + t * 1.2);
    // Dusk and dawn: a swell of light on its way to the other side.
    float dx = px.x - glow.x;
    float dusk = glow.y * exp(-dx * dx / 26000.0);
    float crest = glow.y * exp(-dx * dx / 2600.0);
    float q = px.y + swell * (0.4 + 0.6 * low) + (lvl * 19.0 * chop + run * 6.0 + crest * 7.0) * hump;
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
    star *= up.y * gap * smoothstep(4.0, 12.0, dm) * (0.45 + 0.55 * sin(t * (0.5 + r1 * 4.0) + r1 * 80.0)) * strength * cutting;
    star = clamp(star, 0.0, 1.0) * (moon.x > mid ? step(mid, px.x) : 1.0);
    o = vec4(ink.rgb * star, star) + o * (1.0 - star);

    // Both discs go down behind the foot of the sea.
    float seen = mix(0.34, 1.0, gap) * smoothstep(-4.0, 4.0, far) * smoothstep(h - 1.0, h - 3.0, px.y) * strength * cutting;
    // The sun: its bars drift down it, wider toward the foot.
    float n = 2.5, sh = ps.y / sunR, g = (sh + 1.0) * n - t * 0.10;
    float open = 0.06 + 0.36 * clamp(sh * 0.5 + 0.5, 0.0, 1.0);
    float slat = clamp((abs(fract(g) - 0.5) * 2.0 - open) * sunR / n * 0.5 + 0.5, 0.0, 1.0);
    float sunA = clamp(0.5 - ds, 0.0, 1.0) * slat * seen;
    vec3 fire = accent.rgb * (1.0 + 0.22 * (0.5 - sh * 0.5) + 0.14 * bass * act);
    o = vec4(fire * sunA, sunA) + o * (1.0 - sunA);
    // The moon: a crescent, its dark side hatched.
    float moonA = moonDisc(pm, sunR);
    float hatch = clamp(0.5 - dm, 0.0, 1.0) * (1.0 - moonA) * 0.34 * step(0.55, fract((pm.x + pm.y) / 3.5));
    float rim = clamp(1.0 - abs(dm), 0.0, 1.0) * 0.35;
    float dark = clamp(0.5 - dm, 0.0, 1.0) * seen * 0.85;
    o = vec4(paper.rgb * dark, dark) + o * (1.0 - dark);
    moonA = max(moonA, max(hatch, rim)) * seen;
    o = vec4(ink.rgb * moonA, moonA) + o * (1.0 - moonA);
    float beat2 = 1.0 + bass * act;
    o.rgb += accent.rgb * exp(-max(ds, 0.0) / 10.0) * step(0.0, ds) * 0.26 * seen * up.x * beat2;
    o.rgb += ink.rgb * exp(-max(dm, 0.0) / 11.0) * step(0.0, dm) * (0.13 + 0.03 * sin(t * 0.8)) * seen * up.y * beat2;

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
