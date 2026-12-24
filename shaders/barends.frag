#version 440
#extension GL_GOOGLE_include_directive : require
// The bar's two ends in the editions of ice: a slab of ice reaching in from
// either side of the screen, the same on both. Broken facets lit one by one,
// icicles under the screen's edge, frost ferns growing out of the corners,
// drifted snow along the foot that runs on into the landscape, and a stand
// of crystals where the ice ends. Quiet where words stand. Premultiplied.

layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    vec2 size;
    vec2 ends;      // how far the left and the right one reach, px
    float t;
    float strength; // 0..1.5
    float bass;
    float beat;     // 0..1 as it runs, below 0 none
    vec4 paper;
    vec4 ink;
    vec4 accent;
};

#include "engrave.glsl"

float edgeOf(vec2 p, vec2 a, vec2 b) { vec2 q = p - a, d = b - a; return length(q - d * clamp(dot(q, d) / dot(d, d), 0.0, 1.0)); }
// A fern of frost from the origin up along +x: a stem with side needles.
float fern(vec2 p, float len) {
    float u = p.x / len;
    if (u < -0.05 || u > 1.05) return 0.0;
    float y = abs(p.y - 1.6 * sin(p.x * 0.07)), v = clamp(1.0 - y * 1.1, 0.0, 1.0);
    float reach = 15.0 * (1.0 - u) * smoothstep(0.0, 0.12, u), step_ = 5.0;
    float q = p.x - y * 0.75, k = abs(fract(q / step_) - 0.5) * step_;
    v = max(v, clamp(1.0 - abs(k) * 1.5, 0.0, 1.0) * step(y, reach) * (1.0 - 0.6 * y / max(reach, 0.1)));
    return v * (1.0 - u * 0.6);
}
// One crystal standing on the snow: x from its middle, y up from its foot.
// Returns coverage, and which face in `face`.
float shard(vec2 p, float w, float h, float lean, out float face, out float rim) {
    p.x -= p.y * lean;
    float half_ = w * min(1.0, (h - p.y) / (h * 0.34));
    float d = max(abs(p.x) - half_, -p.y);
    face = step(-w * 0.22, p.x);
    rim = clamp(1.0 - abs(d + 0.7), 0.0, 1.0) + 0.7 * clamp(1.0 - abs(p.x + w * 0.22), 0.0, 1.0) * step(d, 0.0);
    return clamp(0.5 - d, 0.0, 1.0);
}

void main() {
    vec2 px = qt_TexCoord0 * size;
    bool left = px.x < size.x * 0.5;
    float x = left ? px.x : size.x - px.x, W = left ? ends.x : ends.y;
    if (x > W + 34.0 || W < 40.0 || strength < 0.01) { fragColor = vec4(0.0); return; }
    float y = px.y, H = size.y, foot = H - 1.5;
    vec3 white = vec3(0.93, 0.98, 1.0), cold = mix(ink.rgb, accent.rgb, 0.35);
    float s = min(strength, 1.0), more = max(strength, 1.0);
    // Facets: each cell of a broken sheet, its light its own.
    vec2 g = vec2(x + y * 0.35, y) / vec2(34.0, 25.0), id = floor(g);
    float near = 9.0, next = 9.0; vec2 mine = vec2(0.0);
    for (int j = -1; j <= 1; j++) for (int i = -1; i <= 1; i++) {
        vec2 c = id + vec2(float(i), float(j));
        vec2 o = c + 0.15 + 0.7 * vec2(eHash(c), eHash(c + 19.0)) - g;
        float d = dot(o, o);
        if (d < near) { next = near; near = d; mine = c; } else next = min(next, d);
    }
    float crack = sqrt(next) - sqrt(near), own = eHash(mine + 5.0);
    // Where it stops: broken along the facets.
    float reach = W + 2.0 - x - 9.0 * (eHash(mine + 41.0) - 0.5);
    float sheet = smoothstep(0.0, 26.0, reach) * smoothstep(foot + 1.0, foot - 1.0, y);
    // Quiet in the middle, where the words are; livelier at the rims.
    float rims = max(smoothstep(13.0, 0.0, y), smoothstep(H - 17.0, foot, y));
    float lit = pow(0.5 + 0.5 * sin(t * (0.25 + 0.35 * own) + own * 40.0), 6.0);
    float sweep = exp(-pow((x - fract(t * 0.045) * (W + 260.0) + 130.0 + y * 0.8) / 42.0, 2.0));
    float a = sheet * s * (0.40 + 0.12 * own);
    vec3 col = mix(paper.rgb, cold, (0.05 + 0.10 * own + 0.10 * lit + 0.13 * sweep + 0.10 * bass) * (0.55 + 0.75 * rims) * more);
    vec4 o = vec4(col * a, a);
    // The graver's lines, as the sea in the landscape has them.
    float line = burin(y + 1.4 * sin(x * 0.045 + t * 0.35) + 2.0 * own, 3.4, 0.20 + 0.30 * rims) * sheet * s;
    o.rgb += cold * line * (0.10 + 0.12 * rims);
    float vein = clamp(1.0 - crack * 17.0, 0.0, 1.0) * sheet * s;
    o.rgb += mix(cold, white, 0.5) * vein * (0.09 + 0.20 * rims + 0.45 * sweep + 0.12 * lit);

    // Frost out of the corners, above and below, breathing in and out.
    float grow = 0.90 + 0.10 * sin(t * 0.21) + 0.10 * bass;
    vec2 lo = vec2(x, foot - 5.0 - y), hi = vec2(x, y - 2.0);
    float fr = fern(vec2(lo.x * 0.985 + lo.y * 0.17, lo.y * 0.985 - lo.x * 0.10), min(150.0, W * 0.55) * grow);
    fr = max(fr, fern(vec2(hi.x, hi.y - 2.0 - hi.x * 0.06), min(120.0, W * 0.45) * grow));
    fr = max(fr, 0.8 * fern(vec2(W * 0.92 - x, lo.y - 1.0 - (W * 0.92 - x) * 0.05), min(90.0, W * 0.34) * grow));
    float tw = 0.6 + 0.4 * sin(t * 0.9 + x * 0.11);
    o.rgb += white * fr * sheet * s * (0.20 + 0.28 * rims) * tw;

    // Icicles, longer toward the screen's corner and where the ice ends.
    float cell = 9.0, k = floor(x / cell);
    float ice = 0.0, icr = 0.0;
    for (int i = -1; i <= 1; i++) {
        float c = k + float(i), h1 = eHash(vec2(c, 3.0)), far = (c + 0.5) * cell / W;
        float len = (3.0 + 8.0 * h1 * h1) * (1.0 + 0.7 * smoothstep(0.72, 1.0, far)) * step(far, 1.02);
        float w = (1.0 - clamp(y / len, 0.0, 1.0)) * (2.0 + 2.2 * h1);
        float d = max(abs(x - (c + 0.3 + 0.4 * eHash(vec2(c, 9.0))) * cell) - w, y - len);
        ice = max(ice, clamp(0.5 - d, 0.0, 1.0));
        icr = max(icr, clamp(1.0 - abs(d + 0.6), 0.0, 1.0));
        // A drop of light runs down one now and then.
        float run = fract(t * (0.10 + 0.08 * h1) + h1 * 7.0) * 5.0;
        icr = max(icr, exp(-pow(y - run * len, 2.0) / 2.0) * step(run, 1.0) * clamp(0.5 - d, 0.0, 1.0));
    }
    float cap = smoothstep(2.2, 0.6, y) * step(x, W);
    vec3 ic = mix(mix(paper.rgb, cold, 0.55), white, clamp(icr + cap, 0.0, 1.0) * 0.85);
    float ia = max(ice, cap) * s * 0.80;
    o = vec4(ic * ia, ia) + o * (1.0 - ia);

    // The stand of crystals where the ice meets the landscape.
    float snowTop = foot - 2.6 - 1.3 * sin(x * 0.05 + 1.0) - 0.9 * sin(x * 0.021 - t * 0.05) - 2.5 * exp(-pow((x - W - 4.0) / 24.0, 2.0));
    vec2 at = vec2(x - W - 4.0, snowTop + 3.0 - y);
    for (int n = 0; n < 6; n++) {
        // Behind first: x, width, height, lean.
        vec4 c = n == 0 ? vec4(-9.0, 2.6, 17.0, -0.24) : n == 1 ? vec4(9.0, 2.8, 19.0, 0.22) : n == 2 ? vec4(-4.5, 3.2, 26.0, -0.10)
               : n == 3 ? vec4(5.0, 3.0, 23.0, 0.10) : n == 4 ? vec4(0.5, 3.8, 33.0, 0.0) : vec4(13.5, 2.0, 11.0, 0.34);
        float face, rim, h = min(c.z, H * 0.62) * (1.0 + 0.05 * bass);
        float in_ = shard(at - vec2(c.x, 0.0), c.y, h, c.w, face, rim) * s;
        float up = clamp(at.y / h, 0.0, 1.0), shine = exp(-pow((up - fract(t * 0.14 + float(n) * 0.37) * 1.8) * 6.0, 2.0));
        vec3 cc = mix(mix(paper.rgb, cold, 0.38), mix(cold, white, 0.55), face) * (0.62 + 0.38 * up);
        cc = mix(cc, white, clamp(rim * 0.75 + shine * 0.6, 0.0, 1.0));
        o = vec4(cc * in_, in_) + o * (1.0 - in_);
    }
    o.rgb += accent.rgb * 0.22 * (0.8 + bass) * s * exp(-length((at - vec2(0.0, 10.0)) * vec2(1.0, 0.8)) / 11.0);

    // Drifted snow at the foot, two banks.
    float out_ = smoothstep(W + 30.0, W + 6.0, x);
    for (int n = 0; n < 2; n++) {
        float f = float(n), top = snowTop + 0.2 + 1.7 * f + 0.8 * sin(x * 0.083 + f * 2.0);
        float in_ = clamp(y - top + 0.5, 0.0, 1.0) * clamp(foot - y + 0.5, 0.0, 1.0) * out_ * s;
        float crest = clamp(1.4 - abs(y - top - 0.6), 0.0, 1.0);
        vec3 sc = mix(mix(paper.rgb, cold, 0.45), white, clamp(0.25 + 0.70 * crest + 0.25 * sweep, 0.0, 1.0));
        o = vec4(sc * in_, in_) + o * (1.0 - in_);
    }
    // Each beat runs along the snow, in from the screen's edge.
    if (beat >= 0.0) o.rgb += accent.rgb * exp(-pow((x - (1.0 - beat) * W) / 16.0, 2.0)) * exp(-abs(y - snowTop) / 2.5) * (1.0 - beat) * 0.8 * s;
    // Glints.
    vec2 q = vec2(x, y) / vec2(37.0, 17.0), gi = floor(q), e = abs(q - gi - 0.25 - 0.5 * vec2(eHash(gi + 3.0), eHash(gi + 9.0))) * vec2(37.0, 17.0);
    float spark = pow(max(0.0, sin(t * (0.4 + eHash(gi + 13.0)) + 40.0 * eHash(gi + 17.0))), 14.0) * step(eHash(gi + 21.0), 0.6);
    o.rgb += white * spark * sheet * s * clamp(1.2 - min(e.x, e.y) * 1.5, 0.0, 1.0) * clamp(1.0 - max(e.x, e.y) / 4.5, 0.0, 1.0);
    fragColor = vec4(min(o.rgb, vec3(1.0)), clamp(max(o.a, max(o.r, max(o.g, o.b))), 0.0, 1.0)) * qt_Opacity;
}
