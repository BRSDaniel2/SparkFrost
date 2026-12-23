#version 440
#extension GL_GOOGLE_include_directive : require
// A living picture as an engraving (the Ryoku edition's banner): its light
// becomes the width of the lines, which bend over its shapes; and a box with
// marked corners goes about it, showing the true colours underneath. The
// square beside its edge breaks into cells, as if the plate were being read.
// Output is premultiplied.

layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    vec2 size;
    vec4 lens;      // the box: x, y, w, h in px
    float amount;   // 0..1, how much light the lines carry
    float t;
    float bass;
    vec4 ink;
    vec4 accent;
};
layout(binding = 1) uniform sampler2D source;

#include "engrave.glsl"

float lum(vec2 uv) {
    vec4 c = texture(source, clamp(uv, 0.0, 1.0));
    return dot(c.rgb, vec3(0.30, 0.59, 0.11));
}
float boxAt(vec2 p, vec4 b) {
    vec2 q = abs(p - b.xy - b.zw * 0.5) - b.zw * 0.5;
    return max(q.x, q.y);
}

void main() {
    vec2 px = qt_TexCoord0 * size, e = 2.5 / size;
    float l = (lum(qt_TexCoord0) * 2.0 + lum(qt_TexCoord0 + vec2(e.x, 0.0)) + lum(qt_TexCoord0 - vec2(e.x, 0.0)) + lum(qt_TexCoord0 + vec2(0.0, e.y)) + lum(qt_TexCoord0 - vec2(0.0, e.y))) / 6.0;
    float v = pow(clamp(l * (1.05 + 0.9 * amount), 0.0, 1.0), 0.78);
    float q = px.y + v * 7.0 + 1.6 * sin(px.x * 0.045 + t * 0.5 + px.y * 0.02) * (1.0 + bass);
    float line = burin(q, 3.0, v * 0.98);
    // The brightest places are cut across as well.
    line = max(line, burin(px.x * 0.7 + px.y * 0.7 + v * 5.0, 3.6, (v - 0.72) * 1.8));
    vec3 col = mix(vec3(0.012, 0.011, 0.010), ink.rgb, line * 0.95);

    float d = boxAt(px, lens);
    // Cells that have already turned, just outside the box.
    vec2 cell = floor(px / 5.0);
    float turned = step(eHash(cell + floor(t * 2.0) * 0.37), exp(-max(d, 0.0) / 7.0) * 0.75) * step(d, 18.0);
    vec3 real = texture(source, qt_TexCoord0).rgb;
    col = mix(col, real, max(step(d, 0.0), turned * 0.85));
    // The box's hairline and its corners.
    float edge = step(abs(d + 0.5), 0.5);
    vec2 c = abs(px - lens.xy - lens.zw * 0.5) - lens.zw * 0.5;
    float corner = step(max(c.x, c.y), 1.0) * step(-1.0, max(c.x, c.y)) * step(-9.0, min(c.x, c.y));
    col = mix(col, ink.rgb, max(edge * 0.55, corner));
    fragColor = vec4(col, 1.0) * qt_Opacity;
}
