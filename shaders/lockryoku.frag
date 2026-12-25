#version 440
#extension GL_GOOGLE_include_directive : require
// The lock screen in the Ryoku edition, a print cut in lines: the great sun
// behind the clock with its rays, clouds, two different shores over the sea
// (a pagoda on one, a gate in the water, a boat with its lantern on the
// other), cranes, boughs of maple from the corners and their leaves on the
// wind. Weighed alike left and right, nowhere a copy. Output is opaque.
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
    vec4 shift;     // shift.glsl
};
#include "shift.glsl"

#include "engrave.glsl"
#include "flora.glsl"

float cov(float d) { return clamp(0.5 - d, 0.0, 1.0); }

// A mountain's height over the sea at x.
float ridge(float x, float at_, float w, float h) {
    float d = abs(x - at_) / w;
    return h * max(0.0, exp(-d * 1.6) * 1.12 - 0.12) + (eNoise(vec2(x * 24.0, at_ * 9.0)) - 0.5) * 0.012 * smoothstep(1.6, 0.4, d);
}

void main() {
    vec2 px = qt_TexCoord0 * size;
    vec2 q = (px - centre) / unit;
    vec2 s = vec2(abs(q.x), q.y);
    float hand = q.x < 0.0 ? 0.0 : 1.0;     // which side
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
        vec2 g = vec2(q.x * 3.1 - t * 0.014 + 40.0, q.y * 9.5);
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
        vec2 cell = vec2(0.050, 0.043), id = floor(q / cell);
        float h = eHash(id + 50.0);
        if (h < 0.34) {
            vec2 e = abs(q - (id + 0.25 + 0.5 * vec2(eHash(id + 3.0), eHash(id + 7.0))) * cell) * unit;
            float arm = 1.5 + 3.5 * eHash(id + 11.0);
            c = mix(c, ink, step(min(e.x, e.y), 0.5) * step(max(e.x, e.y), arm) * smoothstep(R, R + 0.2, rr) * (0.42 + 0.34 * sin(t * (0.7 + h * 4.0) + h * 80.0)));
        }

        // Cranes, a few in a loose line, each beating its wings in its time.
        for (int n = 0; n < 6; n++) {
            float f = float(n), h1 = eHash(vec2(f, 31.0));
            float run = fract(t * 0.0085 + 0.13) * 2.6 * side - 1.3 * side;
            vec2 at_ = vec2(run - 0.052 * f - 0.02 * h1, -0.262 + 0.020 * abs(f - 2.0) + 0.010 * sin(t * 0.5 + f) - 0.02 * run);
            vec2 l = (q - at_) / (0.017 + 0.004 * h1);
            if (abs(l.x) > 1.7 || abs(l.y) > 1.3)
                continue;
            float beat = sin(t * (3.1 + h1) + f * 1.9), uu = unit * 0.017;
            float w = abs(l.x + 0.05);
            float wing = -0.10 - (0.62 * beat) * w + 0.42 * w * w * beat;
            float d = max(abs(l.y - wing) - 0.10 * (1.0 - w * 0.85), w - 1.10);
            d = min(d, max(abs(l.y + 0.02 + 0.05 * l.x) - 0.055 * (1.0 - abs(l.x) * 0.55), abs(l.x) - 1.0));
            c = mix(c, w > 0.72 ? ink * 0.30 : ink, cov(d * uu) * grown);
        }

        // Mountains, four ranks, each side its own; dark, hatched on the lee
        // side, with snow at the peak and mist between them.
        for (int n_ = 0; n_ < 4; n_++) {
            float f = float(n_), h1 = eHash(vec2(f, 3.0 + 9.0 * hand)), h2 = eHash(vec2(f, 17.0 + 5.0 * hand));
            float at_ = side * (0.46 + 0.185 * f + 0.11 * (h1 - 0.5)) - look.x * 0.003 * (f + 1.0) * sign(q.x);
            float w = 0.15 + 0.045 * f + 0.05 * h2, h_ = (0.095 + 0.070 * f + 0.055 * (h2 - 0.4)) * (0.3 + 0.7 * grown);
            float crag = (eNoise(vec2(s.x * 38.0, f + 20.0 * hand)) - 0.5) * 0.016 + (eNoise(vec2(s.x * 110.0, f + 9.0 * hand)) - 0.5) * 0.006;
            float body = ridge(s.x, at_, w, h_);
            float top = body + crag * smoothstep(0.0, 0.05, body);
            float up = sea - q.y;
            float d = (up - top) * unit;
            if (d < 1.0 && top > 0.002) {
                float deep_ = (top - up);
                float gully = eNoise(vec2(s.x * 42.0 + deep_ * 30.0, deep_ * 12.0 + f + 30.0 * hand));
                float lee = smoothstep(-0.02, 0.02, s.x - at_ + 0.06 * (gully - 0.5) + deep_ * 0.10 * (h1 - 0.5));
                float hatch = burin((q.x * 0.5 + q.y * 0.9) * unit + gully * 16.0, 4.6, 0.08 + lee * 0.30 + 0.22 * smoothstep(0.62, 0.80, gully));
                float snow = smoothstep(0.50, 0.74, up / max(0.01, h_) + 0.42 * (gully - 0.5));
                vec3 m = mix(vec3(0.020, 0.017, 0.015), ink * 0.44, hatch);
                m = mix(m, ink * mix(0.92, 0.46, lee) * (0.86 + 0.2 * gully), snow * (0.75 + 0.25 * burin(q.y * unit + gully * 9.0, 4.0, 0.8)));
                // Rim of light on the side toward the sun.
                m += red * 0.55 * exp(d * 0.10) * (1.0 - lee) * exp(-max(0.0, s.x - 0.35) * 1.8);
                float mist = smoothstep(0.075, 0.0, up) * (0.45 + 0.55 * eNoise(vec2(q.x * 5.0 - t * 0.03, f)));
                m = mix(m, vec3(0.050, 0.040, 0.036) + ink * 0.10 * burin(px.y, 4.0, 0.35), mist * 0.75);
                c = mix(c, m, cov(d));
                c = mix(c, ink * 0.85, cov(abs(d) - 0.35) * 0.6);
            }
        }
        // A pagoda on the right shore.
        {
            vec2 g = vec2(q.x - side * 0.80, sea - q.y - 0.005) / 0.036;
            float gu = 0.036 * unit, d = 1e3, win = 1e3;
            for (int i = 0; i < 5; i++) {
                float f = float(i), y = f * 0.86, w = 1.30 - 0.17 * f;
                float eave = y + 0.62 + 0.16 * pow(abs(g.x) / w, 3.0);
                d = min(d, max(abs(g.y - eave) - 0.105 * (1.15 - abs(g.x) / w), abs(g.x) - w));
                vec2 b = abs(g - vec2(0.0, y + 0.28)) - vec2(0.62 - 0.085 * f, 0.31);
                d = min(d, max(b.x, b.y));
                win = min(win, max(abs(abs(g.x) - 0.24 + 0.03 * f) - 0.085, abs(g.y - y - 0.27) - 0.13));
            }
            d = min(d, max(abs(g.x) - 0.035 - 0.05 * step(0.55, fract(g.y * 4.0)), abs(g.y - 4.85) - 0.62));
            c = mix(c, mix(vec3(0.018, 0.014, 0.012), red * 0.42, burin(px.y, 4.0, 0.30) * step(g.x, 0.1)), cov(d * gu) * smoothstep(0.35, 0.8, grown));
            c = mix(c, mix(red, ink, 0.45), cov(abs(d * gu) - 0.35) * 0.55 * smoothstep(0.35, 0.8, grown));
            c = mix(c, vec3(1.0, 0.72, 0.34), cov(win * gu) * (0.70 + 0.12 * sin(t * 2.3 + floor(g.y) * 2.0)) * smoothstep(0.6, 1.0, grown));
            c += vec3(0.90, 0.48, 0.16) * exp(-length(g - vec2(0.0, 2.0)) * 0.85) * 0.13 * grown;
        }
    } else {
        // The sea and the sun's road on it.
        float mx = s.x * unit;
        float k = (q.y - sea) / max(0.001, foot - sea);
        float wave = (eNoise(vec2(q.x * 7.0 + t * 0.15 + 9.0, k * 6.0 - t * 0.12)) - 0.5) * 10.0 * k + sin(mx * (0.050 - 0.030 * k) + t * 0.7 + k * 9.0) * (1.0 + 3.4 * k) + sin(mx * 0.017 - t * 0.4) * 2.6 * k;
        float y = px.y + wave;
        float road = exp(-sq(ps.x / (R * (0.50 + 0.75 * k)))) * (0.58 + 0.42 * sin(y * 0.9 + mx * 0.06 - t * 1.4));
        float wide = 0.20 + 0.26 * eNoise(vec2(q.x * unit * 0.012 + t * 0.05 + 30.0, y * 0.06)) + 0.30 * smoothstep(0.80, 0.95, eNoise(vec2(q.x * unit * 0.020 - t * 0.09 + 60.0, y * 0.17))) + road * 0.62 * grown;
        c = mix(c, mix(ink, red, clamp(road * 1.4 * grown, 0.0, 1.0)), burin(y, 4.0, wide) * (0.34 + 0.36 * road));
    }
    c = mix(c, ink, cov(abs(q.y - sea) * unit - 0.5) * 0.55);

    // A gate in the water, near on the left, far on the right.
    {
        float gs = mix(0.128, 0.074, hand), gx = side * mix(0.560, 0.470, hand);
        vec2 g = vec2(s.x - gx, q.y - sea) / gs;
        float gu = gs * unit;
        float lift = 0.10 * g.x * g.x;
        float leg = max(abs(abs(g.x) - 0.42 - 0.05 * g.y) - 0.045, max(g.y - 0.16, -1.06 - g.y));
        float beam = max(abs(g.y + 0.80) - 0.040, abs(g.x) - 0.56);
        float top = max(abs(g.y + 1.10 + lift) - 0.062, abs(g.x) - 0.74);
        float cap = max(abs(g.y + 1.19 + lift) - 0.034, abs(g.x) - 0.82);
        float plaque = max(abs(g.x) - 0.05, abs(g.y + 0.95) - 0.11);
        float d = min(min(leg, beam), min(min(top, cap), plaque)) * gu;
        vec3 wood = mix(red * 0.88, red * 0.36, burin(px.y + px.x * 0.4, 5.0, 0.42));
        wood = mix(wood, vec3(0.03, 0.02, 0.02), cov(cap * gu));
        // Its likeness in the water, broken by the waves.
        if (q.y > sea) {
            vec2 m = vec2(g.x + 0.10 * sin(g.y * 16.0 - t * 1.7) * (0.3 + g.y), -g.y * 0.92);
            float md = min(max(abs(abs(m.x) - 0.42) - 0.06, -1.06 - m.y), min(max(abs(m.y + 0.80) - 0.05, abs(m.x) - 0.56), max(abs(m.y + 1.13) - 0.09, abs(m.x) - 0.76)));
            c = mix(c, red * 0.62, cov(md * gu) * burin(px.y + 2.0 * sin(px.x * 0.03 + t), 5.0, 0.55) * 0.62 * smoothstep(0.35, 0.8, grown));
        }
        c = mix(c, wood, cov(d) * smoothstep(0.35, 0.8, grown));
        c = mix(c, mix(red, ink, 0.5), cov(abs(d) - 0.35) * 0.45 * smoothstep(0.35, 0.8, grown));
    }
    // A boat under its lantern, on the right water.
    {
        float bob = 0.0022 * sin(t * 0.9) , roll = 0.030 * sin(t * 0.7 + 1.0);
        vec2 g = turn(vec2(q.x - side * 0.63 - 0.02 * sin(t * 0.05), q.y - sea - 0.052 - bob) / 0.060, roll);
        float gu = 0.060 * unit;
        float hull = max(abs(g.x) - 1.25 + 0.55 * max(0.0, g.y), max(g.y - 0.20, -(g.y + 0.10 + 0.24 * g.x * g.x * 0.62)));
        float hut = max(abs(g.x + 0.15) - 0.42, max(-0.52 - g.y + 0.30 * sq(abs(g.x + 0.15)), g.y + 0.10));
        float man = min(length(g - vec2(0.78, -0.62)) - 0.085, max(abs(g.x - 0.78) - 0.09 - 0.10 * (g.y + 0.5), abs(g.y + 0.33) - 0.22));
        man = min(man, max(abs(g.y + 0.665 - 0.25 * abs(g.x - 0.78)) - 0.035, abs(g.x - 0.78) - 0.19));
        float pole = seg(g, vec2(0.98, -0.95), vec2(1.12, 0.30)) - 0.018;
        float d = min(min(hull, hut), min(man, pole));
        c = mix(c, mix(vec3(0.020, 0.016, 0.014), ink * 0.42, burin(px.y + px.x * 0.3, 4.0, 0.34)), cov(d * gu) * grown);
        c = mix(c, ink, cov(abs(d * gu) - 0.35) * 0.60 * grown);
        vec2 lp = g - vec2(-0.98, -0.46);
        c = mix(c, vec3(1.0, 0.62, 0.24), cov((length(lp * vec2(1.25, 1.0)) - 0.135) * gu) * grown);
        c = mix(c, ink * 0.7, cov((seg(g, vec2(-0.98, -0.62), vec2(-0.98, 0.0)) - 0.016) * gu) * grown);
        float fl = 0.86 + 0.14 * sin(t * 5.3) * sin(t * 3.1);
        c += vec3(1.0, 0.50, 0.17) * exp(-length(lp) * 1.9) * 0.42 * fl * grown;
        // Its light on the water.
        float dr = (g.y - 0.22);
        if (dr > 0.0)
            c += vec3(1.0, 0.50, 0.17) * exp(-sq((lp.x + 0.12 * sin(dr * 14.0 - t * 2.0)) * 3.4)) * exp(-dr * 1.1) * burin(px.y, 5.0, 0.6) * 0.62 * fl * grown;
    }

    // Boughs from both upper corners, each grown its own way.
    {
        float sway = sin(t * 0.55 + 1.7 * hand) * 0.004 + sin(t * 1.3) * 0.0015;
        vec2 b = vec2(side - s.x, q.y - head);
        b.y -= sway * b.x * 10.0;
        float d = 1e3;
        float hy = mix(0.125, 0.092, hand), reach_ = mix(0.078, 0.066, hand), bend = mix(1.9, 2.7, hand), seat = mix(0.6, 2.3, hand);
        b.y -= hand * 0.10 * b.x;
        vec2 p0 = vec2(-0.02, hy);
        for (int n = 0; n < 6; n++) {
            float f = float(n);
            vec2 p1 = vec2(reach_ * (f + 1.0), hy + 0.026 * sin(f * bend + seat) - 0.007 * f);
            d = min(d, seg(b, p0, p1) - 0.0085 * (1.0 - f / 6.6));
            // A twig off every joint, up and down in turn.
            vec2 tw = p1 + vec2(0.050, mod(f, 2.0) < 0.5 ? 0.052 : -0.044) * (1.0 - f * 0.07);
            d = min(d, seg(b, p1, tw) - 0.0024);
            p0 = p1;
        }
        d *= unit;
        vec3 bark = mix(ink * 0.20, ink * 0.74, burin(b.y * unit + b.x * unit * 0.25, 4.0, 0.42));
        c = mix(c, bark, cov(d) * grown);
        for (int n = 0; n < 34; n++) {
            float f = float(n), h = eHash(vec2(f, 4.0 + 40.0 * hand)), h2 = eHash(vec2(f, 9.0 + 40.0 * hand));
            float j = mod(f, 6.0);
            vec2 at_ = vec2(reach_ * (j + 1.0), hy + 0.026 * sin(j * bend + seat) - 0.007 * j) + vec2(0.050, mod(j, 2.0) < 0.5 ? 0.052 : -0.044) * (0.25 + 0.95 * h);
            at_ += (vec2(h2, h) - 0.5) * 0.062;
            float r = (0.0155 + 0.0125 * h2) * unit * smoothstep(0.2, 0.9, grown);
            vec2 l = turn((b - at_) * unit, h * 6.28 + sin(t * (0.6 + h) + f) * 0.16);
            if (dot(l, l) > r * r * 2.4)
                continue;
            float m = acer(l, r);
            vec3 leaf_ = mix(red * 0.86, mix(red, vec3(0.95, 0.62, 0.28), 0.55), h);
            c = mix(c, mix(leaf_ * 0.45, leaf_, burin(l.y + l.x * 0.5, 3.4, 0.80)) * (1.0 - 0.45 * veins(l)), cov(m));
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
    fragColor.rgb = shifted(fragColor.rgb, shift);
}
