#version 440
// The lock screen's land of ice, painted once and kept (it is far too fine to
// draw sixty times a second): mountains, a frozen lake, and crystals grown in
// clusters, each its own six sided prism with its own point. Every pixel is a
// ray through them: it bends going in, crosses the veils and cracks inside,
// and comes out by another face. Premultiplied; the sky is left open, and the
// lake a little, for the aurora that moves behind.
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
    float line;     // where the horizon is, 0..1 from the top
    float fine;     // rays each way in a pixel, 1..3
    vec4 accent;
    vec4 deep;
    // How many clusters, crystals in each, planes of one, steps up a range.
    // Given from outside, or the driver unrolls every loop and takes seconds
    // over it the first time.
    vec4 many;
};

float hash11(float p) { p = fract(p * 0.1031); p *= p + 33.33; p *= p + p; return fract(p); }
float hash21(vec2 p) {
    vec3 p3 = fract(vec3(p.xyx) * 0.1031);
    p3 += dot(p3, p3.yzx + 33.33);
    return fract((p3.x + p3.y) * p3.z);
}
float hash31(vec3 p) {
    p = fract(p * 0.1031);
    p += dot(p, p.zyx + 31.32);
    return fract((p.x + p.y) * p.z);
}
float noise(vec2 p) {
    vec2 i = floor(p), f = fract(p);
    vec2 u = f * f * (3.0 - 2.0 * f);
    return mix(mix(hash21(i), hash21(i + vec2(1.0, 0.0)), u.x),
               mix(hash21(i + vec2(0.0, 1.0)), hash21(i + vec2(1.0, 1.0)), u.x), u.y);
}
float noise3(vec3 p) {
    vec3 i = floor(p), f = fract(p);
    vec3 u = f * f * (3.0 - 2.0 * f);
    return mix(mix(mix(hash31(i), hash31(i + vec3(1.0, 0.0, 0.0)), u.x), mix(hash31(i + vec3(0.0, 1.0, 0.0)), hash31(i + vec3(1.0, 1.0, 0.0)), u.x), u.y),
               mix(mix(hash31(i + vec3(0.0, 0.0, 1.0)), hash31(i + vec3(1.0, 0.0, 1.0)), u.x), mix(hash31(i + vec3(0.0, 1.0, 1.0)), hash31(i + vec3(1.0, 1.0, 1.0)), u.x), u.y), u.z);
}
float fbm(vec2 p) {
    float v = 0.0, a = 0.5;
    for (int i = 0; i < 5; i++) {
        v += a * noise(p);
        p = mat2(1.6, 1.2, -1.2, 1.6) * p + 7.3;
        a *= 0.5;
    }
    return v;
}

const vec3 LIGHT = vec3(0.12, 0.62, 0.775);     // the glow behind the middle

// What a ray that leaves the ice sees: night, the aurora's bands, the glow.
vec3 sky(vec3 d) {
    vec3 ice = vec3(0.55, 0.84, 0.98);
    float u = d.y;
    vec3 c = mix(vec3(0.035, 0.075, 0.13), vec3(0.012, 0.028, 0.060), clamp(u, 0.0, 1.0));
    float band = noise(vec2(d.x * 3.2 + 2.0, u * 2.0)) * smoothstep(0.02, 0.30, u) * smoothstep(1.0, 0.45, u);
    c += mix(vec3(0.10, 0.62, 0.50), mix(vec3(0.16, 0.42, 0.75), accent.rgb, 0.25), noise(vec2(d.x * 2.0, 7.0))) * band * 0.95;
    c += ice * pow(max(0.0, dot(d, LIGHT)), 10.0) * 0.85;
    c += vec3(1.0) * pow(max(0.0, dot(d, normalize(vec3(-0.55, 0.62, -0.35)))), 60.0) * 1.3;
    c += vec3(1.0) * pow(max(0.0, dot(d, normalize(vec3(0.70, 0.45, -0.40)))), 90.0) * 1.0;
    // Snow light from below.
    c += vec3(0.10, 0.19, 0.27) * smoothstep(0.05, -0.7, u);
    return c;
}

// Where a cluster stands and how large it is: hand placed, so that neither
// side repeats the other. x is a share of what is seen at that depth.
vec4 clusterOf(int n) {
    if (n == 0) return vec4(-0.93, 4.2, 1.16, 0.55);
    if (n == 1) return vec4(-0.66, 5.6, 0.86, 0.75);
    if (n == 2) return vec4(-0.80, 3.0, 0.36, 1.10);
    if (n == 3) return vec4(-0.44, 8.2, 0.60, 0.95);
    if (n == 4) return vec4(0.97, 5.0, 1.30, 0.45);
    if (n == 5) return vec4(0.76, 3.7, 0.60, 0.95);
    if (n == 6) return vec4(0.60, 7.0, 1.00, 0.65);
    if (n == 7) return vec4(0.50, 3.3, 0.20, 1.30);
    if (n == 8) return vec4(-0.52, 3.5, 0.19, 1.40);
    if (n == 9) return vec4(-0.98, 7.4, 1.25, 0.70);
    if (n == 10) return vec4(0.90, 9.5, 1.20, 0.85);
    return vec4(0.34, 9.8, 0.42, 1.20);
}

struct Hit { float t; float far; vec3 n; vec3 p; float edge; float id; float up; };

// Side k of a crystal's prism, or of its point.
void planeOf(float id, int k, vec3 u, vec3 v, vec3 w, float r, vec3 tip, out vec3 n, out float d, vec3 base) {
    float f = float(k), kk = f > 5.5 ? f - 6.0 : f;
    float a = (kk + 0.36 * (hash11(id * 7.0 + kk * 3.1) - 0.5)) * 1.0471976 + hash11(id * 3.7) * 6.28;
    vec3 s = cos(a) * u + sin(a) * v;
    float rr = r * (0.72 + 0.52 * hash11(id * 11.0 + kk * 5.3));
    if (f < 5.5) {
        n = normalize(s + w * 0.045);
        d = dot(n, base + s * rr);
    } else {
        float slope = 0.34 + 0.34 * hash11(id * 5.0 + kk * 2.7);
        n = normalize(s + w * slope);
        d = dot(n, tip);
    }
}

void shapeOf(int c, int e, out vec3 base, out vec3 u, out vec3 v, out vec3 w, out vec3 tip, out float r, out float tall) {
    vec4 cl = clusterOf(c);
    float id = float(c) * 13.0 + float(e) + 1.0;
    vec3 root_ = vec3(cl.x * size.x / size.y * 0.5 / 1.1 * cl.y, 0.0, cl.y);
    float h1 = hash11(id * 1.7), h2 = hash11(id * 2.9 + 4.0), h3 = hash11(id * 4.3 + 9.0);
    float first = e == 0 ? 1.0 : 0.0;
    float a = (float(e) + h1 * 0.9) * 1.31 + float(c) * 2.2;
    vec3 out_ = vec3(cos(a), 0.0, sin(a) * 0.8);
    tall = cl.z * mix(0.30 + 0.90 * h2 * h2, 1.55, first);
    vec3 lean = vec3(hash11(id + 31.0) - 0.5, 0.0, hash11(id + 37.0) - 0.5) * 0.30;
    w = normalize(vec3(0.0, 1.0, 0.0) + out_ * cl.w * mix(0.28 + 0.62 * h3, 0.08, first) + lean);
    r = tall * mix(0.075 + 0.085 * h1, 0.095 + 0.035 * h3, first);
    base = root_ + out_ * cl.z * mix(0.10 + 0.17 * h2, 0.0, first) - vec3(0.0, 0.12, 0.0);
    u = normalize(cross(w, vec3(0.13, 0.1, 1.0)));
    v = cross(w, u);
    tip = base + w * tall + (u * (h2 - 0.5) + v * (h3 - 0.5)) * r * 1.1;
}

Hit trace(vec3 ro, vec3 rd, float from, float skip) {
    Hit h;
    h.t = 1e4; h.far = 1e4; h.n = vec3(0.0); h.p = vec3(0.0); h.edge = 1.0; h.id = -1.0; h.up = 0.0;
    float reach = size.x / size.y * 0.5 / 1.1;
    for (int c = 0; c < int(many.x); c++) {
        vec4 cl = clusterOf(c);
        vec3 root_ = vec3(cl.x * reach * cl.y, 0.0, cl.y);
        // Past the whole cluster?
        vec3 mid = root_ + vec3(0.0, cl.z * 1.1, 0.0);
        vec3 toMid = mid - ro;
        float near = length(toMid - rd * dot(toMid, rd));
        if (near > cl.z * 2.0 + 0.25)
            continue;
        for (int e = 0; e < int(many.y); e++) {
            float id = float(c) * 13.0 + float(e) + 1.0;
            if (id == skip)
                continue;
            vec3 base, u, v, w, tip; float r, tall;
            shapeOf(c, e, base, u, v, w, tip, r, tall);
            // Past this one? (the ray's distance from its axis)
            vec3 x = cross(rd, w);
            float axis = abs(dot(base - ro, x)) / max(length(x), 1e-4);
            if (axis > r * 1.6)
                continue;
            float t0 = -1e4, t1 = 1e4;
            vec3 n0 = vec3(0.0);
            bool miss = false;
            for (int k = 0; k < int(many.z); k++) {
                vec3 n; float d;
                planeOf(id, k, u, v, w, r, tip, n, d, base);
                float den = dot(n, rd), dist = d - dot(n, ro);
                if (abs(den) < 1e-5) {
                    if (dist < 0.0) miss = true;
                    continue;
                }
                float t = dist / den;
                if (den < 0.0) {
                    if (t > t0) { t0 = t; n0 = n; }
                } else
                    t1 = min(t1, t);
            }
            if (miss || t0 >= t1 || t0 < from || t0 > h.t)
                continue;
            vec3 p = ro + rd * t0;
            if (p.y < -0.02)
                continue;
            h.t = t0; h.far = t1; h.n = n0; h.p = p; h.id = id;
            h.up = clamp(dot(p - base, w) / tall, 0.0, 1.0);
            // To the nearest arris of the face it went in by.
            float edge = 1e3;
            for (int k = 0; k < int(many.z); k++) {
                vec3 n; float d;
                planeOf(id, k, u, v, w, r, tip, n, d, base);
                float s = sqrt(max(1e-4, 1.0 - sq(dot(n, n0))));
                if (s > 0.05)
                    edge = min(edge, (d - dot(n, p)) / s);
            }
            h.edge = edge;
        }
    }
    return h;
}

// The light a crystal sends to the eye, and in `pass` how much of what lies
// behind it comes through.
vec3 iceOf(Hit h, vec3 rd, out vec3 pass) {
    vec3 n = h.n;
    // Faces are never quite flat.
    vec3 g = h.p * 9.0 + h.id * 3.0;
    n = normalize(n + 0.085 * (vec3(noise3(g), noise3(g + 9.0), noise3(g + 17.0)) - 0.5));
    float ndv = max(0.0, -dot(n, rd));
    float fres = 0.035 + 0.965 * pow(clamp(1.0 - ndv, 0.0, 1.0), 5.0);
    vec3 in_ = refract(rd, n, 1.0 / 1.31);
    // Across to the face behind, and out by it.
    float c0 = floor((h.id - 1.0) / 13.0);
    vec3 base, u, v, w, tip; float r, tall;
    shapeOf(int(c0 + 0.5), int(h.id - 1.0 - c0 * 13.0 + 0.5), base, u, v, w, tip, r, tall);
    float thick = 1e3, second = 1e3;
    vec3 nb = -n;
    for (int k = 0; k < int(many.z); k++) {
        vec3 m; float d;
        planeOf(h.id, k, u, v, w, r, tip, m, d, base);
        float den = dot(m, in_);
        if (den > 1e-4) {
            float s = (d - dot(m, h.p)) / den;
            if (s < thick) { second = thick; thick = s; nb = m; } else second = min(second, s);
        }
    }
    thick = clamp(thick, 0.0, 1.2);
    vec3 pb = (h.p + in_ * thick) * 7.0 + h.id;
    nb = normalize(nb + 0.16 * (vec3(noise3(pb), noise3(pb + 9.0), noise3(pb + 17.0)) - 0.5));
    vec3 out_ = refract(in_, -nb, 1.31);
    // Past the critical angle the face behind is a mirror.
    if (dot(out_, out_) < 0.01)
        out_ = normalize(reflect(in_, -nb) + vec3(0.0, 0.05, 0.0));
    vec3 through = sky(out_) * 0.95;
    // The arrises behind, seen through it.
    through += vec3(0.55, 0.80, 0.95) * smoothstep(0.045, 0.0, second - thick) * 0.42;
    vec3 kept = exp(-vec3(1.55, 0.62, 0.34) * thick * 1.9);
    through *= kept;
    pass = kept * 0.45;
    // Veils, bubbles and the sheets of old cracks inside.
    float milk = 0.0, sheet = 0.0;
    for (int i = 0; i < int(many.y); i++) {
        vec3 p = h.p + in_ * thick * (float(i) + 0.5) / 7.0;
        float m = noise3(p * vec3(5.0, 1.8, 5.0) + h.id);
        milk += smoothstep(0.52, 0.95, m);
        float s = noise3(p * vec3(3.4, 2.1, 3.4) + h.id * 1.7);
        sheet += exp(-abs(s - 0.5) * 95.0) * smoothstep(0.35, 0.65, noise3(p * 7.0));
        milk += 0.45 * step(0.955, hash31(floor(p * 95.0)));
    }
    float light = 0.30 + 0.70 * max(0.0, dot(n, LIGHT)) + 0.55 * h.up;
    vec3 blue = mix(vec3(0.30, 0.62, 0.86), accent.rgb, 0.10 * step(accent.r, accent.b));
    vec3 c = through;
    c += mix(blue, vec3(0.92, 0.98, 1.0), 0.45) * milk / 7.0 * 0.62 * light;
    c += vec3(0.75, 0.93, 1.0) * sheet / 7.0 * 1.5 * light;
    c += blue * (0.035 + 0.16 * smoothstep(0.35, 1.0, h.up)) * light;
    // Mirror of the sky, and the arris: worn, bright, broken here and there.
    c = mix(c, sky(reflect(rd, n)) * 1.25, clamp(fres * 1.6, 0.0, 1.0));
    pass *= 1.0 - clamp(fres * 1.6, 0.0, 1.0);
    float worn = 0.35 + 0.65 * noise3(h.p * 26.0);
    float wide = 0.0022 * h.t;
    c += vec3(0.80, 0.95, 1.0) * (smoothstep(wide, 0.0, h.edge) * 0.75 + exp(-h.edge / (wide * 5.0)) * 0.13) * worn * (0.4 + 0.8 * light);
    // Rime at the foot, snow on what looks up.
    float rime = smoothstep(0.42, 0.0, h.p.y) * (0.45 + 0.55 * noise3(h.p * 14.0));
    float cap = smoothstep(0.50, 0.75, n.y + 0.30 * (noise3(h.p * 11.0) - 0.5));
    vec3 snow = vec3(0.52, 0.68, 0.82) * (0.40 + 0.75 * max(0.0, dot(n, LIGHT)));
    float white = clamp(rime * 0.55 + cap * 0.70, 0.0, 0.9);
    pass *= 1.0 - white;
    return mix(c, snow, white);
}

// How high a range stands at x, and beyond (y goes into its flank).
float crest(vec2 p) {
    float n = 0.0, a = 0.52, w = 1.0, keep = 1.0;
    for (int i = 0; i < 8; i++) {
        float s = 1.0 - abs(noise(p * w + float(i) * 5.1) * 2.0 - 1.0);
        s *= s;
        n += a * s * keep;
        keep = clamp(s * 1.7, 0.0, 1.0);
        w *= 2.09; a *= 0.5;
    }
    return n;
}
float rise(float x, float z, float f, float env0) {
    vec2 p = vec2(x * (2.3 - 0.5 * f) + f * 11.3, z * 1.15 + f * 5.0);
    return crest(p) * env0 * (1.0 - 0.30 * f) * sin(min(z * 1.9, 1.0) * 1.5708) * 1.65 - z * 0.012;
}
// A range of mountains at the horizon: a field of heights seen from the lake.
vec4 range(vec2 q, float f) {
    vec4 o = vec4(0.0);
    float env0 = 0.045 + 0.165 * smoothstep(0.22, 0.95, abs(q.x + 0.06 * (f - 1.0)));
    // From the near foot back to the crest, then closer to where it was met.
    float lo = 0.0, hi = -1.0;
    for (int i = 0; i < int(many.w); i++) {
        float z = float(i) / (many.w - 1.0);
        if (hi < 0.0 && rise(q.x, z, f, env0) > q.y)
            hi = z;
        else if (hi < 0.0)
            lo = z;
    }
    if (hi >= 0.0) {
        for (int i = 0; i < 6; i++) {
            float z = 0.5 * (lo + hi);
            if (rise(q.x, z, f, env0) > q.y) hi = z; else lo = z;
        }
        vec2 p = vec2(q.x * (2.3 - 0.5 * f) + f * 11.3, hi * 1.15 + f * 5.0);
        {
            float e = 0.012;
            float hx = crest(p + vec2(e, 0.0)) - crest(p - vec2(e, 0.0));
            float hz = crest(p + vec2(0.0, e)) - crest(p - vec2(0.0, e));
            vec3 n = normalize(vec3(-hx * 7.0, 1.0, -hz * 7.0));
            float day = max(0.0, dot(n, normalize(vec3(mix(0.75, -0.75, smoothstep(-0.25, 0.25, q.x)), 0.55, -0.35))));
            float steep = 1.0 - n.y;
            float rock = smoothstep(0.42, 0.72, steep + 0.22 * (fbm(p * 34.0) - 0.5));
            vec3 snow = mix(vec3(0.045, 0.085, 0.140), vec3(0.50, 0.66, 0.80), day * day * 1.15);
            vec3 c = mix(snow, vec3(0.020, 0.034, 0.056) + 0.07 * day, rock * 0.85);
            vec3 haze = vec3(0.095, 0.165, 0.235);
            c = mix(c, haze, clamp(0.60 - 0.24 * f + 0.60 * smoothstep(0.055, 0.0, q.y), 0.0, 0.95));
            return vec4(c, 1.0);
        }
    }
    return o;
}

vec4 look(vec2 px) {
    vec2 q = vec2((px.x - 0.5 * size.x) / size.y, line - px.y / size.y);   // y up from the horizon
    vec3 ro = vec3(0.0, 1.0, 0.0), rd = normalize(vec3(q.x, q.y, 1.1));
    vec4 o = vec4(0.0);
    float down = 1e4;
    // The second ray: what the lake mirrors, or what stands behind a crystal.
    vec3 ro2 = ro, rd2 = rd, wet = vec3(0.0);
    bool lake = false;
    float drift = 0.0, haze = 0.0;

    if (q.y > 0.0) {
        for (int i = 0; i < int(many.y * 0.5); i++) {
            vec4 r = range(q, float(i));
            o = r + o * (1.0 - r.a);
        }
    } else {
        // The lake: black ice, cracks in it, snow blown over it.
        down = ro.y / -rd.y;
        vec3 p = ro + rd * down;
        vec2 g = p.xz;
        float soft = clamp(down * 0.011, 0.0, 1.0);
        drift = smoothstep(0.50, 0.74, fbm(g * vec2(0.55, 1.05) + 3.0) + 0.17 * smoothstep(0.30, 0.95, abs(q.x)));
        vec3 c = mix(vec3(0.012, 0.030, 0.052), vec3(0.030, 0.075, 0.115), noise(g * 0.9));
        float cracks = 0.0;
        for (int i = 0; i < 3; i++) {
            float f = float(i), z = 0.75 + f * 1.15;
            vec2 w = g * z + (vec2(noise(g * z * 1.6 + f), noise(g * z * 1.6 + 7.0 + f)) - 0.5) * 0.85;
            float d = abs(noise(w + f * 13.0) - 0.5) / z;
            float thin = 0.0035 + 0.0035 * down;
            cracks += smoothstep(thin, 0.0, d) * (0.75 - 0.2 * f) + exp(-d * 30.0) * 0.10;
            // Under the surface the crack goes on, paler.
            float d2 = abs(noise(w + f * 13.0 + vec2(0.0, 0.055)) - 0.5) / z;
            cracks += exp(-d2 * 70.0) * 0.16;
        }
        c += vec3(0.42, 0.68, 0.84) * cracks * 0.42 * (1.0 - drift) * exp(-down * 0.10);
        // The crystals upside down in it.
        vec3 bump = normalize(vec3((noise(g * 7.0) - 0.5) * 0.035, 1.0, (noise(g * 7.0 + 5.0) - 0.5) * 0.035));
        float fres = 0.10 + 0.90 * qu(1.0 - max(0.0, -rd.y));
        lake = true;
        ro2 = p + vec3(0.0, 0.002, 0.0);
        rd2 = reflect(rd, bump);
        vec3 snow = vec3(0.20, 0.31, 0.42) * (0.65 + 0.55 * fbm(g * 6.0)) * (0.7 + 0.6 * exp(-abs(q.x) * 2.0));
        c = mix(c, snow, drift * 0.72);
        c += vec3(0.75, 0.92, 1.0) * step(0.9975, hash21(floor(g * 130.0))) * drift * 0.5 * exp(-down * 0.25);
        haze = smoothstep(0.075, 0.0, -q.y);
        c = mix(c, vec3(0.095, 0.165, 0.235), haze * 0.85);
        wet = vec3(fres * 0.80 * (1.0 - drift * 0.85) * (1.0 - drift * 0.72) * (1.0 - haze * 0.85));
        float a = mix(0.70, 1.0, max(drift, haze));
        o = vec4(c * mix(0.9, 1.0, a), a);
    }

    // The crystals, and what stands behind each: one loop for both rays, since
    // every copy of the tracing costs the driver a second when it is first read.
    vec3 front = vec3(0.0), through = vec3(0.0);
    bool hit = false;
    float far_ = 0.0, foot = 0.0, skip = -1.0;
    for (int j = 0; j < int(many.y * 0.3); j++) {
        Hit h = trace(ro, rd, j == 0 ? 0.0 : 0.01, skip);
        bool on = h.id > 0.0 && (j > 0 || h.t < down + 0.05);
        if (!on && (j > 0 || !lake))
            break;
        vec3 pass = vec3(0.0), c = vec3(0.0);
        if (on)
            c = iceOf(h, rd, pass);
        if (j > 0) {
            if (hit)
                o = vec4(c + pass * 0.6 * (o.rgb + (1.0 - o.a) * sky(rd)), 1.0);
            else {
                o.rgb += c * wet * exp(-h.t * 0.10);
                o.a = 1.0;
            }
        } else if (on) {
            front = c; through = pass;
            far_ = h.t; foot = h.p.y; skip = h.id;
            hit = true;
            ro = h.p;
            rd = normalize(rd + (refract(rd, h.n, 1.0 / 1.31) - rd) * 0.7);
        } else {
            ro = ro2; rd = rd2;
        }
    }
    if (hit) {
        vec3 c = front + through * (o.rgb + (1.0 - o.a) * sky(rd));
        // The farther ones stand in the haze.
        c = mix(c, vec3(0.095, 0.165, 0.235), clamp((far_ - 4.0) * 0.075, 0.0, 0.45));
        c += vec3(0.10, 0.17, 0.23) * smoothstep(0.35, 0.0, foot) * 0.5;
        o = vec4(c, 1.0);
    }
    return o;
}

void main() {
    vec2 px = qt_TexCoord0 * size;
    vec4 c = vec4(0.0);
    float n = clamp(floor(fine + 0.5), 1.0, 3.0);
    for (int y = 0; y < int(n); y++)
        for (int x = 0; x < int(n); x++) {
            vec4 s = look(px + (vec2(float(x), float(y)) + 0.5) / n - 0.5);
            // Bright grains must not win over their neighbours.
            s.rgb = s.rgb / (1.0 + max(s.r, max(s.g, s.b)) * 0.35);
            c += s;
        }
    c /= n * n;
    c.rgb = pow(max(c.rgb, vec3(0.0)), vec3(0.86)) * 1.12;
    fragColor = min(c, vec4(1.0)) * qt_Opacity;
}
