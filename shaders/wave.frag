#version 440
// SparkFrost's signature: a hairline carrying four-point stars whose height
// follows the sound. The tall ones light up at the tip with a cross of light
// and shed embers that drift along the line; a bass hit sends a shimmer down
// the hairline. As a progress line it also carries the playhead: a pinched
// star that travels with the song on its own clock between position reports
// and swells with the bass, a trail that brightens toward it, a slow glisten
// along the played part, and a swell of the stars under the pointer.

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
    float progress;   // 0..1 played at the last report; -1 lights all
    float rate;       // progress per second while playing, 0 when paused
    float since;      // seconds since the last report
    float hover;      // pointer x in px, -1 when away
    float head;       // 0..1 strength of the playhead star
    float beat;       // 0..1 low-band energy
    float glowAmount;
    vec4 color;       // lit, premultiplied
    vec4 restColor;   // unplayed, premultiplied
    vec4 headColor;   // the playhead, premultiplied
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

float h11(float n) {
    return fract(sin(n * 12.9898) * 43758.5453);
}

// Light at a bright point: a soft halo and thin cross-shaped spikes.
float flare(vec2 d, float r) {
    float halo = exp(-dot(d, d) / (r * r));
    float spikes = exp(-abs(d.y) * 1.7) * exp(-abs(d.x) / (r * 2.4)) + exp(-abs(d.x) * 1.7) * exp(-abs(d.y) / (r * 2.4));
    return halo * 0.5 + spikes * 0.35;
}

// A pinched four-point star (an astroid): 1 inside, 0 outside.
float starShape(vec2 d, vec2 r) {
    vec2 q = abs(d) / r;
    float f = pow(q.x, 0.6667) + pow(q.y, 0.6667);
    float aa = 1.8 / max(r.x, r.y);
    return 1.0 - smoothstep(1.0 - aa, 1.0 + aa, f);
}

void main() {
    vec2 p = qt_TexCoord0 * size;
    float w = size.x;
    float cy = size.y * 0.5;
    bool tracked = progress >= 0.0;
    float split = tracked ? clamp(progress + rate * since, 0.0, 1.0) * w : w;

    float top = 0.6;
    float bottom = 0.6;
    for (int k = 0; k < 16; k++) {
        float i = float(k);
        if (i >= count)
            break;
        float cx = (i + 0.5) / count * w;
        float breath = (0.10 + 0.08 * sin(time * 0.9 + i * 1.3)) * idle;
        float a = max(0.08, max(level(i), (1.0 - live) * breath));
        if (hover >= 0.0) {
            float near = exp(-pow((cx - hover) / (0.075 * w), 2.0));
            a = min(1.0, a * (1.0 + 0.8 * near) + 0.12 * near);
        }
        float span = (0.026 + 0.058 * a) * w;
        float d = abs(p.x - cx) / span;
        if (d < 1.0) {
            float shape = pow(1.0 - d, 3.4) * a * amp;
            top = max(top, shape);
            bottom = max(bottom, shape * (0.6 + 0.3 * abs(sin(i * 2.3))));
        }
    }

    float up = cy - p.y;
    float inside = min(top - up, bottom + up);
    float cov = clamp(inside + 0.5, 0.0, 1.0);
    bool lit = p.x <= split;

    // The played part brightens toward the playhead and glistens slowly.
    float trail = tracked ? mix(0.6, 1.0, smoothstep(split - 0.45 * w, split, p.x)) : 1.0;
    float glisten = tracked ? 0.9 + 0.1 * sin(time * 2.4 - p.x * 0.07) : 1.0;
    vec4 col = lit ? color * (trail * glisten * cov) : restColor * cov;
    if (lit && glowAmount > 0.0)
        col += color * (trail * exp(-max(0.0, -inside) / 2.2) * 0.45 * glowAmount * (1.0 - cov));

    // The tall stars: a pillar of light through each, as the game's
    // resonance flare, a flare at the tip and embers, gold and ice, drifting
    // off along the line; all dimmer over the part still to play.
    vec4 fx = vec4(0.0);
    for (int k = 0; k < 16; k++) {
        float i = float(k);
        if (i >= count)
            break;
        float a = level(i);
        if (a < 0.22 || live < 0.5)
            continue;
        float cx = (i + 0.5) / count * w;
        if (abs(p.x - cx) > 34.0)
            continue;
        float strength = (a - 0.22) / 0.78;
        vec2 tip = vec2(cx, cy - a * amp * 0.92);
        float pillar = exp(-(p.x - cx) * (p.x - cx) / 0.35) * exp(-abs(p.y - cy) / max(1.0, amp * (0.5 + 0.8 * a)));
        fx += headColor * pillar * strength * (0.45 + 0.5 * beat);
        fx += headColor * flare(p - tip, 1.6 + 3.6 * a) * strength * 1.35;
        fx += headColor * flare(p - vec2(cx, cy + a * amp * 0.55), 1.0 + 2.2 * a) * strength * 0.45;
        for (int j = 0; j < 4; j++) {
            float J = float(j);
            float h = h11(i * 3.7 + J * 1.3 + 1.0);
            float t = fract(time * (0.45 + 0.6 * h) + h * 5.0);
            float side = h11(i + J * 9.1) < 0.5 ? -1.0 : 1.0;
            vec2 sp = tip + vec2(side * (4.0 + 24.0 * t), (h - 0.5) * 8.0 * t + 4.0 * t * t);
            float sd = dot(p - sp, p - sp);
            vec4 tint = h11(i * 7.1 + J) < 0.4 ? vec4(1.0, 0.86, 0.6, 1.0) : color;
            fx += tint * exp(-sd / 1.5) * (1.0 - t) * strength * 1.15;
        }
    }

    // A swarm of motes drifting and twinkling around the line, livelier
    // with the music.
    for (int m = 0; m < 12; m++) {
        float M = float(m);
        float h1 = h11(M * 1.71 + 3.0);
        float h2 = h11(M * 2.93 + 7.0);
        float h3 = h11(M * 4.17 + 11.0);
        float mx = fract(h1 + time * (0.006 + 0.012 * h2) * (h3 < 0.5 ? 1.0 : -1.0)) * w;
        float my = cy + (h2 - 0.5) * size.y * 0.8 + sin(time * (0.6 + h3) + M) * 2.0;
        float tw = 0.5 + 0.5 * sin(time * (1.5 + 2.0 * h3) + M * 2.1);
        float md = dot(p - vec2(mx, my), p - vec2(mx, my));
        fx += color * exp(-md / (0.5 + 0.9 * h3)) * tw * (0.12 + 0.55 * beat * live + 0.2 * idle);
    }
    float lit2 = lit ? 1.0 : 0.4;
    col += fx * lit2;

    // A bass hit runs pulses of light down the hairline.
    float line = exp(-up * up / 0.45);
    float wavefront = 0.5 + 0.5 * sin(p.x * 0.05 - time * 7.0);
    col += headColor * line * beat * live * (0.05 + 0.5 * pow(wavefront, 6.0)) * lit2;

    if (tracked && head > 0.0) {
        vec2 d = p - vec2(split, cy);
        float r = size.y * (0.30 + 0.10 * beat);
        float s = starShape(d, vec2(r * 0.6, r));
        float halo = exp(-length(d * vec2(1.0, 0.8)) / (r * 0.5)) * (0.5 + 0.3 * beat);
        vec4 h = headColor * head;
        col = h * s + col * (1.0 - s * h.a);
        col += h * (halo * (1.0 - s));
    }

    fragColor = col * qt_Opacity;
}
