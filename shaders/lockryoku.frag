#version 440
#extension GL_GOOGLE_include_directive : require
// The lock screen in the Ryoku edition, a print cut in lines and the same
// left and right: the great sun behind the clock with its rays, clouds,
// mountains over the sea, a gate in the water on either side, boughs of maple
// from the corners and their leaves on the wind. Output is opaque.

layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    vec2 size;
    vec2 centre;
    float unit;
    vec2 look;
    float t;
    float grown;
    float key;
    float bad;
    float busy;
    float minute;
    vec4 accent;
    vec4 gold;
    vec4 deep;
};

#include "engrave.glsl"
#include "flora.glsl"

float cov(float d) { return clamp(0.5 - d, 0.0, 1.0); }

// A maple leaf in the hand: five broad lobes with teeth, and its stalk.
float acer(vec2 p, float r) {
    float a = atan(p.x, -p.y), k = abs(cos(2.5 * a));
    float tooth = 0.07 * abs(cos(12.5 * a)) * (1.0 - k * k * k);
    float d = (length(p) - r * (0.40 + 0.60 * k * (0.35 + 0.65 * k) + tooth) * (0.82 + 0.22 * cos(a))) * 0.75;
    return min(d, seg(p, vec2(0.0), vec2(r * 0.10, r * 1.05)) - 0.5);
}

// A mountain's height over the sea at x.
float ridge(float x, float at_, float w, float h) {
    float d = abs(x - at_) / w;
    return h * max(0.0, exp(-d * 1.6) * 1.12 - 0.12) + (eNoise(vec2(x * 24.0, at_ * 9.0)) - 0.5) * 0.012 * smoothstep(1.6, 0.4, d);
}

void main() {
    vec2 px = qt_TexCoord0 * size;
    vec2 q = (px - centre) / unit;
    vec2 s = vec2(abs(q.x), q.y);
    float head = -centre.y / unit, foot = (size.y - centre.y) / unit, side = 0.5 * size.x / unit;
    vec3 ink = gold.rgb, red = accent.rgb;
    vec3 c = vec3(0.012, 0.010, 0.009);
    float R = 0.272, sea = 0.475 + look.y * 0.003;
    float rise = (1.0 - grown) * 0.34;
    vec2 ps = q - vec2(-look.x * 0.004, rise);
    float ds = (length(ps) - R) * unit;
    float glow = exp(-max(ds, 0.0) / (0.16 * unit));

    if (q.y < sea) {
        // Rays cut from the sun, long and short in turn.
        float a = atan(ps.x, -ps.y);
        float ray = abs(fract(a / 6.2831853 * 48.0 + 0.5) - 0.5) * 2.0;
        float odd = step(0.5, fract(floor(a / 6.2831853 * 48.0 + 0.5) * 0.5));
        float len = R + 0.055 + 0.34 * mix(0.55, 1.0, odd) * grown;
        float rr = length(ps);
        float w = (rr - R - 0.022) / max(0.001, len - R - 0.022);
        if (w > 0.0 && w < 1.0) {
            float d = ray * 0.5 / 48.0 * 6.2831853 * rr * unit;
            c = mix(c, mix(red, ink, 0.25), cov(d - 1.5 * (1.0 - w)) * (0.34 + 0.14 * sin(t * 0.6 + a * 6.0)) * (1.0 - w * 0.5));
        }
        // Clouds: long lines bent by the wind, open round the sun.
        vec2 g = vec2(s.x * 3.1 - t * 0.010, q.y * 9.5);
        float n = eNoise(g) * 0.6 + eNoise(g * 2.3 + 4.0) * 0.4;
        float wide = smoothstep(0.46, 0.86, n) * 0.60 * smoothstep(R - 0.02, R + 0.16, rr) + glow * 0.16;
        c = mix(c, mix(ink, red, clamp(glow * 0.9, 0.0, 1.0)), burin(px.y + n * 34.0, 4.0, wide * grown) * 0.40);

        // The sun itself, cut in lines toward its foot.
        float disc = cov(ds);
        float low = smoothstep(-0.30, 1.0, ps.y / R);
        float cut_ = burin(px.y + sin(px.x * 0.018 + t * 0.35) * 1.6, 7.0, 1.0 - 0.62 * low);
        vec3 sun = mix(red * 0.74, red * 0.50, low);
        sun *= 0.90 + 0.10 * eNoise(ps * 60.0);
        c = mix(c, mix(sun * 0.30, sun, cut_), disc);
        c = mix(c, mix(red, vec3(1.0, 0.80, 0.70), 0.35), cov(abs(ds) - 0.6) * 0.8);
        // Marks of the hour round it, lit up to the minute.
        float turn_ = (a < 0.0 ? a + 6.2831853 : a) / 6.2831853 * 60.0;
        float near = abs(fract(turn_ + 0.5) - 0.5) / 60.0 * 6.2831853 * rr * unit;
        float past = step(floor(turn_ + 0.5), minute + 0.01);
        c = mix(c, mix(ink * 0.55, ink, past), cov(near - 0.4) * step(R + 0.008, rr) * step(rr, R + 0.018) * (0.35 + 0.65 * past));
        c += red * exp(-abs(ds) / (0.018 * unit)) * (0.10 + 0.22 * busy);

        // Stars, small crosses of the graver, away from the sun.
        vec2 cell = vec2(0.050, 0.043), id = floor(s / cell);
        float h = eHash(id + 50.0);
        if (h < 0.34) {
            vec2 e = abs(s - (id + 0.25 + 0.5 * vec2(eHash(id + 3.0), eHash(id + 7.0))) * cell) * unit;
            float arm = 1.5 + 3.5 * eHash(id + 11.0);
            c = mix(c, ink, step(min(e.x, e.y), 0.5) * step(max(e.x, e.y), arm) * smoothstep(R, R + 0.2, rr) * (0.42 + 0.34 * sin(t * (0.7 + h * 4.0) + h * 80.0)));
        }

        // Mountains, three ranks; each is dark, hatched on its lee side, with
        // snow at the peak.
        for (int n_ = 0; n_ < 3; n_++) {
            float f = float(n_);
            float at_ = side * (0.58 + 0.23 * f) - look.x * 0.003 * (f + 1.0) * sign(q.x);
            float w = 0.20 + 0.05 * f, h_ = (0.150 + 0.085 * f) * (0.3 + 0.7 * grown);
            float top = ridge(s.x, at_, w, h_);
            float up = sea - q.y;
            float d = (up - top) * unit;
            if (d < 1.0 && top > 0.002) {
                float lee = step(at_, s.x + 0.012 * sin(up * 90.0));
                float down = (top - up);
                float hatch = burin(px.x * 0.5 * (q.x < 0.0 ? -1.0 : 1.0) + px.y * 0.9 + eNoise(px * 0.03) * 6.0, 5.0, lee * 0.36 + 0.10);
                float snow = smoothstep(0.62, 0.80, up / h_ + 0.10 * eNoise(vec2(s.x * 70.0, f)));
                vec3 m = mix(vec3(0.020, 0.017, 0.015), ink * 0.42, hatch);
                m = mix(m, ink * (0.86 - 0.32 * lee), snow);
                c = mix(c, m, cov(d));
                c = mix(c, ink * 0.8, cov(abs(d) - 0.3) * 0.65);
            }
        }
    } else {
        // The sea and the sun's road on it.
        float mx = s.x * unit;
        float k = (q.y - sea) / max(0.001, foot - sea);
        float wave = sin(mx * (0.050 - 0.030 * k) + t * 0.7 + k * 9.0) * (1.0 + 3.4 * k) + sin(mx * 0.017 - t * 0.4) * 2.6 * k;
        float y = px.y + wave;
        float road = exp(-pow(ps.x / (R * (0.50 + 0.75 * k)), 2.0)) * (0.58 + 0.42 * sin(y * 0.9 + mx * 0.06 - t * 1.4));
        float wide = 0.20 + 0.24 * eNoise(vec2(mx * 0.012 + t * 0.04, y * 0.06)) + road * 0.62 * grown;
        c = mix(c, mix(ink, red, clamp(road * 1.4 * grown, 0.0, 1.0)), burin(y, 4.0, wide) * (0.34 + 0.36 * road));
    }
    c = mix(c, ink, cov(abs(q.y - sea) * unit - 0.5) * 0.55);

    // A gate in the water on either side.
    {
        float gx = side * 0.545;
        vec2 g = vec2(s.x - gx, q.y - sea) / 0.115;
        float gu = 0.115 * unit;
        float lift = 0.10 * g.x * g.x;
        float leg = max(abs(abs(g.x) - 0.42 - 0.05 * g.y) - 0.045, max(g.y - 0.16, -1.06 - g.y));
        float beam = max(abs(g.y + 0.80) - 0.040, abs(g.x) - 0.56);
        float top = max(abs(g.y + 1.10 + lift) - 0.062, abs(g.x) - 0.74);
        float cap = max(abs(g.y + 1.19 + lift) - 0.034, abs(g.x) - 0.82);
        float plaque = max(abs(g.x) - 0.05, abs(g.y + 0.95) - 0.11);
        float d = min(min(leg, beam), min(min(top, cap), plaque)) * gu;
        vec3 wood = mix(red * 0.88, red * 0.36, burin(px.y + px.x * 0.4, 5.0, 0.42));
        wood = mix(wood, vec3(0.03, 0.02, 0.02), cov(cap * gu));
        c = mix(c, wood, cov(d) * smoothstep(0.35, 0.8, grown));
        c = mix(c, mix(red, ink, 0.5), cov(abs(d) - 0.35) * 0.45 * smoothstep(0.35, 0.8, grown));
    }

    // Boughs from both upper corners, breathing in the wind.
    {
        float sway = sin(t * 0.55) * 0.004 + sin(t * 1.3) * 0.0015;
        vec2 b = vec2(side - s.x, q.y - head);
        b.y -= sway * b.x * 10.0;
        float d = 1e3;
        vec2 p0 = vec2(-0.02, 0.125);
        for (int n = 0; n < 6; n++) {
            float f = float(n);
            vec2 p1 = vec2(0.078 * (f + 1.0), 0.125 + 0.026 * sin(f * 1.9 + 0.6) - 0.007 * f);
            d = min(d, seg(b, p0, p1) - 0.0085 * (1.0 - f / 6.6));
            // A twig off every joint, up and down in turn.
            vec2 tw = p1 + vec2(0.050, mod(f, 2.0) < 0.5 ? 0.052 : -0.044) * (1.0 - f * 0.07);
            d = min(d, seg(b, p1, tw) - 0.0024);
            p0 = p1;
        }
        d *= unit;
        vec3 bark = mix(ink * 0.20, ink * 0.74, burin(b.y * unit + b.x * unit * 0.25, 4.0, 0.42));
        c = mix(c, bark, cov(d) * grown);
        for (int n = 0; n < 15; n++) {
            float f = float(n), h = eHash(vec2(f, 4.0)), h2 = eHash(vec2(f, 9.0));
            float j = mod(f, 6.0);
            vec2 at_ = vec2(0.078 * (j + 1.0), 0.125 + 0.026 * sin(j * 1.9 + 0.6) - 0.007 * j) + vec2(0.050, mod(j, 2.0) < 0.5 ? 0.052 : -0.044) * (0.25 + 0.95 * h);
            at_ += (vec2(h2, h) - 0.5) * 0.034;
            float r = (0.0155 + 0.0125 * h2) * unit * smoothstep(0.2, 0.9, grown);
            vec2 l = turn((b - at_) * unit, h * 6.28 + sin(t * (0.6 + h) + f) * 0.16);
            float m = acer(l, r);
            vec3 leaf_ = mix(red * 0.86, mix(red, vec3(0.95, 0.62, 0.28), 0.55), h);
            c = mix(c, mix(leaf_ * 0.45, leaf_, burin(l.y + l.x * 0.5, 3.4, 0.80)), cov(m));
        }
    }
    // Leaves on the wind.
    for (int n = 0; n < 2; n++) {
        float f = float(n), z = 0.30 + 0.12 * f;
        vec2 g = q + vec2(t * (0.018 + 0.010 * f), -t * (0.024 + 0.012 * f)) + vec2(0.13, 0.07) * f;
        vec2 id = floor(g / z);
        float h = eHash(id + 21.0 * f);
        if (h < 0.42) {
            vec2 o = (id + 0.5 + 0.26 * vec2(sin(t * 0.8 + h * 50.0), eHash(id + 5.0) * 2.0 - 1.0)) * z;
            vec2 l = turn((g - o) * unit, t * (0.4 + h) + h * 20.0);
            l.x /= 0.45 + 0.55 * abs(sin(t * 0.7 + h * 30.0));
            float m = acer(l, (0.0085 + 0.0055 * f) * unit);
            c = mix(c, mix(red * 0.9, vec3(0.90, 0.55, 0.26), step(0.24, h)), cov(m) * 0.85);
        }
    }

    // A key typed: a ring cut outward from the portrait.
    if (key < 1.4) {
        float kr = length(q - vec2(0.0, 0.25));
        float d = abs(kr - 0.055 - key * 0.42) * unit;
        c = mix(c, mix(red, ink, 0.6), cov(d - 1.1 * (1.0 - key / 1.4)) * 0.75 * (1.0 - key / 1.4));
    }
    float vig = smoothstep(0.60, 1.15, length((qt_TexCoord0 - 0.5) * vec2(1.35, 1.25)));
    c *= 1.0 - 0.35 * vig;
    c += red * vig * bad * 0.55;
    fragColor = vec4(c, 1.0) * qt_Opacity;
}
