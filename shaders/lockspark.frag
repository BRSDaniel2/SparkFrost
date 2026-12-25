#version 440
#extension GL_GOOGLE_include_directive : require
// The lock screen's night in the SparkFrost edition: stars and the milky way,
// the aurora (lockaurora.frag) over a land of ice (lockice.frag), a dial of
// light round the clock whose foot is the portrait's place, sound running in
// from both edges to it, mist and snow. A key typed sends a ring out. Output
// is opaque.
#ifndef SQ_
#define SQ_
// pow() of a negative number is undefined, and some cards take that at its word.
float sq(float x) { return x * x; }
float qu(float x) { x *= x; return x * x; }
#endif

layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    vec2 size;      // px
    vec2 centre;    // the clock's middle, px
    float unit;     // px of one unit (about the height)
    vec2 look;      // the pointer, -1..1
    float t;
    float grown;    // 0..1, how much has been drawn
    float key;      // seconds since the last key
    float bad;      // 0..1, a wrong password
    float busy;     // 0..1
    float minute;   // 0..60
    vec4 accent;
    vec4 gold;
    vec4 deep;
    float line;     // the horizon, 0..1 from the top
    vec4 shift;     // shift.glsl
};
#include "shift.glsl"
layout(binding = 1) uniform sampler2D land;
layout(binding = 2) uniform sampler2D veil;

float hash21(vec2 p) {
    vec3 p3 = fract(vec3(p.xyx) * 0.1031);
    p3 += dot(p3, p3.yzx + 33.33);
    return fract((p3.x + p3.y) * p3.z);
}
float noise(vec2 p) {
    vec2 i = floor(p), f = fract(p);
    vec2 u = f * f * (3.0 - 2.0 * f);
    return mix(mix(hash21(i), hash21(i + vec2(1.0, 0.0)), u.x),
               mix(hash21(i + vec2(0.0, 1.0)), hash21(i + vec2(1.0, 1.0)), u.x), u.y);
}
float fbm(vec2 p) {
    float v = 0.0, a = 0.5;
    for (int i = 0; i < 4; i++) {
        v += a * noise(p);
        p = p * 2.03 + vec2(17.1, 9.2);
        a *= 0.5;
    }
    return v;
}
const float TAU = 6.2831853;

void main() {
    vec2 px = qt_TexCoord0 * size;
    vec2 q = (px - centre) / unit;          // from the clock's middle, y down
    vec2 s = vec2(abs(q.x), q.y);           // one side stands for both
    float e = 1.0 / unit;                   // a pixel
    float foot = (size.y - centre.y) / unit, head = -centre.y / unit;
    float side = 0.5 * size.x / unit;
    float v = qt_TexCoord0.y;
    vec3 ice = mix(accent.rgb, vec3(0.80, 0.93, 1.0), 0.35);
    // Ice stays ice under a warm accent.
    ice = mix(ice, vec3(0.72, 0.91, 1.0), 0.85 * step(accent.b, accent.r));
    vec3 warm = gold.rgb;
    vec3 ac = mix(accent.rgb, vec3(0.93, 0.25, 0.30), bad);

    // ── Sky
    float up = line - v;                    // from the horizon
    vec2 g0 = q + look * vec2(0.003, 0.002);
    vec3 c = mix(vec3(0.030, 0.062, 0.105), mix(deep.rgb, vec3(0.004, 0.009, 0.022), 0.6), smoothstep(-0.05, 0.62, up));
    // The milky way, aslant.
    vec2 mw = vec2(g0.x * 0.86 + g0.y * 0.50, -g0.x * 0.50 + g0.y * 0.86);
    float cloud = fbm(mw * vec2(2.6, 5.5) + 11.0);
    float lane = exp(-sq((mw.y + 0.13 + (cloud - 0.5) * 0.16) * 5.2));
    float dust = smoothstep(0.42, 0.72, fbm(mw * vec2(4.0, 9.0) + 4.0));
    c += (vec3(0.10, 0.12, 0.21) + vec3(0.09, 0.05, 0.10) * cloud) * lane * (1.0 - 0.75 * dust) * 0.9;

    // Stars: many faint, some with a colour, few with rays.
    for (int n = 0; n < 3; n++) {
        float f = float(n), z = 0.012 + 0.020 * f + 0.028 * f * f;
        vec2 g = q + look * 0.004 * (1.0 + f) + f * 3.1;
        vec2 id = floor(g / z);
        float h = hash21(id + 31.0 * f), h2 = hash21(id + 77.0 + f);
        if (h < 0.30 + 0.45 * lane * (1.0 - f * 0.4)) {
            vec2 o = (id + 0.15 + 0.7 * vec2(hash21(id + 3.7), hash21(id + 9.1))) * z;
            vec2 d = abs(g - o) * unit;
            float mag = h2 * h2 * h2;
            float tw = 0.62 + 0.38 * sin(t * (0.7 + 2.6 * h) + h * 90.0);
            float r0 = 0.65 + 0.55 * f + 0.7 * mag;
            float star = exp(-dot(d, d) / (r0 * r0)) * (0.22 + 0.8 * mag + 0.18 * f);
            if (n == 2)
                star += (exp(-d.x * 1.7) * exp(-d.y * (0.42 - 0.24 * mag)) + exp(-d.y * 1.7) * exp(-d.x * (0.42 - 0.24 * mag))) * (0.10 + 0.75 * mag);
            vec3 tint = h2 < 0.33 ? vec3(0.70, 0.84, 1.0) : h2 < 0.72 ? vec3(0.95, 0.97, 1.0) : vec3(1.0, 0.86, 0.66);
            c += tint * star * tw * smoothstep(0.0, 0.16, up);
        }
    }
    // One falls now and then, each on its own way.
    {
        float cyc = floor(t / 7.0), u = fract(t / 7.0) * 7.0;
        float h = hash21(vec2(cyc, 2.0)), h2 = hash21(vec2(cyc, 8.0));
        if (u < 0.9 && h < 0.75) {
            vec2 from = vec2((h2 - 0.5) * 1.6 * side, head + 0.04 + 0.16 * h);
            vec2 way = normalize(vec2(h2 > 0.5 ? -1.0 : 1.0, 0.38 + 0.3 * h));
            vec2 l = q - from;
            float al = dot(l, way), off = abs(dot(l, vec2(-way.y, way.x))) * unit;
            float at_ = u * 0.75;
            float tail = smoothstep(at_ - 0.20, at_, al) * step(al, at_);
            c += vec3(0.85, 0.95, 1.0) * tail * tail * exp(-off * 1.1) * sin(u / 0.9 * 3.14) * 0.9;
        }
    }

    // ── The aurora, and under the horizon its likeness in the lake
    if (up > 0.0) {
        c += texture(veil, vec2(qt_TexCoord0.x, v / line)).rgb;
    } else {
        float k = -up;
        float wob = (noise(vec2(q.x * 26.0, q.y * 95.0)) - 0.5) * 0.010 * (1.0 + 4.0 * k);
        vec3 m = texture(veil, vec2(qt_TexCoord0.x + wob, clamp((line - k * 1.9 + wob) / line, 0.0, 1.0))).rgb;
        c = vec3(0.012, 0.026, 0.044) + m * 1.15;
    }

    // ── The land: grows up out of the haze; light wanders over the ice
    {
        float rise = (1.0 - grown) * 0.10;
        vec4 l = texture(land, clamp(qt_TexCoord0 + look * vec2(0.0022, 0.0) + vec2(0.0, rise), 0.0, 1.0));
        l *= smoothstep(0.0, 0.7, grown);
        float bright = dot(l.rgb, vec3(0.3, 0.5, 0.2));
        // The aurora's own colour comes and goes in it.
        vec3 au = texture(veil, vec2(qt_TexCoord0.x, 0.55)).rgb;
        float sweep = exp(-sq((q.x * 0.9 + q.y * 0.45 - (fract(t / 13.0) * 4.6 - 2.3)) * 5.5));
        float breath = 0.90 + 0.10 * sin(t * 0.33 + q.x * 2.1);
        l.rgb *= breath + au * 0.95 + sweep * 0.75;
        // Glints on the brightest grains.
        vec2 gi = floor(px / 3.0);
        float glint = hash21(gi);
        l.rgb += vec3(0.9, 0.97, 1.0) * step(0.985, glint) * smoothstep(0.38, 0.72, bright) * pow(0.5 + 0.5 * sin(t * (0.8 + glint * 1.0) + hash21(gi + 5.0) * 60.0), 18.0) * 0.9;
        c = l.rgb + c * (1.0 - l.a);
        c = mix(c, c * vec3(1.25, 0.45, 0.45), bad * 0.7);
    }
    // Mist lies on the lake and drifts.
    {
        float bank = exp(-sq((up + 0.012) * 15.0)) * (0.35 + 0.65 * fbm(vec2(q.x * 2.2 - t * 0.020, q.y * 9.0 + t * 0.008)));
        float near = smoothstep(0.02, -0.28, up) * smoothstep(0.40, 0.80, fbm(vec2(q.x * 1.6 + t * 0.028, q.y * 4.2 - t * 0.010) + 6.0));
        c = mix(c, vec3(0.24, 0.38, 0.49), clamp(bank * 0.50 + near * 0.26, 0.0, 0.7) * smoothstep(0.1, 0.8, grown));
    }

    // ── The dial round the clock
    float r = length(q), a = atan(q.x, -q.y);          // 0 at the head, clockwise
    float R = 0.25;
    float halo = exp(-abs(r - R) * 26.0);
    c = mix(c, deep.rgb * 0.7, 0.50 * smoothstep(R + 0.05, R - 0.04, r));
    c += ac * halo * (0.10 + 0.05 * sin(t * 0.9) + 0.25 * busy);
    float drawn = step(abs(a) / 3.1416, grown * 1.02);
    float ring = clamp(1.3 - abs(r - R) * unit, 0.0, 1.0) * 0.9 + clamp(1.0 - abs(r - R + 0.014) * unit, 0.0, 1.0) * 0.35;
    // Sixty ticks, lit up to the minute.
    float turn = (a < 0.0 ? a + TAU : a) / TAU;
    float k = turn * 60.0, near = abs(fract(k + 0.5) - 0.5) * TAU / 60.0 * r;
    float five = step(abs(fract(floor(k + 0.5) / 5.0 + 0.001)), 0.01);
    float tick = clamp(1.0 - near * unit, 0.0, 1.0) * smoothstep(0.0, e, r - R - 0.010) * smoothstep(0.0, e, R + 0.020 + 0.008 * five - r);
    float past = step(floor(k + 0.5), minute + 0.01);
    c += (warm * past * 0.85 + ice * (1.0 - past) * 0.30) * tick * drawn;
    // Light flowing round the ring; two broken arcs turning against each other.
    float flow = 0.62 + 0.38 * sin(a * 3.0 - t * 0.9) * sin(a * 2.0 + t * 0.5);
    c += mix(ice, warm, 0.55) * ring * flow * drawn;
    for (int n = 0; n < 2; n++) {
        float f = float(n), rr = R + 0.044 + 0.017 * f;
        float b = abs(fract((a + t * (f < 0.5 ? 0.06 : -0.045) + f) / TAU * (3.0 + f)) - 0.5) * 2.0;
        float arc = smoothstep(0.36 + 0.2 * f, 0.34 + 0.2 * f, b) * clamp(1.0 - abs(r - rr) * unit, 0.0, 1.0);
        c += ac * arc * (0.50 - 0.15 * f) * drawn;
        c += ice * exp(-length(vec2((b - 0.35 - 0.2 * f) * rr * 0.9, r - rr)) * unit * 0.55) * 0.55 * drawn;
    }

    // ── Sound from both edges to the dial: strands, and needles where they
    // swell (the Tacet's mark).
    float out_ = s.x - R - 0.075;
    if (out_ > -0.03) {
        float env = smoothstep(0.0, 0.10, out_) * smoothstep(side - R - 0.05, side - R - 0.40, out_);
        float swell = 0.35 + 0.65 * sq(0.5 + 0.5 * sin(s.x * 7.0 + t * 0.55)) + 0.9 * busy;
        for (int n = 0; n < 4; n++) {
            float f = float(n);
            float y = sin(s.x * (15.0 + 4.0 * f) + t * (0.9 + 0.22 * f) + f * 1.7) * (0.010 + 0.008 * f) * env * swell;
            float d = abs(q.y - y) * unit;
            c += mix(ice, ac, 0.25 * f) * (clamp(1.1 - d, 0.0, 1.0) * (0.55 - 0.11 * f) + exp(-d * 0.28) * 0.055) * smoothstep(-0.02, 0.03, out_) * grown;
        }
        float cell = 0.017, id = floor(s.x / cell);
        float hh = hash21(vec2(id, 5.0));
        float tall = env * swell * (0.012 + 0.060 * hh * hh) * (0.65 + 0.35 * sin(t * (1.2 + 2.0 * hh) + id));
        float dx = abs(s.x - (id + 0.5) * cell), taper = max(0.0, 1.0 - abs(q.y) / max(tall, 1e-4));
        c += mix(ice, warm, step(0.86, hh)) * clamp(1.0 + (0.0016 * taper - dx) * unit, 0.0, 1.0) * step(0.001, taper) * 0.55 * grown;
    }

    // ── Rings of a key typed, and a red one for a wrong word
    vec2 kc = q - vec2(0.0, R);
    float kr = length(kc);
    if (key < 1.4) {
        float w = key * 0.42;
        float ripple = exp(-abs(kr - 0.052 - w) * 70.0) * (1.0 - key / 1.4);
        c += ac * ripple * 0.42;
        c += ice * exp(-abs(kr - 0.052 - w * 0.72) * 260.0) * 0.35 * (1.0 - key / 1.4);
    }

    // ── Snow: far specks, flakes, and a few so near that they blur
    for (int n = 0; n < 5; n++) {
        float f = float(n), z = 0.050 + 0.040 * f + 0.022 * f * f;
        float gust = sin(t * 0.17 + f) * 0.05 + sin(t * 0.071 + f * 2.0) * 0.09;
        vec2 g = q + vec2(gust + t * 0.006 * (f + 1.0), -t * (0.012 + 0.011 * f)) + look * 0.005 * f + f * 1.7;
        vec2 id = floor(g / z);
        float h = hash21(id + 57.0 * f);
        if (h < 0.42 - 0.05 * f) {
            float sz = hash21(id + 13.0);
            vec2 o = (id + 0.5 + vec2(0.30 * sin(t * (0.4 + 0.6 * sz) + h * 40.0), 0.34 * (hash21(id + 2.0) * 2.0 - 1.0))) * z;
            vec2 d = (g - o) * unit;
            float rr = 0.8 + 0.75 * f * (0.5 + sz) + (n == 4 ? 7.0 : 0.0);
            float dd = length(d);
            float flake = n == 4 ? smoothstep(rr, rr * 0.55, dd) * 0.085 : exp(-dd * dd / (rr * rr)) * (0.22 + 0.10 * f);
            c += vec3(0.80, 0.91, 1.0) * flake;
        }
    }

    // The edges fall back; a wrong word reddens them.
    float vig = smoothstep(0.55, 1.15, length((qt_TexCoord0 - 0.5) * vec2(1.35, 1.25)));
    c *= 1.0 - 0.45 * vig;
    c += vec3(0.55, 0.06, 0.10) * vig * bad * 0.8;
    c += (hash21(px + fract(t)) - 0.5) / 255.0;
    fragColor = vec4(c, 1.0) * qt_Opacity;
    fragColor.rgb = shifted(fragColor.rgb, shift);
}
