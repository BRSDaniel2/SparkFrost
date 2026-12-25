#version 440
// The lock screen's night in the SparkFrost edition, the same left and right:
// curtains of aurora, stars, a dial of light round the clock whose foot is
// the portrait's place, sound running in from both edges to it, spires of ice
// at the foot and snow. A key typed sends a ring out. Output is opaque.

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
};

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
    vec3 c = mix(deep.rgb * 0.75, mix(deep.rgb, vec3(0.13, 0.22, 0.31), 0.9), v * v);
    float cloud = fbm(vec2(s.x * 2.2 + 3.0, q.y * 2.6) + vec2(0.0, t * 0.010) + look * vec2(0.0, 0.01));
    c += vec3(0.10, 0.17, 0.27) * smoothstep(0.42, 0.85, cloud) * 0.55;

    // Three curtains of aurora, folding slowly.
    for (int n = 0; n < 3; n++) {
        float f = float(n);
        float fold = fbm(vec2(s.x * (1.7 + f * 0.6) + f * 7.0, t * 0.035 + f * 3.0));
        float base = head * (0.32 - 0.16 * f) + (fold - 0.5) * 0.42 - 0.02 * f;
        float over_ = base - q.y;
        float ray = 0.55 + 0.45 * noise(vec2((s.x + fold * 0.30) * (46.0 - 9.0 * f), t * 0.12 + f * 5.0));
        float lit = smoothstep(-0.11, 0.05, over_) * exp(-max(over_, 0.0) * (5.2 + f)) * ray;
        lit *= smoothstep(0.06, 0.34, s.x) * (0.6 + 0.4 * sin(t * 0.21 + f * 2.1 + s.x * 3.0));
        vec3 hue = mix(ac, f < 1.5 ? vec3(0.42, 0.86, 0.76) : vec3(0.60, 0.52, 0.95), 0.35 + 0.18 * f);
        c += hue * lit * (0.40 - 0.07 * f) * grown;
    }

    // ── Stars at two depths
    for (int n = 0; n < 2; n++) {
        float f = float(n), z = 0.052 + 0.045 * f;
        vec2 g = s + vec2(look.x * (q.x < 0.0 ? -1.0 : 1.0), look.y) * 0.004 * (1.0 + f);
        vec2 id = floor(g / z);
        float h = hash21(id + 31.0 * f);
        if (h < 0.42) {
            vec2 o = (id + 0.2 + 0.6 * vec2(hash21(id + 3.7), hash21(id + 9.1))) * z;
            vec2 d = abs(g - o) * unit;
            float tw = 0.45 + 0.55 * sin(t * (0.6 + 2.0 * h) + h * 90.0);
            float r = 0.8 + 1.1 * f * h * 2.0;
            float star = exp(-dot(d, d) / (r * r)) + f * 0.6 * exp(-d.x * 1.6) * exp(-d.y * 0.22) + f * 0.6 * exp(-d.y * 1.6) * exp(-d.x * 0.22);
            c += mix(ice, warm, step(0.30, h)) * star * tw * (0.55 + 0.4 * f) * smoothstep(foot, 0.10, q.y);
        }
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
        float swell = 0.35 + 0.65 * pow(0.5 + 0.5 * sin(s.x * 7.0 + t * 0.55), 2.0) + 0.9 * busy;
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

    // ── Ice at the foot, taller toward the edges
    float mist = smoothstep(foot - 0.30, foot, q.y);
    c += vec3(0.30, 0.44, 0.56) * mist * mist * (0.25 + 0.20 * fbm(vec2(s.x * 3.0 - t * 0.03, q.y * 5.0)));
    for (int n = 0; n < 13; n++) {
        float f = float(n), h1 = hash21(vec2(f, 1.3)), h2 = hash21(vec2(f, 7.9));
        float at_ = side * (0.30 + 0.75 * f / 12.0) + (h1 - 0.5) * 0.05;
        float reach = clamp((at_ - side * 0.24) / (side * 0.76), 0.0, 1.0);
        float tall = (0.05 + 0.33 * reach * reach) * (0.55 + 0.75 * h2) * (0.25 + 0.75 * grown);
        float half_ = 0.013 + 0.022 * h1 * (0.5 + reach);
        float lean = (h2 - 0.62) * 0.55;
        vec2 l = vec2(s.x - at_, foot + 0.01 - q.y);
        l.x -= l.y * lean;
        float tip = clamp((tall - l.y) / (half_ * 2.6), 0.0, 1.0);
        float inside = (half_ * tip - abs(l.x)) * unit;
        if (inside > -1.0 && l.y > -0.02 && l.y < tall) {
            float ridge = half_ * (h1 - 0.5) * 0.7 * tip;
            float left = step(l.x, ridge);
            float up = clamp(l.y / tall, 0.0, 1.0);
            float vein = noise(vec2(l.x * 160.0, l.y * 24.0 + f * 9.0));
            vec3 body = mix(vec3(0.08, 0.17, 0.26), ice, (0.10 + 0.34 * left + 0.32 * up) * (0.72 + 0.4 * vein));
            body += ice * 0.55 * clamp(1.2 - abs(l.x - ridge) * unit, 0.0, 1.0) * (0.35 + 0.65 * up);
            body += vec3(1.0) * 0.55 * clamp(1.4 - abs(inside), 0.0, 1.0);
            // A gleam climbing it now and then.
            float gleam = fract(t * 0.07 + h1 * 3.0) * 3.0;
            body += vec3(0.9, 0.97, 1.0) * exp(-abs(up - gleam) * 14.0) * 0.55;
            c = mix(c, body, clamp(inside + 0.5, 0.0, 1.0) * (0.50 + 0.34 * up));
        }
    }

    // ── Snow, near and far
    for (int n = 0; n < 3; n++) {
        float f = float(n), z = 0.090 + 0.055 * f;
        vec2 g = q + vec2(sin(t * 0.25 + f * 2.0) * 0.02, -t * (0.016 + 0.011 * f)) + look * 0.004 * f;
        vec2 id = floor(g / z);
        float h = hash21(id + 57.0 * f);
        if (h < 0.5) {
            vec2 o = (id + 0.5 + 0.32 * vec2(sin(t * 0.7 + h * 40.0), hash21(id + 2.0) * 2.0 - 1.0)) * z;
            float d = length(g - o) * unit;
            c += vec3(0.85, 0.94, 1.0) * exp(-d * d / (1.2 + 5.0 * f * h)) * (0.20 + 0.18 * f);
        }
    }

    // The edges fall back; a wrong word reddens them.
    float vig = smoothstep(0.55, 1.15, length((qt_TexCoord0 - 0.5) * vec2(1.35, 1.25)));
    c *= 1.0 - 0.45 * vig;
    c += vec3(0.55, 0.06, 0.10) * vig * bad * 0.8;
    c += (hash21(px + fract(t)) - 0.5) / 255.0;
    fragColor = vec4(c, 1.0) * qt_Opacity;
}
