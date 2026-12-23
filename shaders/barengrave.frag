#version 440
#extension GL_GOOGLE_include_directive : require
// The engraved bar of the Ryoku edition: a black plate with a sea cut in
// lines. The sun crosses it with the day, the moon with the night; what
// plays swells the sea out from the clock, and each beat runs along it.
// Output is premultiplied.

layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    vec2 size;
    vec2 gapL;      // the free stretches, x from and to
    vec2 gapR;
    vec2 box;       // the clock's, x from and to
    vec2 sun;       // where it stands, px
    float sunR;
    float day;      // 1 sun, 0 moon
    float t;
    float born;     // 0..1, how far the lines have been cut
    float solid;    // the plate's opacity
    float strength; // the lines' own, 0..1
    float act;
    float bass;
    float beat;
    vec4 l0; vec4 l1; vec4 l2; vec4 l3;
    vec4 paper;
    vec4 ink;
    vec4 accent;
};

#include "engrave.glsl"

float pick(vec4 v, float i) { return dot(v, step(abs(vec4(0.0, 1.0, 2.0, 3.0) - i), vec4(0.5))); }
float band(float i) { return pick(l0, i) + pick(l1, i - 4.0) + pick(l2, i - 8.0) + pick(l3, i - 12.0); }
float level(float u) {
    float f = clamp(u, 0.0, 1.0) * 15.0, i = floor(f), k = fract(f);
    k = k * k * (3.0 - 2.0 * k);
    return mix(band(i), band(min(15.0, i + 1.0)), k);
}
float inside(float x, vec2 r, float s) { return r.y - r.x < 24.0 ? 0.0 : smoothstep(r.x - 4.0, r.x + s, x) * smoothstep(r.y + 4.0, r.y - s, x); }

void main() {
    vec2 px = qt_TexCoord0 * size;
    float h = size.y - 4.0;
    vec4 o = vec4(paper.rgb, 1.0) * solid * step(px.y, h);
    float gap = max(inside(px.x, gapL, 26.0), inside(px.x, gapR, 26.0));
    float mid = (box.x + box.y) * 0.5;
    float far = abs(px.x - mid) - (box.y - box.x) * 0.5;
    // How far along its own side of the clock this place is.
    float reach = px.x < mid ? mid - gapL.x : gapR.y - mid;
    float u = clamp(far / max(60.0, reach), 0.0, 1.0);
    float lvl = level(pow(u, 0.8)) * act * gap;
    float run = beat < 0.0 ? 0.0 : (1.0 - beat) * act * exp(-pow((far - beat * reach) / 34.0, 2.0)) * gap;

    // The sea: slow swells, and the sound heaving the lines up.
    float low = smoothstep(2.0, h, px.y);
    float hump = exp(-pow((px.y - h * 0.72) / (h * 0.38), 2.0));
    float swell = 2.4 * sin(px.x * 0.019 + t * 0.40) + 1.5 * sin(px.x * 0.047 - t * 0.55 + px.y * 0.05) + 2.6 * (eNoise(vec2(px.x * 0.028 - t * 0.12, px.y * 0.05)) - 0.5);
    float chop = 0.72 + 0.28 * sin(px.x * 0.30 + sin(px.x * 0.071) * 3.0 + t * 1.2);
    float q = px.y + swell * (0.4 + 0.6 * low) + (lvl * 19.0 * chop + run * 6.0) * hump;
    vec2 ps = px - sun;
    float ds = length(ps) - sunR;
    float light = exp(-max(ds, 0.0) / 30.0);
    float wide = 0.10 + 0.17 * low + 0.22 * eNoise(vec2(px.x * 0.013 + t * 0.05, q * 0.09));
    wide += 0.34 * light * (0.4 + 0.6 * low) + 0.42 * lvl * hump + 0.4 * run;
    // Groups stand on a quieter plate; the clock's own is bare.
    float quiet = mix(0.30, 1.0, gap) * smoothstep(-6.0, 10.0, far);
    wide *= strength * quiet;
    // Cut outward from the clock when the bar appears.
    float cutAt = born * (size.x * 0.5 + 60.0);
    float cutting = smoothstep(cutAt, cutAt - 90.0, abs(px.x - mid));
    float line = burin(q, 3.0, wide * cutting) * step(px.y, h - 2.0) * step(1.0, px.y);
    vec3 glow = mix(accent.rgb, ink.rgb, 0.35);
    vec3 col = mix(ink.rgb, day > 0.5 ? glow : ink.rgb, clamp(light * 0.85 + run * 0.7, 0.0, 1.0) * day);
    float a = line * mix(0.42, 0.80, clamp(gap * 0.7 + light * 0.3, 0.0, 1.0));
    o = vec4(col * a, a) + o * (1.0 - a);

    // The sun or the moon, behind the horizon's foot.
    float disc = day > 0.5 ? sunDisc(ps, sunR) : moonDisc(ps, sunR);
    float shown = mix(0.34, 1.0, gap) * smoothstep(-4.0, 4.0, far) * smoothstep(h - 1.0, h - 3.0, px.y) * strength * cutting;
    disc *= shown;
    o = vec4((day > 0.5 ? accent.rgb : ink.rgb) * disc, disc) + o * (1.0 - disc);
    float halo = exp(-max(ds, 0.0) / 9.0) * step(0.0, ds) * 0.20 * shown * (1.0 + bass * act);
    o.rgb += (day > 0.5 ? accent.rgb : ink.rgb) * halo;

    // The foot: a rule, a scale under it, and the rule's own beat.
    float rule = step(h - 1.0, px.y) * step(px.y, h) * (0.55 + 0.45 * run) * cutting;
    o = vec4(ink.rgb * rule, rule) + o * (1.0 - rule);
    float s = mod(abs(px.x - mid), 40.0);
    float tick = step(s, 1.0) * step(h, px.y) * step(px.y, h + 3.0) + step(mod(s, 8.0), 1.0) * step(h, px.y) * step(px.y, h + 1.5) * 0.5;
    tick *= 0.55 * cutting;
    o = vec4(ink.rgb * tick, tick) + o * (1.0 - tick);
    // The place of the sun on the scale.
    float mark = step(abs(px.x - sun.x), max(0.6, 3.5 - (px.y - h))) * step(h, px.y);
    o = vec4((day > 0.5 ? accent.rgb : ink.rgb) * mark, mark) + o * (1.0 - mark);
    fragColor = o * qt_Opacity;
}
