#version 440
#extension GL_GOOGLE_include_directive : require
// The sun behind the picked program in the launcher: it comes up in the
// middle over a sea cut in lines, its bars drifting down it, rays turning
// round it and rings of light going out along the lines. Without `disc` (the
// ice editions) only the light, the rays and the sea. Premultiplied.

layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    vec2 size;
    float radius;
    float rise;     // 0 under the sea, 1 up
    float disc;
    float sea;      // 0..1
    float t;
    float bass;     // 0..1
    vec4 paper;
    vec4 ink;
    vec4 fire;
};

#include "engrave.glsl"

void main() {
    vec2 px = qt_TexCoord0 * size;
    float R = radius * (1.0 + 0.012 * sin(t * 1.1) + 0.03 * bass);
    vec2 c = vec2(size.x * 0.5, size.y * 0.5 + (1.0 - rise) * size.y * 0.55);
    vec2 p = px - c;
    float r = length(p), d = r - R, shore = size.y * 0.80;
    float ax = abs(p.x), ends = smoothstep(size.x * 0.5, size.x * 0.36, ax);
    vec4 o = vec4(0.0);

    // The glow, breathing, and rings going out from the rim.
    float glow = exp(-max(d, 0.0) / (R * (0.34 + 0.05 * sin(t * 0.9) + 0.12 * bass)));
    o.rgb += fire.rgb * glow * step(0.0, d) * 0.24 * rise;
    // Rays: long and short in turn, the two sets turning against each other.
    float a = atan(p.x, -p.y);
    for (int n = 0; n < 2; n++) {
        float f = float(n), count = 24.0 + 12.0 * f, turn_ = a + t * (n == 0 ? 0.05 : -0.035);
        float cell = fract(turn_ / 6.28319 * count) - 0.5, id = mod(floor(turn_ / 6.28319 * count), count);
        float reach = R * (0.16 + 0.20 * mod(id, 2.0) + 0.10 * sin(t * (0.8 + 0.5 * f) + id * 2.4) + 0.22 * bass);
        float off = abs(cell) * 6.28319 / count * r;
        float ray = clamp(1.0 - off * (1.1 + 0.5 * f), 0.0, 1.0) * smoothstep(R + 4.0, R + 6.0, r) * smoothstep(R + 6.0 + reach, R + 4.0 + reach * 0.5, r);
        ray *= step(px.y, shore) * rise * (0.75 - 0.3 * f);
        o = vec4(mix(fire.rgb, ink.rgb, 0.35 * f) * ray, ray) + o * (1.0 - ray);
    }

    // The sea, the same left and right, brightest under the sun.
    if (sea > 0.01) {
        float k = clamp((px.y - shore) / (size.y - shore), 0.0, 1.0);
        float wave = 1.6 * sin(ax * 0.052 - t * 1.0 + k * 5.0) + 1.0 * sin(ax * 0.12 + t * 0.7) + 3.0 * bass * sin(ax * 0.08 - t * 4.0);
        float at = px.y - shore - wave * (0.35 + 0.65 * k);
        float road = exp(-pow(ax / (R * (0.75 + 0.9 * k)), 2.0)) * (0.6 + 0.4 * sin(at * 1.3 + ax * 0.09 - t * 2.0));
        float under = step(0.0, at) * ends * sea;
        o *= 1.0 - under * 0.9;
        float lines = burin(at + 1.5, 3.2, 0.20 + 0.16 * eNoise(vec2(ax * 0.03 - t * 0.2, at * 0.2)) + 0.5 * road * rise) * under;
        vec3 col = mix(ink.rgb * 0.75, fire.rgb, clamp(road * rise * 1.2, 0.0, 1.0));
        lines *= 0.45 + 0.5 * road;
        o = vec4(col * lines, lines) + o * (1.0 - lines);
        // Rings of light running along the water, out both ways.
        float ring = exp(-pow((ax - fract(t * 0.16) * size.x * 0.52) / 16.0, 2.0)) * (1.0 - fract(t * 0.16));
        o.rgb += fire.rgb * ring * under * clamp(1.4 - abs(at - 1.5), 0.0, 1.0) * 0.8;
    }

    // The disc, its bars drifting down it, wider toward the foot.
    if (disc > 0.5) {
        float h = p.y / R, n = 4.5, g = (h + 1.0) * n - t * 0.22;
        float open = 0.04 + 0.42 * smoothstep(-0.25, 1.0, h);
        float slat = clamp((abs(fract(g) - 0.5) * 2.0 - open) * R / n * 0.5 + 0.5, 0.0, 1.0);
        slat = mix(1.0, slat, smoothstep(-0.35, 0.0, h));
        float in_ = clamp(0.5 - d, 0.0, 1.0) * slat * (px.y > shore ? mix(1.0, 0.0, sea) : 1.0);
        // Light slides over it, and its rim is hotter.
        float sheen = exp(-pow((p.x * 0.8 + p.y * 0.6) / R - 2.6 * sin(t * 0.33), 2.0) * 7.0);
        vec3 col = fire.rgb * (0.94 + 0.18 * (0.5 - 0.5 * h) + 0.22 * sheen + 0.16 * smoothstep(-0.18, 0.0, d / R) + 0.2 * bass);
        o = vec4(min(col, vec3(1.0)) * in_, in_) + o * (1.0 - in_);
    }
    fragColor = o * qt_Opacity;
}
