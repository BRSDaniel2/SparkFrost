#version 440
// SparkFrost: the life between the bar's islands, drawn on the GPU.
// kind: 0 stardust, 1 constellation, 2 rings, 3 rays, 4 crystals, 5 spectrum.
// Everything is a pure function of time, the sound and a per-gap seed, so
// nothing is kept between frames and no script runs per frame.

layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    float time;     // seconds, from a render-thread animator
    vec2 size;      // px
    float kind;
    float idle;     // 0..1: how alive it is at rest
    float energy;   // 0..1: smoothed loudness
    float pulse;    // 0..1: flash after a beat
    float seed;     // differs per gap
    vec4 accent;    // premultiplied
    vec4 warm;      // premultiplied
    vec4 bandsA;    // sixteen bands, 0..1
    vec4 bandsB;
    vec4 bandsC;
    vec4 bandsD;
};

const vec4 ICE = vec4(0.92, 0.96, 1.0, 1.0);

float hash11(float p) {
    p = fract(p * 0.1031);
    p *= p + 33.33;
    p *= p + p;
    return fract(p);
}

float hash21(vec2 p) {
    vec3 p3 = fract(vec3(p.xyx) * 0.1031);
    p3 += dot(p3, p3.yzx + 33.33);
    return fract((p3.x + p3.y) * p3.z);
}

float bandAt(float i) {
    vec4 v = i < 3.5 ? bandsA : (i < 7.5 ? bandsB : (i < 11.5 ? bandsC : bandsD));
    float j = mod(i, 4.0);
    return j < 0.5 ? v.x : (j < 1.5 ? v.y : (j < 2.5 ? v.z : v.w));
}

// The sound at a point along the gap (0..1), between neighbouring bands.
float band(float u) {
    float f = clamp(u, 0.0, 1.0) * 15.0;
    float i = floor(f);
    return mix(bandAt(i), bandAt(min(i + 1.0, 15.0)), f - i);
}

// A four-point star: sqrt|x| + sqrt|y| < sqrt r, the shape four quadratic
// curves make when they meet at the centre.
float star4(vec2 d, float r) {
    vec2 q = sqrt(abs(d) / max(r, 0.001));
    return clamp((1.0 - q.x - q.y) * (1.0 + r * 0.35), 0.0, 1.0);
}

// Light around a bright point: a soft halo and thin cross-shaped spikes.
float glint(vec2 d, float r) {
    float halo = exp(-dot(d, d) / (r * r * 0.5)) * 0.5;
    float spikes = exp(-abs(d.y) * 1.3) * exp(-abs(d.x) / (r * 1.6))
                 + exp(-abs(d.x) * 1.3) * exp(-abs(d.y) / (r * 1.6));
    return halo + spikes * 0.25;
}

// Fine dust drifting along the line, two layers at different speeds.
vec4 dust(vec2 p, float e) {
    vec4 col = vec4(0.0);
    for (int layer = 0; layer < 2; layer++) {
        float L = float(layer);
        float cw = 16.0 + 10.0 * L;
        float v = 5.0 + 9.0 * L;
        float c = floor((p.x + time * v) / cw);
        for (int k = -1; k <= 1; k++) {
            float cell = c + float(k);
            float h1 = hash21(vec2(cell, seed + L * 17.0));
            float h2 = hash21(vec2(cell + 3.1, seed + L * 29.0));
            float h3 = hash21(vec2(cell + 7.7, seed + L * 41.0));
            if (h3 > 0.35 + 0.55 * idle + 0.4 * e)
                continue;
            vec2 c0 = vec2((cell + h1) * cw - time * v, mix(0.18, 0.82, h2) * size.y);
            float s = mix(0.4, 1.3, h3) * (0.8 + 0.8 * e);
            float tw = 0.5 + 0.5 * sin(time * (1.4 + 1.6 * h1) + h2 * 6.2832);
            float a = min(0.85, (0.10 + 0.40 * tw) * (0.45 + e)) * (0.6 + 0.4 * L);
            col += ICE * clamp(s + 0.6 - length(p - c0), 0.0, 1.0) * a;
        }
    }
    return col;
}

// One star per cell, living for one slot of its own clock. Louder music
// lights more of them; between songs a few still come and go.
float starAt(float cell, float e, out vec2 pos, out float r) {
    float cw = 46.0;
    float h1 = hash21(vec2(cell, seed));
    float h2 = hash21(vec2(cell + 1.7, seed + 3.0));
    float h3 = hash21(vec2(cell + 5.3, seed + 7.0));
    float t = time / (1.4 + 1.8 * h1) + h2;
    float slot = floor(t);
    float u = fract(t);
    float pick = hash21(vec2(cell * 1.37 + slot, seed + 11.0));
    float want = 0.10 + 0.30 * idle + 0.55 * e + 0.3 * pulse;
    float on = smoothstep(pick - 0.06, pick + 0.06, want);
    float life = u < 0.12 ? u / 0.12 : (1.0 - u) / 0.88;
    float jx = hash21(vec2(cell + slot * 0.7, seed + 13.0));
    float jy = hash21(vec2(cell + slot * 1.3, seed + 17.0));
    pos = vec2((cell + 0.2 + 0.6 * jx) * cw, size.y * (0.5 + (jy - 0.5) * 0.64) - u * 4.0);
    r = mix(3.0, 6.0, h3) * (0.85 + 0.35 * e + 0.5 * pulse);
    return on * life;
}

vec4 stars(vec2 p, float e, bool linked) {
    float c = floor(p.x / 46.0);
    vec4 col = vec4(0.0);
    vec2 prevPos = vec2(0.0);
    float prevB = 0.0;
    for (int k = -1; k <= 1; k++) {
        vec2 pos;
        float r;
        float b = starAt(c + float(k), e, pos, r);
        if (b > 0.001) {
            vec2 d = p - pos;
            col += vec4(1.0) * star4(d, r * (0.5 + 0.6 * b)) * b;
            col += accent * glint(d, r) * b;
        }
        if (linked && k > -1 && b > 0.05 && prevB > 0.05) {
            vec2 pa = p - prevPos;
            vec2 ba = pos - prevPos;
            float hh = clamp(dot(pa, ba) / dot(ba, ba), 0.0, 1.0);
            float dist = length(pa - ba * hh);
            col += accent * clamp(0.9 - dist, 0.0, 1.0) * min(b, prevB) * 0.6;
        }
        prevPos = pos;
        prevB = b;
    }
    return col;
}

// Rings that open from the line, like ripples on ice.
vec4 rings(vec2 p, float e) {
    vec4 col = vec4(0.0);
    for (int l = 0; l < 3; l++) {
        float L = float(l);
        float t = time / (1.6 + 0.5 * L) + hash11(seed + L * 3.7);
        float slot = floor(t);
        float u = fract(t);
        float pick = hash21(vec2(slot, seed + L * 5.0));
        float want = 0.25 + 0.4 * idle + 0.6 * e + 0.3 * pulse;
        float on = smoothstep(pick - 0.06, pick + 0.06, want);
        vec2 c0 = vec2(mix(0.2, 0.8, hash21(vec2(slot + 0.5, seed + L))) * size.x, size.y * 0.5);
        float grow = mix(22.0, 38.0, hash21(vec2(slot, seed + L + 9.0))) * (1.0 + 0.4 * pulse);
        float d = abs(length(p - c0) - (2.0 + u * grow));
        col += accent * exp(-d * d / 0.7) * (1.0 - u) * 0.9 * on;
    }
    return col;
}

// Streaks of light crossing the gap; some of them warm.
vec4 rays(vec2 p, float e) {
    vec4 col = vec4(0.0);
    for (int l = 0; l < 5; l++) {
        float L = float(l);
        float h1 = hash11(seed + L * 1.91);
        float h2 = hash11(seed + L * 4.37);
        float h3 = hash11(seed + L * 7.13);
        float y = size.y * (0.5 + (h1 - 0.5) * 0.5);
        float len = mix(30.0, 70.0, h3) * (0.8 + 0.8 * e);
        float span = size.x + len + 80.0;
        float head = fract(time * mix(160.0, 320.0, h2) / span + h1 * 7.0) * span - 40.0;
        float along = (p.x - (head - len)) / len;
        if (along < 0.0 || along > 1.0)
            continue;
        float dy = p.y - y;
        float strength = (0.35 + 0.65 * e + 0.3 * pulse) * (0.4 + 0.6 * idle);
        vec4 c = h3 < 0.35 ? warm : accent;
        col += c * along * along * exp(-dy * dy / 0.9) * strength;
        col += c * along * exp(-dy * dy / 9.0) * 0.12 * strength;
    }
    return col;
}

// Ice shards growing out of the line and melting away.
vec4 crystals(vec2 p, float e) {
    float c = floor(p.x / 30.0);
    vec4 col = vec4(0.0);
    for (int k = -1; k <= 1; k++) {
        float cell = c + float(k);
        float t = time / (1.1 + 1.2 * hash21(vec2(cell, seed + 21.0))) + hash21(vec2(cell, seed + 23.0));
        float slot = floor(t);
        float u = fract(t);
        float pick = hash21(vec2(cell + slot * 3.1, seed + 25.0));
        float want = 0.15 + 0.35 * idle + 0.55 * e + 0.3 * pulse;
        float on = smoothstep(pick - 0.06, pick + 0.06, want);
        if (on < 0.001)
            continue;
        float hgt = mix(10.0, size.y * 0.85, hash21(vec2(cell + slot, seed + 27.0))) * (0.6 + 0.4 * e + 0.3 * pulse);
        float hh = max(hgt * min(1.0, u * 5.0), 0.5);
        float wid = mix(3.0, 7.0, hash21(vec2(cell + slot, seed + 29.0)));
        vec2 d = abs(p - vec2((cell + 0.5) * 30.0, size.y * 0.5));
        float q = d.x / (wid * 0.5) + d.y / (hh * 0.5);
        float life = (1.0 - u) * on;
        float fill = clamp((1.0 - q) * 3.0, 0.0, 1.0) * life * 0.75;
        float halo = exp(-max(q - 1.0, 0.0) * 3.0) * life * 0.25;
        col += accent * (fill + halo * (1.0 - fill));
        col += vec4(1.0) * clamp(1.0 - d.x * 1.5, 0.0, 1.0) * step(q, 1.0) * life * 0.35;
    }
    return col;
}

// Plain bars, for those who want the numbers.
vec4 spectrum(vec2 p) {
    float n = 24.0;
    float bw = size.x / n;
    float i = floor(p.x / bw);
    float v = max(band((i + 0.5) / n), (0.08 + 0.06 * sin(time * 1.4 + i * 0.7)) * idle);
    float hh = 2.0 + v * size.y * 0.8;
    float dx = abs(p.x - (i + 0.5) * bw) - max(0.5, bw * 0.15);
    float dy = abs(p.y - size.y * 0.5) - hh * 0.5;
    float cov = clamp(0.5 - max(dx, dy), 0.0, 1.0);
    vec4 c = abs(mod(i, 6.0) - 3.0) < 0.5 ? accent : ICE * 0.55;
    return c * cov;
}

void main() {
    vec2 p = qt_TexCoord0 * size;
    float e = energy;
    vec4 col = vec4(0.0);
    if (kind < 4.5)
        col += dust(p, e);
    if (kind < 0.5)
        col += stars(p, e, false);
    else if (kind < 1.5)
        col += stars(p, e, true);
    else if (kind < 2.5)
        col += rings(p, e);
    else if (kind < 3.5)
        col += rays(p, e);
    else if (kind < 4.5)
        col += crystals(p, e);
    else
        col += spectrum(p);
    // Melt into the islands at both ends.
    col *= smoothstep(0.0, 18.0, p.x) * smoothstep(0.0, 18.0, size.x - p.x);
    fragColor = clamp(col, 0.0, 1.0) * qt_Opacity;
}
