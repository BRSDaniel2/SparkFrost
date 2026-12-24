#version 440
#extension GL_GOOGLE_include_directive : require
// The launcher's way in: ink runs down from the bar, pools, and spreads into
// the plate; in the ice editions an icicle grows down and freezes outward
// into it. The season is thrown up where it lands. p goes 0..1 opening and
// back again closing. Output is premultiplied.

layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    vec2 size;
    vec4 plate;     // x, y, width, height
    vec2 from;      // where it leaves the bar
    float p;
    float ice;
    float seed;
    vec4 season;
    vec4 paper;
    vec4 ink;
    vec4 accent;
    vec4 fire;
};

#include "engrave.glsl"
#include "flora.glsl"

float smin(float a, float b, float k) { float h = clamp(0.5 + 0.5 * (b - a) / k, 0.0, 1.0); return mix(b, a, h) - k * h * (1.0 - h); }
float ease(float x) { x = clamp(x, 0.0, 1.0); return 1.0 - pow(1.0 - x, 3.0); }
// Noise with straight slopes, for broken ice.
float facet(vec2 q) {
    vec2 i = floor(q), f = fract(q);
    return mix(mix(eHash(i), eHash(i + vec2(1.0, 0.0)), f.x), mix(eHash(i + vec2(0.0, 1.0)), eHash(i + vec2(1.0, 1.0)), f.x), f.y);
}
float rough(vec2 q) { return ice > 0.5 ? facet(q * 1.5) * 0.65 + facet(q * 3.7) * 0.35 : eNoise(q) * 0.7 + eNoise(q * 2.6) * 0.3; }

void main() {
    vec2 px = qt_TexCoord0 * size;
    float fall = clamp(p / 0.36, 0.0, 1.0);
    float spreadX = ease((p - 0.30) / 0.44), spreadY = ease((p - 0.36) / 0.44);
    vec2 mid = plate.xy + plate.zw * 0.5;
    float pool = plate.y + min(70.0, plate.w * 0.2);
    float head = mix(from.y, pool, ice > 0.5 ? ease(fall) : fall * fall);

    // The run from the bar: wide where it leaves, thin, and at last broken.
    float down = px.y - from.y, gone = smoothstep(0.46, 0.74, p);
    float wave = (rough(vec2(px.x * 0.004, px.y * 0.022 - p * 3.0) + seed) - 0.5);
    float thick = 4.0 + 15.0 * exp(-max(down, 0.0) / 14.0) + 5.0 * abs(wave);
    if (ice > 0.5) thick = 16.0 * (1.0 - clamp(down / max(1.0, head - from.y + 6.0), 0.0, 1.0)) + 3.0 + 3.0 * abs(wave);
    thick = thick * (1.0 - gone) - 2.0 * gone;
    float d = max(abs(px.x - from.x - wave * (ice > 0.5 ? 3.0 : 9.0)) - thick, max(-down, px.y - head));
    // Two lesser runs beside it, the same on both sides.
    float ax = abs(px.x - from.x);
    for (int n = 0; n < 3; n++) {
        float f = float(n), len = (26.0 + 30.0 * eHash(vec2(f, seed))) * sin(3.1416 * clamp(p / 0.62 - 0.08 * f, 0.0, 1.0));
        float x = abs(ax - 40.0 - 36.0 * f), u = clamp(down / max(len, 1.0), 0.0, 1.0);
        float w = ice > 0.5 ? (9.0 - 1.5 * f) * pow(1.0 - u, 0.7) - 0.5 : 1.6 + 10.0 * exp(-max(down, 0.0) / 7.0) * step(1.0, len);
        float run = max(x - w, max(-down, down - len));
        if (ice < 0.5) run = smin(run, max(length(vec2(x, (down - len) * 0.8)) - min(5.5 - f, len * 0.3), -down), 6.0);
        d = min(d, run + (len < 2.0 ? 9.0 : 0.0));
    }
    // The drop at its end, and the pool it becomes.
    d = smin(d, length((px - vec2(from.x, head)) * vec2(1.0, ice > 0.5 ? 0.45 : 0.8)) - 13.0 * smoothstep(0.02, 0.2, p) * (1.0 - gone), 14.0);
    if (p > 0.28) {
        vec2 c = vec2(mid.x, mix(pool, mid.y, spreadY)), hs = mix(vec2(8.0, 5.0), plate.zw * 0.5, vec2(spreadX, spreadY));
        vec2 q = abs(px - c) - hs;
        float box = length(max(q, 0.0)) + min(max(q.x, q.y), 0.0);
        // Mirrored left and right, so it lands evenly.
        float edge = rough(vec2(abs(px.x - mid.x), px.y) * 0.021 + seed + vec2(p, -p));
        float amp = (ice > 0.5 ? 58.0 : 74.0) * spreadX * (1.0 - smoothstep(0.45, 1.0, spreadY));
        // Never more than the pool is deep, so it does not tear.
        amp = min(amp, 1.5 * hs.y);
        float ragged = box - (edge - 0.52) * amp;
        d = smin(d, ragged, 16.0 * (1.0 - gone) + 1.0);
        // Thrown drops (splinters of ice).
        for (int n = 0; n < 9; n++) {
            float f = float(n), a = eHash(vec2(f, seed + 5.0)), b = eHash(vec2(f, seed + 9.0));
            float go = clamp((p - 0.32 - 0.06 * b) / 0.5, 0.0, 1.0);
            vec2 at = vec2((0.16 + 0.42 * a) * plate.z * ease(go), (pool - 20.0) - plate.y + (b * 1.1 - 0.35) * plate.w * go + 130.0 * go * go - 90.0 * go);
            vec2 r = vec2(abs(px.x - mid.x), px.y - plate.y) - at;
            float rad = (3.0 + 6.0 * b) * (1.0 - go) * step(0.001, go);
            if (ice > 0.5) r = turn(r, a * 6.28 + go * 3.0) * vec2(1.9, 0.6);
            float drop = (ice > 0.5 ? abs(r.x) + abs(r.y) : length(r)) - rad;
            d = go > 0.001 && go < 1.0 ? min(d, drop) : d;
        }
    }

    float body = clamp(0.5 - d, 0.0, 1.0), depth = max(-d, 0.0);
    float leave = 1.0 - smoothstep(0.86, 1.0, p);
    vec3 col = paper.rgb;
    if (ice > 0.5) {
        float crack = facet(vec2(abs(px.x - mid.x), px.y) * 0.035 + seed);
        float vein = smoothstep(0.035, 0.0, abs(fract(crack * 5.0) - 0.5)) * exp(-depth / 90.0);
        vec3 cold = ink.rgb * vec3(0.62, 0.82, 1.0);
        col = mix(paper.rgb, cold, 0.10 + 0.22 * exp(-depth / 16.0) + 0.10 * crack) + cold * 0.35 * vein;
    } else {
        // Lines of the graver following its edge inward.
        col = mix(paper.rgb, ink.rgb, 0.42 * burin(depth + 3.0 * eNoise(px * 0.03), 4.0, 0.62 * exp(-depth / 30.0)));
    }
    float rim = clamp(1.0 - abs(d + 1.0), 0.0, 1.0);
    col = mix(col, ice > 0.5 ? vec3(0.95, 0.99, 1.0) : mix(ink.rgb, accent.rgb, smoothstep(0.55, 0.25, p)), rim * 0.85);
    vec4 o = vec4(col * body, body);
    // A light on the crest of the wave as it goes out.
    o.rgb += (ice > 0.5 ? ink.rgb : accent.rgb) * exp(-max(d, 0.0) / 9.0) * step(0.0, d) * 0.22 * sin(3.1416 * clamp(p, 0.0, 1.0));

    // The season, thrown up both sides and drifting down.
    float any = max(max(season.x, season.y), max(season.z, season.w));
    if (any > 0.01 && p > 0.30) for (int n = 0; n < 12; n++) {
        float f = float(n), a = eHash(vec2(f, seed + 21.0)), b = eHash(vec2(f, seed + 33.0));
        float go = clamp((p - 0.31) / 0.69, 0.0, 1.0), e = ease(go);
        vec2 at = vec2((n < 6 ? -1.0 : 1.0) * (0.12 + 0.48 * a) * plate.z * e, plate.y + 20.0 - (40.0 + 130.0 * b) * sin(2.4 * e) + 190.0 * b * go * go);
        vec2 r = vec2(px.x - mid.x, px.y) - at;
        if (length(r) > 20.0) continue;
        r = turn(r, a * 6.28 + go * (4.0 + 4.0 * b)) * vec2(1.0, 1.0 / (0.45 + 0.55 * abs(cos(go * 7.0 + a * 6.0))));
        float show = smoothstep(0.0, 0.08, go) * (1.0 - smoothstep(0.7, 1.0, go));
        o = over(o, mix(mix(ink.rgb, accent.rgb, 0.45), ink.rgb, 0.4 * b), clamp(0.5 - petal(r, 6.0), 0.0, 1.0) * season.x * show);
        o = over(o, mix(paper.rgb, ink.rgb, 0.6 + 0.2 * step(0.0, r.x)), clamp(0.5 - leaf(r, 6.5), 0.0, 1.0) * season.y * show);
        o = over(o, fire.rgb * (0.75 + 0.35 * b) * (1.0 - 0.4 * veins(r)), clamp(0.5 - maple(r, 10.0), 0.0, 1.0) * season.z * show);
        o = over(o, vec3(0.97), clamp(0.5 - (length(r) - 2.0 - 3.0 * b), 0.0, 1.0) * season.w * show);
    }
    fragColor = o * leave * qt_Opacity;
}
