#version 440
#extension GL_GOOGLE_include_directive : require
// How the Ryoku edition's lock screen ends: a katana comes out, cuts the
// picture four times, and once it is put away the pieces slip along their
// cuts and fall. The picture is `source`; under it is the desktop. Output is
// premultiplied.

layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    vec2 size;
    vec2 hit;       // px, the clock's middle
    float unit;
    float at;       // seconds
    vec4 accent;
    vec4 gold;
};
layout(binding = 1) uniform sampler2D source;

#include "engrave.glsl"

const float FALL = 1.42;

vec2 dirOf(int n) { return n == 0 ? vec2(0.940, -0.342) : n == 1 ? vec2(0.899, 0.438) : n == 2 ? vec2(-0.259, 0.966) : vec2(0.616, 0.788); }
float offOf(int n) { return n == 0 ? 0.035 : n == 1 ? 0.060 : n == 2 ? -0.200 : -0.225; }
float timeOf(int n) { return n == 0 ? 0.62 : n == 1 ? 0.80 : n == 2 ? 0.96 : 1.12; }
float lineAt(vec2 q, int n) { vec2 d = dirOf(n); return dot(q, vec2(-d.y, d.x)) - offOf(n); }
vec2 rot(vec2 p, float a) { float c = cos(a), s = sin(a); return vec2(c * p.x - s * p.y, s * p.x + c * p.y); }

// The sword along x: butt at 0, point at 1, edge down. Premultiplied.
vec4 katana(vec2 p, float px, float gleam) {
    float bend = 0.055 * (p.x - 0.30) * (p.x - 0.30);
    vec2 l = vec2(p.x, p.y + bend * 1.4);
    vec4 o = vec4(0.0);
    // Blade: straight back, edge that rises to the point.
    if (l.x > 0.27 && l.x < 1.002) {
        float tip = smoothstep(0.945, 1.0, l.x);
        float back = -0.0125, edge = mix(0.0135, -0.0125, tip * tip);
        float in_ = min(l.y - back, edge - l.y) / px;
        float h = (l.y - back) / 0.026;
        float hamon = 0.60 + 0.055 * sin(l.x * 120.0) + 0.045 * sin(l.x * 47.0 + 1.0);
        vec3 steel = mix(vec3(0.30, 0.31, 0.34), vec3(0.70, 0.72, 0.76), smoothstep(0.0, 0.5, h));
        steel = mix(steel, vec3(0.97, 0.98, 1.0), smoothstep(hamon - 0.05, hamon + 0.05, h));
        steel = mix(steel, vec3(0.16, 0.16, 0.18), smoothstep(0.05, 0.0, abs(h - 0.24)) * 0.7);
        steel += vec3(1.0) * exp(-pow((l.x - gleam) * 16.0, 2.0)) * 0.9;
        float a = clamp(in_ + 0.5, 0.0, 1.0);
        o = vec4(min(steel, vec3(1.0)), 1.0) * a;
    }
    // Collar, guard.
    float col = max(abs(l.x - 0.262) - 0.012, abs(l.y) - 0.0155) / px;
    o = mix(o, vec4(gold.rgb * 0.95, 1.0), clamp(0.5 - col, 0.0, 1.0));
    float grd = (length(vec2((l.x - 0.243) * 4.6, l.y)) - 0.040) / px * 0.45;
    o = mix(o, vec4(mix(vec3(0.10, 0.09, 0.09), gold.rgb, step(0.0, grd + 1.5)), 1.0), clamp(0.5 - grd, 0.0, 1.0));
    // Grip: red ray skin under a black wrap, in diamonds.
    float grip = max(abs(l.x - 0.118) - 0.112, abs(l.y) - 0.0155 + 0.002 * cos((l.x - 0.118) * 22.0)) / px;
    float dia = abs(fract(l.x * 34.0) - 0.5) * 2.0 + abs(l.y) / 0.0155;
    vec3 wrap = mix(accent.rgb * 0.95, vec3(0.055, 0.05, 0.05), smoothstep(0.62, 0.74, dia));
    o = mix(o, vec4(wrap, 1.0), clamp(0.5 - grip, 0.0, 1.0));
    float cap = (length(vec2((l.x - 0.006) * 1.5, l.y)) - 0.0175) / px;
    o = mix(o, vec4(gold.rgb * 0.8, 1.0), clamp(0.5 - cap, 0.0, 1.0));
    return o;
}

void main() {
    vec2 q = (qt_TexCoord0 * size - hit) / unit;
    float side = 0.5 * size.x / unit, head = -hit.y / unit, foot = (size.y - hit.y) / unit;
    float px = 1.0 / unit;
    vec4 o = vec4(0.0);

    // ── The pieces: every side of every cut; each knows where it is by now
    float fall = max(0.0, at - FALL);
    for (int m = 0; m < 16; m++) {
        vec4 sgn = vec4(mod(float(m), 2.0), mod(floor(float(m) / 2.0), 2.0), mod(floor(float(m) / 4.0), 2.0), mod(floor(float(m) / 8.0), 2.0)) * 2.0 - 1.0;
        vec2 d = vec2(0.0), mid = vec2(0.0);
        bool here = true;
        for (int n = 0; n < 4; n++) {
            float g = n == 0 ? sgn.x : n == 1 ? sgn.y : n == 2 ? sgn.z : sgn.w;
            vec2 v = dirOf(n), nn = vec2(-v.y, v.x);
            float since = at - timeOf(n) - 0.05;
            // Not cut yet: only the piece's one half stands for both.
            if (since <= 0.0 && g < 0.0)
                here = false;
            float open = smoothstep(0.0, 0.16, since);
            d += (nn * 0.0030 + v * 0.0065) * g * open;
            mid += nn * g * 0.19;
        }
        if (!here)
            continue;
        float rnd = eHash(vec2(float(m), 3.0)), rnd2 = eHash(vec2(float(m), 11.0));
        // The lower ones go first.
        float a = max(0.0, fall - 0.10 * rnd - 0.20 * clamp(0.5 - mid.y, 0.0, 1.0));
        float ease = a * a * (3.0 - 2.0 * min(a, 1.0));
        d += vec2(mid.x * 0.42 * ease + (rnd2 - 0.5) * 0.10 * ease, 1.75 * a * a);
        float turn_ = (rnd - 0.5 + mid.x * 0.8) * 0.75 * ease;
        vec2 p = rot(q - mid - d, -turn_) + mid;
        // Nothing of the desktop shows at the screen's edge before they fall.
        float past = 0.05 * step(ease, 0.0);
        if (abs(p.x) > side + past || p.y < head - past || p.y > foot + past)
            continue;
        float rim = 1e3, heat = 0.0;
        for (int n = 0; n < 4; n++) {
            float g = n == 0 ? sgn.x : n == 1 ? sgn.y : n == 2 ? sgn.z : sgn.w;
            float since = at - timeOf(n) - 0.05;
            if (since <= 0.0)
                continue;
            float l = lineAt(p, n) * g * unit;
            rim = min(rim, l);
            heat += exp(-max(l, 0.0) * 0.22) * exp(-since * 2.6);
        }
        float in_ = clamp(rim + 0.5, 0.0, 1.0);
        if (in_ <= 0.0)
            continue;
        vec3 c = texture(source, (p * unit + hit) / size).rgb;
        c = c * (1.0 - 0.25 * min(ease, 1.0)) + mix(accent.rgb, vec3(1.0, 0.9, 0.8), 0.45) * heat * 0.85;
        c = mix(c, gold.rgb, exp(-rim * 0.8) * 0.55);
        float gone = smoothstep(0.62, 1.0, fall);
        vec4 piece = vec4(c, 1.0) * in_ * (1.0 - gone);
        o = piece + o * (1.0 - piece.a);
    }

    // ── The light of each cut
    for (int n = 0; n < 4; n++) {
        float since = at - timeOf(n);
        if (since <= 0.0 || since > 0.5)
            continue;
        vec2 v = dirOf(n);
        float along = dot(q, v) * (n == 1 || n == 3 ? -1.0 : 1.0);
        float reach = mix(-side * 1.15, side * 1.15, smoothstep(0.0, 0.13, since));
        float body = smoothstep(reach + 0.02, reach - 0.05, along);
        float wide = (0.0065 * (1.0 - smoothstep(0.05, 0.42, since))) * (1.0 - 0.7 * pow(abs(along) / (side * 1.2), 2.0));
        float d = abs(lineAt(q, n));
        float hot = clamp((wide - d) * unit + 0.5, 0.0, 1.0) * body;
        float halo = exp(-d * 60.0) * body * exp(-since * 9.0) * 0.55;
        o = mix(o, vec4(1.0, 0.97, 0.92, 1.0), hot);
        o += vec4(accent.rgb, 0.4) * halo;
    }

    // ── The sword: drawn out in the middle, then at the head of each cut
    float shown = smoothstep(0.0, 0.10, at) * (1.0 - smoothstep(0.56, 0.62, at));
    if (shown > 0.0) {
        float out_ = 1.0 - pow(1.0 - clamp(at / 0.42, 0.0, 1.0), 3.0);
        float len = 1.05;
        vec2 p = rot(q - vec2(0.0, 0.045), 0.30) / len + vec2(0.5 + (1.0 - out_) * 0.42, 0.0);
        // A dark stroke of ink behind it, so that it reads on anything.
        float ink = exp(-pow(p.y * 11.0, 2.0)) * smoothstep(-0.25, 0.15, p.x) * smoothstep(1.25, 0.85, p.x);
        o = mix(o, vec4(0.0, 0.0, 0.0, 1.0), ink * 0.72 * shown);
        vec4 k = katana(p, px / len, mix(0.2, 1.3, smoothstep(0.14, 0.52, at)));
        // Out of its sheath: the light uncovers it from the guard on.
        float bare = smoothstep(0.0, 0.04, mix(0.20, 1.10, smoothstep(0.02, 0.34, at)) - p.x);
        k *= shown * bare;
        o = k + o * (1.0 - k.a);
    }
    for (int n = 0; n < 4; n++) {
        float since = at - timeOf(n) + 0.02;
        if (since <= 0.0 || since > 0.17)
            continue;
        float way = n == 1 || n == 3 ? -1.0 : 1.0;
        vec2 v = dirOf(n) * way, base = vec2(-dirOf(n).y, dirOf(n).x) * offOf(n);
        float go = mix(-side * 1.1, side * 1.1, smoothstep(0.0, 0.15, since));
        vec2 head_ = base + v * go;
        // Three ghosts behind make its speed.
        for (int j = 2; j >= 0; j--) {
            vec2 tipAt = head_ - v * 0.10 * float(j);
            float turn_ = atan(v.y, v.x) - 0.95 * way;
            vec2 p = rot(q - tipAt, -turn_) / 0.95 + vec2(0.96, 0.0);
            vec4 k = katana(vec2(p.x, p.y * way), px / 0.95, 0.8) * (j == 0 ? 1.0 : 0.30 / float(j));
            o = k + o * (1.0 - k.a);
        }
    }
    fragColor = min(o, vec4(1.0)) * qt_Opacity;
}
