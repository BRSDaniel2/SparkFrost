#version 440
#extension GL_GOOGLE_include_directive : require
// Your name in the Ryoku edition, after the lock screen has fallen: a stroke
// of ink, the engraved sun cut in two, and the name cut with it, whose halves
// slide home and are joined with gold; then the seal comes down. In `words`
// red is the name, green the seal's sign. Everything in px of a 1080 screen,
// from the middle. Output is premultiplied.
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
    vec2 word;      // what `words` measures: the name, then a square for the seal
    float px;       // one screen px
    float at;       // seconds since it came
    float gone;     // 0 .. 1 as it goes
    float fit;      // how much the words were made smaller
    vec4 accent;
    vec4 gold;
    vec4 shift;     // shift.glsl
};
#include "shift.glsl"
layout(binding = 1) uniform sampler2D words;

#include "engrave.glsl"
#include "flora.glsl"

const float SEAL = 96.0;    // side of the seal's square in the words
const float CUT = -0.115;   // how the cut lies

float fbm(vec2 p) { return 0.55 * eNoise(p) + 0.28 * eNoise(p * 2.1 + 7.0) + 0.17 * eNoise(p * 4.3 + 3.0); }
float ease(float a, float b, float x) { x = clamp((x - a) / (b - a), 0.0, 1.0); return 1.0 - qu(1.0 - x); }
float cov(float d) { return clamp(0.5 - d / px, 0.0, 1.0); }
vec4 raw(vec2 p) {
    vec2 uv = p / word + 0.5;
    return uv.x < 0.0 || uv.x > 1.0 || uv.y < 0.0 || uv.y > 1.0 ? vec4(0.0) : texture(words, uv);
}
// The words lie so that the name alone is in the middle.
float text(vec2 p) { return raw(p - vec2(SEAL * 0.5 * fit, -4.0)).r; }
vec3 leafGold(vec2 p, float l) {
    float f = fbm(p * 0.11), g = eNoise(p * 0.9);
    vec3 c = mix(vec3(0.50, 0.30, 0.09), vec3(1.0, 0.83, 0.47), clamp(0.25 + 0.85 * l + 0.55 * (f - 0.5), 0.0, 1.0));
    return c + vec3(1.0, 0.92, 0.70) * smoothstep(0.80, 0.98, g) * 0.35;
}

void main() {
    vec2 p = (qt_TexCoord0 - 0.5) * size;
    float half_ = (word.x - SEAL * fit) * 0.5;
    vec4 o = vec4(0.0);
    vec2 dir = vec2(cos(CUT), sin(CUT)), nn = vec2(-dir.y, dir.x);
    float side = dot(p, nn), along = dot(p, dir), way = side < 0.0 ? -1.0 : 1.0;
    float home = ease(0.12, 1.00, at), part = gone * gone;

    // ── The sun, cut aslant; its halves slide home
    {
        const vec2 d2 = vec2(0.9553, -0.2955);
        vec2 n2 = vec2(-d2.y, d2.x);
        float s2 = dot(p, n2), w2 = s2 < 0.0 ? -1.0 : 1.0;
        vec2 q = p - w2 * (d2 * (6.0 + 88.0 * (1.0 - home) + 70.0 * part) + n2 * 1.6);
        float R = 138.0, L = length(q), in_ = ease(0.0, 0.45, at);
        // Engraved: lines that swell from the top to the foot, and grain.
        float shade = clamp(0.62 - q.y / R * 0.42, 0.10, 1.0);
        float lines = burin((q.y + 3.0 * sin(q.x * 0.022 + at * 0.6) + 3.0 * eNoise(q * 0.03)) / px, 5.2 / px, clamp(1.02 - shade * 0.55 - 0.16 * fbm(q * 0.05), 0.0, 1.0));
        vec3 c = accent.rgb * mix(0.50, 1.0, lines) * (0.86 + 0.24 * fbm(q * vec2(0.02, 0.08)));
        c = mix(c, accent.rgb * 1.12 + 0.05, exp(-abs(L - R + 2.0) * 0.45) * 0.7);
        // Clouds of gold drift across it.
        float cl = fbm(vec2(q.x * 0.0065 - at * 0.10, q.y * 0.105 + 3.0));
        c = mix(c, leafGold(q, 0.6), smoothstep(0.60, 0.72, cl) * burin(q.y / px, 4.0 / px, 0.62) * 0.62);
        float k = cov(L - R) * cov(-(s2 * w2) + 1.6);
        o = over(o, c, k * in_);
        o += vec4(accent.rgb, 0.2) * exp(-max(0.0, L - R) * 0.055) * (1.0 - cov(L - R)) * 0.34 * in_;
        // Rays, cut fine, breathing.
        float a = atan(q.y, q.x) / 6.28318 * 72.0, id = floor(a);
        float len = 12.0 + 26.0 * eNoise(vec2(id * 0.9, at * 0.9));
        float ray = cov((abs(fract(a) - 0.5) * 6.28318 / 72.0 * L) - 0.8) * smoothstep(R + 7.0, R + 9.0, L) * smoothstep(R + 9.0 + len, R + 6.0, L);
        o += vec4(accent.rgb, 0.7) * ray * in_ * 0.85;
    }

    // ── One stroke of a wide brush, wet where it began, dry at its end
    {
        float reach = half_ + 215.0;
        float u = (p.x + reach) / (2.0 * reach), run = ease(0.04, 0.72, at) * 1.12;
        float y = p.y - 4.0 - 9.0 * sin(u * 4.4 + 0.6) + 7.0 * (fbm(vec2(p.x * 0.012, 2.0)) - 0.5);
        float wide = 64.0 * (0.80 + 0.26 * sin(u * 2.6 + 0.35)) + 9.0 * (eNoise(vec2(p.x * 0.05, way)) - 0.5);
        float hair = 0.6 * eNoise(vec2(p.x * 0.0085 + 3.0, y * 0.62)) + 0.4 * eNoise(vec2(p.x * 0.021, y * 1.7));
        float dry = smoothstep(0.52, 1.02, u) * 0.80 + smoothstep(0.55, 1.0, abs(y) / wide) * 0.42 + smoothstep(0.06, 0.0, u) * 0.5;
        float ends = smoothstep(run, run - 0.05, u + 0.05 * hair) * smoothstep(-0.005, 0.03, u - 0.03 * hair) * smoothstep(1.0, 0.93, u + 0.08 * (hair - 0.5));
        float ink = smoothstep(dry - 0.10, dry + 0.12, hair + 0.10) * smoothstep(wide, wide - 5.0, abs(y) + 5.0 * (hair - 0.5)) * ends;
        // Drops thrown off it.
        for (int n = 0; n < 14; n++) {
            float f = float(n), h = eHash(vec2(f, 1.0)), h2 = eHash(vec2(f, 4.0)), h3 = eHash(vec2(f, 7.0));
            vec2 c = vec2((h * 2.0 - 1.0) * reach * 0.96, (h2 < 0.5 ? -1.0 : 1.0) * (56.0 + 62.0 * h3 * h3));
            vec2 l = p - c;
            l.y += 0.25 * l.x;
            float d = length(l * vec2(0.62, 1.0)) - (1.2 + 4.8 * h3 * h2) + 1.1 * (eNoise(p * 0.5) - 0.5);
            ink = max(ink, cov(d) * step(h, run - 0.06));
        }
        vec3 c = vec3(0.036, 0.028, 0.026) + 0.050 * hair * vec3(1.0, 0.92, 0.88) * smoothstep(0.2, 0.9, abs(y) / wide);
        o = over(o, c, ink * 0.955 * (1.0 - smoothstep(0.30, 1.0, gone + 0.35 * (hair - 0.5))));
        // Leaf gold strewn on the wet ink.
        vec2 g = (p + vec2(0.0, 3.0)) / 15.0, gi = floor(g);
        float h = eHash(gi + 2.0), h2 = eHash(gi + 11.0);
        vec2 l = turn((fract(g) - 0.3 - 0.4 * vec2(h2, eHash(gi + 5.0))) * 15.0, h * 6.28);
        float fl = max(abs(l.x) * (0.6 + h2), abs(l.y)) - 2.6 * h2 * h2 - 0.3;
        float strewn = step(0.80 - 0.24 * exp(-sq((abs(p.x) - half_ - 70.0) / 75.0)), h);
        float glint = 0.55 + 0.45 * sin(at * (1.4 + 3.0 * h2) + h * 50.0);
        o = over(o, leafGold(p, glint), cov(fl) * strewn * min(1.0, ink * 1.2) * smoothstep(0.35 + 0.5 * h2, 0.55 + 0.5 * h2, at) * (1.0 - gone));
    }

    // ── The name
    if (abs(p.x) < half_ + 150.0 && abs(p.y) < word.y * 0.5 + 40.0) {
        vec2 q = p - way * dir * (120.0 * (1.0 - home) + 120.0 * part) - way * nn * (7.0 * (1.0 - home) + 5.0 * part);
        // Each half stays its own side of the cut.
        float mine = clamp(side * way / px + 0.5, 0.0, 1.0);
        float body = text(q);
        vec2 slope = vec2(0.0);
        float deepIn = 0.0, shadow = 0.0;
        for (int n = 0; n < 10; n++) {
            float a = float(n) * 0.62832;
            vec2 v = vec2(cos(a), sin(a));
            float s = text(q + v * 2.0), f = text(q + v * 4.6);
            slope += v * (s + f);
            deepIn += (s + f) * 0.05;
            shadow += text(q + v * 7.0 - vec2(3.0, 6.0)) * 0.1;
        }
        slope /= 7.0;
        float in_ = smoothstep(0.08, 0.40, at) * (1.0 - smoothstep(0.35, 0.95, gone));
        o = mix(o, vec4(0.0, 0.0, 0.0, 1.0), shadow * 0.70 * in_);
        // Paper-white from a full brush: hairs in it, thicker ink at the rim.
        float hair = 0.6 * eNoise(vec2(q.x * 0.045 + q.y * 0.012, q.y * 0.75 - q.x * 0.10)) + 0.4 * eNoise(vec2(q.x * 0.11, q.y * 1.7 - q.x * 0.22));
        vec3 c = mix(vec3(0.99, 0.955, 0.885), vec3(0.80, 0.735, 0.635), smoothstep(0.45, 0.80, hair) * 0.75);
        c *= 0.93 + 0.14 * fbm(q * 0.07);
        float l = dot(normalize(vec3(-slope * 1.4, 0.8)), normalize(vec3(-0.4, -0.75, 0.6)));
        c *= 0.70 + 0.42 * l;
        // Dipped in gold at the foot.
        float foot = smoothstep(word.y * 0.045, word.y * 0.27, q.y + 13.0 * (fbm(q * vec2(0.05, 0.02)) - 0.5) * 2.0);
        c = mix(c, leafGold(q, l * 0.95 - 0.15), foot * 0.92);
        c = mix(c, leafGold(q, 0.95 * l), smoothstep(0.80, 0.55, deepIn) * 0.75);
        // A gleam over it.
        float w = mix(-half_ - 80.0, half_ + 80.0, (at - 1.55) / 0.75);
        c += vec3(1.0, 0.93, 0.80) * exp(-sq((q.x + q.y * 0.5 - w) / 15.0)) * 0.55;
        // Worn through where the brush ran dry.
        float worn = smoothstep(0.865, 0.90, hair + 0.05 * (1.0 - foot));
        o = over(o, min(c, vec3(1.0)), body * mine * in_ * (1.0 - 0.75 * worn));

        // Where it was cut: white heat as the halves meet, then gold in it.
        float meet = at - 0.62, wob = side + 1.1 * (eNoise(vec2(along * 0.09, 1.0)) - 0.5);
        float run = mix(-half_ - 120.0, half_ + 120.0, clamp(meet / 0.42, 0.0, 1.0));
        float drawn = smoothstep(run + 1.0, run - 30.0, along) * step(0.0, meet) * (1.0 - smoothstep(0.0, 0.25, gone));
        float join = max(text(p + nn * 2.0), text(p - nn * 2.0));
        o = over(o, leafGold(p, 0.75 + 0.35 * sin(along * 0.05 - at * 2.5)) * 1.08, cov(abs(wob) - 1.55) * drawn * join);
        float hot = exp(-max(0.0, meet - 0.10) * 3.6) * drawn * exp(-qu(along / (half_ + 90.0)));
        o += vec4(1.0, 0.90, 0.72, 0.8) * exp(-abs(side) * 1.3) * hot + vec4(accent.rgb, 0.3) * exp(-abs(side) * 0.16) * hot * 0.8;
        o += vec4(1.0, 0.93, 0.80, 0.9) * exp(-length((p - dir * run) * vec2(0.35, 1.0)) * 0.22) * step(0.0, meet) * (1.0 - smoothstep(0.38, 0.52, meet));
    }

    // ── The seal, brought down on the paper
    {
        float t = at - 1.12, down = clamp(t / 0.16, 0.0, 1.0);
        float big = 1.0 + 0.9 * sq(1.0 - down) + 0.05 * exp(-max(0.0, t - 0.16) * 14.0) * sin(max(0.0, t - 0.16) * 40.0);
        vec2 c = vec2(half_ + 44.0 * fit + 6.0, 24.0);
        vec2 q = turn((p - c) / big, 0.055);
        float R = 27.0 * max(0.75, fit);
        vec2 b = abs(q) - R + 4.0;
        float d = length(max(b, vec2(0.0))) + min(max(b.x, b.y), 0.0) - 4.0 + 2.2 * (fbm(q * 0.19) - 0.5) + 0.9 * (eNoise(q * 0.8) - 0.5);
        float sign_ = raw(vec2(word.x * 0.5 - SEAL * 0.5 * fit, 0.0) + q * (SEAL * fit / (2.0 * R)) * 0.86).g;
        float rim = cov(abs(d + 4.2) - 0.75);
        float blot = 0.80 + 0.26 * fbm(q * 0.12);
        float bare = smoothstep(0.76, 0.84, eNoise(q * 0.62) * 0.6 + eNoise(q * 0.21) * 0.4);
        vec3 red = mix(accent.rgb, vec3(0.80, 0.10, 0.07), 0.35) * blot;
        red = mix(red, vec3(0.98, 0.93, 0.85), max(sign_, rim * 0.85));
        float k = cov(d) * smoothstep(0.0, 0.10, t) * (1.0 - bare * 0.8) * (1.0 - smoothstep(0.1, 0.6, gone));
        o = over(o, red, k);
        float ring = t > 0.16 ? exp(-(t - 0.16) * 6.0) : 0.0;
        o += vec4(accent.rgb, 0.3) * exp(-abs(max(b.x, b.y) - (t - 0.16) * 130.0) * 0.30) * ring * 0.55;
    }

    // ── Leaves that came down with the pieces
    for (int n = 0; n < 9; n++) {
        float f = float(n), h = eHash(vec2(f, 21.0)), h2 = eHash(vec2(f, 25.0)), h3 = eHash(vec2(f, 29.0));
        float a = at * (0.8 + 0.4 * h) + gone * 0.8;
        vec2 c = vec2((h * 2.0 - 1.0) * (half_ + 230.0) + 34.0 * sin(a * (1.6 + h2) + f), mix(-230.0, 40.0, h3) + a * (46.0 + 26.0 * h2));
        float R = 6.0 + 9.0 * h2;
        vec2 l = p - c;
        if (dot(l, l) > R * R * 2.2)
            continue;
        l = turn(l, a * (1.4 + 2.0 * h) * (h2 > 0.5 ? 1.0 : -1.0) + f);
        l.x /= 0.32 + 0.68 * abs(cos(a * (1.8 + h3) + f));
        vec3 k = mix(mix(accent.rgb, vec3(0.95, 0.36, 0.12), h), vec3(0.98, 0.72, 0.30), step(0.7, h3)) * (1.0 - 0.40 * veins(l)) * (0.82 + 0.3 * eNoise(l * 0.5));
        o = over(o, k, cov(acer(l, R)) * smoothstep(0.0, 0.4, at) * smoothstep(size.y * 0.5, size.y * 0.5 - 50.0, abs(p.y)));
    }
    fragColor = clamp(o, 0.0, 1.0) * (1.0 - smoothstep(0.55, 1.0, gone)) * qt_Opacity;
    fragColor.rgb = shifted(fragColor.rgb, shift);
}
