#version 440
// A title tag from the tag workshop (Settings → Identity), in one pass:
// its shape (capsule, ribbon, diamond, ice shard or cut corners) as a
// distance field, the fill from the deep colour on the left to the light
// one on the right, a glassy top, the outline, a glow round it, and the
// surface effects, each with its own intensity (0 = off), speed and
// colour (alpha 0 = the tag's own):
//   frost   ice that grows in from the edges, and needles outside them;
//   sweep   a beam of light that passes over every few seconds;
//   sparks  four-point stars that twinkle round the tag;
//   pulse   the tag and its glow breathing;
//   flow    the gradient flowing along the tag;
//   aurora  bands of aurora drifting through it;
//   flame   fire that licks up from its top;
//   orbit   lights that run round its outline.
// The item is larger than the tag by `margin` on every side, for the glow,
// the needles and the sparks. Colours are opaque; the output is
// premultiplied.

layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    vec2 size;      // px, the whole item
    vec4 body;      // the tag: x, y, width, height, px
    float margin;   // px round the tag
    float shape;    // 0 capsule, 1 ribbon, 2 diamond, 3 shard, 4 cut corners,
                    // 5 slant, 6 ticket, 7 crest
    float t;        // seconds
    float outline;  // 0..1
    float glow;     // 0..1
    float seed;
    vec4 deep;      // the left colour
    vec4 light;     // the right colour
    vec4 fxA;       // intensity: frost, sweep, sparks, pulse
    vec4 fxB;       // intensity: flow, aurora, flame, orbit
    vec4 spA;       // speed of the same
    vec4 spB;
    vec4 cFrost;
    vec4 cSweep;
    vec4 cSparks;
    vec4 cPulse;
    vec4 cFlow;
    vec4 cAurora;
    vec4 cFlame;
    vec4 cOrbit;
};

float hash21(vec2 p) {
    vec3 p3 = fract(vec3(p.xyx) * 0.1031);
    p3 += dot(p3, p3.yzx + 33.33);
    return fract((p3.x + p3.y) * p3.z);
}

float noise(vec2 p) {
    vec2 i = floor(p);
    vec2 f = fract(p);
    vec2 u = f * f * (3.0 - 2.0 * f);
    return mix(mix(hash21(i), hash21(i + vec2(1.0, 0.0)), u.x),
               mix(hash21(i + vec2(0.0, 1.0)), hash21(i + vec2(1.0, 1.0)), u.x), u.y);
}

float fbm(vec2 p) {
    float v = 0.0;
    float a = 0.5;
    for (int i = 0; i < 4; i++) {
        v += a * noise(p);
        p = p * 2.03 + vec2(17.1, 9.2);
        a *= 0.5;
    }
    return v;
}

float sdRoundBox(vec2 p, vec2 b, float r) {
    vec2 q = abs(p) - b + r;
    return length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - r;
}

// Distance to the tag's outline, px: negative inside.
float shapeDist(vec2 p, float hw, float hh) {
    int s = int(shape + 0.5);
    if (s == 1) {
        // A ribbon: both ends cut in a swallowtail.
        float n = min(hh * 0.85, hw * 0.4);
        float k = n / hh;
        float ends = (abs(p.x) - (hw - n + k * abs(p.y))) / sqrt(1.0 + k * k);
        return max(abs(p.y) - hh, ends);
    }
    if (s == 2) {
        // A long diamond: flat top and bottom, pointed ends.
        float ends = (abs(p.x) + abs(p.y) - hw) * 0.70710678;
        return max(abs(p.y) - hh, ends);
    }
    if (s == 3) {
        // An ice shard: an uneven six-sided crystal, its sides broken at
        // different heights.
        vec2 v[6];
        v[0] = vec2(-hw + hh * 0.55, -hh);
        v[1] = vec2(hw - hh * 0.25, -hh);
        v[2] = vec2(hw, -hh * 0.2);
        v[3] = vec2(hw - hh * 0.7, hh);
        v[4] = vec2(-hw + hh * 0.15, hh);
        v[5] = vec2(-hw, hh * 0.3);
        float dd = dot(p - v[0], p - v[0]);
        float sg = 1.0;
        for (int i = 0, j = 5; i < 6; j = i, i++) {
            vec2 e = v[j] - v[i];
            vec2 w = p - v[i];
            vec2 b = w - e * clamp(dot(w, e) / dot(e, e), 0.0, 1.0);
            dd = min(dd, dot(b, b));
            bvec3 cnd = bvec3(p.y >= v[i].y, p.y < v[j].y, e.x * w.y > e.y * w.x);
            if (all(cnd) || all(not(cnd)))
                sg = -sg;
        }
        return sg * sqrt(dd);
    }
    if (s == 4) {
        // Cut corners, like the game's plates: top left and bottom right.
        float c = min(hh, hw) * 0.8;
        float box = sdRoundBox(p, vec2(hw, hh), 0.0);
        float tl = ((-hw - hh + c) - (p.x + p.y)) * 0.70710678;
        float br = ((p.x + p.y) - (hw + hh - c)) * 0.70710678;
        return max(box, max(tl, br));
    }
    if (s == 5) {
        // Slanted, both ends leaning the same way.
        float k = 0.5;
        return max(abs(p.y) - hh, (abs(p.x + p.y * k) - (hw - hh * k)) / sqrt(1.0 + k * k));
    }
    if (s == 6) {
        // A ticket: a round bite out of each end.
        float box = sdRoundBox(p, vec2(hw, hh), 2.0);
        return max(box, hh * 0.62 - length(vec2(abs(p.x) - hw, p.y)));
    }
    if (s == 7) {
        // A crest: cut shoulders and a point under the middle.
        float a = (abs(p.x) + abs(p.y) - hw - hh + hh * 0.7) * 0.70710678;
        float body = max(sdRoundBox(p, vec2(hw, hh), 0.0), a);
        float point = (abs(p.x) * 0.5 + p.y - hh - hh * 0.32) / 1.118;
        return min(body, max(point, hh * 0.5 - p.y));
    }
    // A capsule.
    return sdRoundBox(p, vec2(hw, hh), hh);
}

void main() {
    vec2 px = qt_TexCoord0 * size;
    float hw = body.z * 0.5;
    float hh = body.w * 0.5;
    vec2 c = body.xy + vec2(hw, hh);
    vec2 p = px - c;
    float d = shapeDist(p, hw, hh);
    float inside = clamp(0.5 - d, 0.0, 1.0);

    float u = clamp((px.x - body.x) / max(1.0, body.z), 0.0, 1.0);
    float v = clamp((px.y - body.y) / max(1.0, body.w), 0.0, 1.0);

    // Pulse: the fill and the glow breathe.
    float pulse = fxA.w > 0.0 ? fxA.w * (0.5 + 0.5 * sin(t * spA.w * 3.3)) : 0.0;

    // The fill: deep on the left, the light colour darkened at 55%, light
    // on the right. Flow moves it along as a triangle wave, seamless.
    float g = u;
    float flowWave = 0.0;
    if (fxB.x > 0.0) {
        float f = fract(u * 0.7 - t * spB.x * 0.16);
        flowWave = 1.0 - abs(2.0 * f - 1.0);
        g = mix(u, flowWave, fxB.x);
    }
    vec3 mid = light.rgb * 0.8;
    vec3 col = g < 0.55 ? mix(deep.rgb, mid, g / 0.55) : mix(mid, light.rgb, (g - 0.55) / 0.45);
    if (fxB.x > 0.0 && cFlow.a > 0.0)
        col = mix(col, cFlow.rgb, 0.45 * fxB.x * flowWave);

    // Aurora: soft bands of green, violet and blue drifting through.
    if (fxB.y > 0.0) {
        float s = t * spB.y;
        float a1 = sin(u * 5.0 + s * 0.9 + sin(v * 3.0 + s * 0.6) * 1.4);
        float a2 = sin(u * 2.6 - s * 0.7 + 1.7 + v * 1.3);
        vec3 au1 = cAurora.a > 0.0 ? cAurora.rgb : vec3(0.36, 1.0, 0.74);
        vec3 au2 = vec3(0.62, 0.46, 1.0);
        vec3 au3 = vec3(0.34, 0.82, 1.0);
        vec3 aur = mix(mix(au1, au2, 0.5 + 0.5 * a1), au3, 0.25 + 0.25 * a2);
        float veil = 0.55 + 0.45 * sin(u * 9.0 - s * 1.3 + v * 2.0);
        col = mix(col, aur, fxB.y * (0.35 + 0.3 * veil));
    }

    // Glass: a lighter top.
    col += vec3(0.13) * (1.0 - smoothstep(0.0, 0.55, v));
    vec3 pulseCol = cPulse.a > 0.0 ? cPulse.rgb : light.rgb;
    col = mix(col, col * 1.25 + pulseCol * 0.12, pulse);

    // Sweep: a slanted beam crosses the tag, then a pause.
    if (fxA.y > 0.0) {
        float period = 3.4 / max(0.1, spA.y);
        float ph = mod(t + seed * 7.0, period) / period;
        float pos = mix(-0.25, 1.25, clamp(ph * 2.4, 0.0, 1.0));
        float bx = px.x - (body.x + pos * body.z) + p.y * 0.7;
        float band = exp(-bx * bx / 50.0) + 0.35 * exp(-(bx - 7.0) * (bx - 7.0) / 8.0);
        vec3 sweepCol = cSweep.a > 0.0 ? cSweep.rgb : vec3(1.0);
        col += sweepCol * band * 0.7 * fxA.y;
    }

    // Frost: ice growing in from the outline, and needles outside it.
    float frostIn = 0.0;
    float frostOut = 0.0;
    vec3 frostCol = cFrost.a > 0.0 ? cFrost.rgb : mix(light.rgb, vec3(1.0), 0.72);
    if (fxA.x > 0.0) {
        float grow = 0.6 + 0.4 * sin(t * spA.x * 0.7 + seed * 5.0);
        float depth = (4.0 + 6.0 * grow) * (0.5 + 0.5 * fxA.x);
        float n = fbm(px * 0.21 + seed * 13.0);
        float edge = clamp(1.0 + d / depth, 0.0, 1.0);
        frostIn = smoothstep(0.62, 0.86, n * 0.75 + edge * 0.55) * edge * fxA.x;
        // Needles: thin bright spikes along the outline, by angle cells.
        float ang = atan(p.y, p.x * (hh / max(hw, 1.0)));
        float cells = 40.0;
        float ci = floor(ang / 6.2831853 * cells);
        float h = hash21(vec2(ci, seed * 31.0));
        float reach = (2.0 + 5.0 * h) * grow * fxA.x;
        float frac = fract(ang / 6.2831853 * cells) - 0.5;
        float needle = exp(-frac * frac * 60.0) * step(0.45, h);
        frostOut = needle * smoothstep(reach, 0.0, d) * step(0.0, d) * 0.9;
        frostOut += smoothstep(0.66, 0.82, fbm(px * 0.45 + seed * 7.0)) * smoothstep(3.0 * grow, 0.0, d) * step(0.0, d) * 0.5 * fxA.x;
    }
    col = mix(col, frostCol, clamp(frostIn * 0.8, 0.0, 1.0));

    // Sparks: four-point stars that twinkle near the tag.
    float spark = 0.0;
    if (fxA.z > 0.0) {
        float cell = 12.0;
        vec2 id = floor(px / cell);
        for (int j = -1; j <= 1; j++) {
            for (int i = -1; i <= 1; i++) {
                vec2 cid = id + vec2(float(i), float(j));
                float h = hash21(cid + seed * 17.0);
                if (h > 0.35 + 0.35 * fxA.z)
                    continue;
                vec2 sp = (cid + vec2(hash21(cid + 7.1), hash21(cid + 3.3))) * cell;
                float sd = shapeDist(sp - c, hw, hh);
                if (sd < -3.0 || sd > margin - 3.0)
                    continue;
                float ph = hash21(cid + 1.7) * 6.2831853;
                float tw = pow(max(0.0, sin(t * spA.z * (1.1 + h * 1.6) + ph)), 6.0);
                vec2 q = px - sp;
                float sz = 0.8 + 1.8 * hash21(cid + 9.9);
                float arms = exp(-abs(q.x) / (1.6 * sz)) * exp(-q.y * q.y / (0.35 * sz)) + exp(-abs(q.y) / (1.6 * sz)) * exp(-q.x * q.x / (0.35 * sz));
                spark += (arms * 0.7 + exp(-dot(q, q) / (0.6 * sz))) * tw;
            }
        }
        spark = clamp(spark * fxA.z, 0.0, 1.0);
    }

    // Flame: licks up from the top edge, brighter at its root.
    float fire = 0.0;
    vec3 fireCol = cFlame.a > 0.0 ? cFlame.rgb : mix(light.rgb, vec3(1.0, 0.62, 0.25), 0.45);
    if (fxB.z > 0.0) {
        float s = t * spB.z;
        float n = noise(vec2(px.x * 0.17, px.y * 0.16 + s * 3.0)) * 0.6 + noise(vec2(px.x * 0.37 + 7.0, px.y * 0.30 + s * 5.0)) * 0.4;
        float h = max(d, 0.0) / (5.0 + 9.0 * fxB.z);
        fire = smoothstep(0.0, 0.38, n - 0.16 - 0.62 * h) * smoothstep(-2.0, 0.5, d) * smoothstep(hh * 0.7, -hh * 0.6, p.y) * fxB.z;
        fire *= smoothstep(margin, margin * 0.6, d);
        col += fireCol * fxB.z * 0.35 * smoothstep(0.45, 0.0, v) * n;
    }

    // Orbit: two lights chase each other round the outline.
    float ride = 0.0;
    if (fxB.w > 0.0) {
        float turns = t * spB.w * 0.22;
        // How far round this point is, by the box's own edge.
        vec2 e = vec2(clamp(p.x, -hw, hw), clamp(p.y, -hh, hh));
        float per = 4.0 * (hw + hh);
        float s = abs(e.y) * hw > abs(e.x) * hh ? (e.y < 0.0 ? e.x + hw : 3.0 * hw + 2.0 * hh - e.x) : (e.x > 0.0 ? 2.0 * hw + e.y + hh : 4.0 * hw + 3.0 * hh - e.y);
        for (int i = 0; i < 2; i++) {
            float b = fract(turns + float(i) * 0.5 - s / per) * per;
            b = min(b, per - b + 1e3 * step(b, per - 4.0));
            ride += exp(-b / 26.0) * exp(-d * d / 2.2) + exp(-b * b / 6.0) * exp(-abs(d) / 2.6);
        }
        ride = clamp(ride * fxB.w, 0.0, 1.0);
    }

    // The glow round it.
    float halo = 0.0;
    if (glow > 0.0 && d > 0.0) {
        // At most 4.5 px of spread, gone well inside the margin.
        float r = 1.5 + 3.0 * glow;
        halo = exp(-d * d / (2.0 * r * r)) * glow * (0.7 + 0.5 * pulse);
        halo *= smoothstep(margin, margin * 0.6, d);
    }

    // The outline: a hairline on the edge.
    float line = (1.0 - smoothstep(0.0, 1.1, abs(d + 0.55))) * outline;

    vec4 res = vec4(light.rgb, 1.0) * (halo * 0.75);
    res = vec4(mix(fireCol, vec3(1.0, 0.95, 0.8), fire * 0.5), 1.0) * fire + res * (1.0 - fire);
    float fo = clamp(frostOut, 0.0, 1.0);
    res = vec4(frostCol, 1.0) * fo + res * (1.0 - fo);
    res = vec4(col, 1.0) * inside + res * (1.0 - inside);
    float la = line * 0.8;
    res = vec4(1.0) * la + res * (1.0 - la);
    vec3 rideCol = cOrbit.a > 0.0 ? cOrbit.rgb : mix(light.rgb, vec3(1.0), 0.75);
    res = vec4(rideCol, 1.0) * ride + res * (1.0 - ride);
    vec3 sparkCol = cSparks.a > 0.0 ? cSparks.rgb : mix(light.rgb, vec3(1.0), 0.65);
    res = vec4(sparkCol, 1.0) * spark + res * (1.0 - spark);
    fragColor = res * qt_Opacity;
}
