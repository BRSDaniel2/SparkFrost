#version 440
// SparkFrost's signature: a hairline carrying four-point stars whose height
// follows the sound. The stars' heights arrive as sixteen numbers; the
// shape, the glow and the resting breath are drawn here.

layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    float time;       // seconds, from a render-thread animator
    vec2 size;        // px
    float count;      // stars, 1..16
    float amp;        // px from the line to the tallest tip
    float idle;       // breathing height at rest
    float live;       // 1 while sound arrives
    float progress;   // 0..1 splits lit (played) from dim; -1 lights all
    float glowAmount;
    vec4 color;       // premultiplied
    vec4 restColor;   // premultiplied
    vec4 lv0;         // star heights 0..1
    vec4 lv1;
    vec4 lv2;
    vec4 lv3;
};

float level(float i) {
    vec4 v = i < 3.5 ? lv0 : (i < 7.5 ? lv1 : (i < 11.5 ? lv2 : lv3));
    float j = mod(i, 4.0);
    return j < 0.5 ? v.x : (j < 1.5 ? v.y : (j < 2.5 ? v.z : v.w));
}

void main() {
    vec2 p = qt_TexCoord0 * size;
    float w = size.x;
    float top = 0.6;
    float bottom = 0.6;
    for (int k = 0; k < 16; k++) {
        float i = float(k);
        if (i >= count)
            break;
        float breath = (0.10 + 0.08 * sin(time * 0.9 + i * 1.3)) * idle;
        float a = max(0.08, max(level(i), (1.0 - live) * breath));
        float span = (0.026 + 0.058 * a) * w;
        float d = abs(p.x - (i + 0.5) / count * w) / span;
        if (d < 1.0) {
            float shape = pow(1.0 - d, 3.4) * a * amp;
            top = max(top, shape);
            bottom = max(bottom, shape * (0.6 + 0.3 * abs(sin(i * 2.3))));
        }
    }
    float up = size.y * 0.5 - p.y;
    float inside = min(top - up, bottom + up);
    float cov = clamp(inside + 0.5, 0.0, 1.0);
    float split = progress >= 0.0 ? clamp(progress, 0.0, 1.0) * w : w;
    bool lit = p.x <= split;
    vec4 col = (lit ? color : restColor) * cov;
    if (lit && glowAmount > 0.0)
        col += color * exp(-max(0.0, -inside) / 2.2) * 0.45 * glowAmount * (1.0 - cov);
    fragColor = col * qt_Opacity;
}
