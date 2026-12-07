#version 440
// SparkFrost's ice plate: a rectangle with the top-left and bottom-right
// corners cut, a cooler lighter top fading into the glass, a hairline edge,
// a frost rim where the top edge and the cut catch the light, fine frost
// grain, an optional line of light along the bottom and a passing beam.
// One pass, no offscreen layers. Hyprland blurs what is behind.

layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    vec2 size;        // px
    float cut;        // px cut off two corners
    float grain;      // 0..~0.55
    float beam;       // 0..1 position of the passing beam; < 0 none
    float glowEdge;   // 1 draws the accent line along the bottom
    vec4 tint;        // all colours premultiplied
    vec4 tintTop;
    vec4 hair;
    vec4 rim;
    vec4 accent;
};

float hash21(vec2 p) {
    vec3 p3 = fract(vec3(p.xyx) * 0.1031);
    p3 += dot(p3, p3.yzx + 33.33);
    return fract((p3.x + p3.y) * p3.z);
}

vec4 over(vec4 dst, vec4 src) {
    return src + dst * (1.0 - src.a);
}

void main() {
    vec2 p = qt_TexCoord0 * size;
    float w = size.x;
    float h = size.y;

    // Signed distance to the plate, negative inside.
    vec2 q = abs(p - size * 0.5) - size * 0.5;
    float box = max(q.x, q.y);
    float topLeft = (cut - (p.x + p.y)) * 0.70710678;
    float bottomRight = (cut - ((w - p.x) + (h - p.y))) * 0.70710678;
    float d = max(box, max(topLeft, bottomRight));
    float fill = clamp(0.5 - d, 0.0, 1.0);
    if (fill <= 0.0) {
        fragColor = vec4(0.0);
        return;
    }

    vec4 col = mix(tintTop, tint, smoothstep(0.0, 0.55, p.y / h));

    if (grain > 0.0) {
        float n = hash21(floor(p)) * 0.6 + hash21(floor(p * 0.5) + 17.0) * 0.4;
        col.rgb += vec3((n - 0.5) * grain * 0.3) * col.a;
    }

    if (beam >= 0.0) {
        float x0 = mix(-60.0, w + 60.0, beam);
        float across = (p.x - x0) * 0.927 + (p.y - h * 0.5) * 0.375;
        col = over(col, vec4(1.0) * 0.16 * exp(-across * across / 162.0));
    }

    float stroke = clamp(1.0 - abs(d + 0.5), 0.0, 1.0);
    col = over(col, hair * stroke);

    float rimDist = p.x > cut ? p.y : (p.x + p.y - cut) * 0.70710678;
    float rimLine = clamp(1.0 - abs(rimDist - 1.0), 0.0, 1.0) * step(p.x, w - 1.0);
    col = over(col, rim * rimLine * mix(1.0, 0.55, p.x / w));

    if (glowEdge > 0.5) {
        float onEdge = clamp(1.0 - abs(p.y - (h - 1.0)), 0.0, 1.0)
                     * step(w * 0.18, p.x) * step(p.x, w - cut - 2.0);
        col = over(col, accent * 0.55 * onEdge);
    }

    fragColor = col * fill * qt_Opacity;
}
