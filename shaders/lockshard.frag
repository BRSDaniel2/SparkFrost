#version 440
// One splinter of the lock screen: its piece of the picture, with light in
// its edges and a gleam as it turns. Output is premultiplied.

layout(location = 0) in vec2 place;
layout(location = 1) in vec2 state;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    vec2 full;      // px, the screen
    vec2 origin;    // px, where this piece's quad starts
    vec2 quad;      // px, its size
    vec2 cell;      // px, one cell of the net of cracks
    vec2 id;        // which cell
    vec2 hit;       // px, where it was struck
    float unit;
    float at;       // seconds since the strike
    vec4 accent;
};

// A cell's own point; the pane breaks along the lines halfway between them.
float hash21(vec2 p) {
    vec3 p3 = fract(vec3(p.xyx) * 0.1031);
    p3 += dot(p3, p3.yzx + 33.33);
    return fract((p3.x + p3.y) * p3.z);
}
vec2 seedOf(vec2 i) { return (i + 0.5 + 0.40 * (vec2(hash21(i + 3.1), hash21(i + 17.7)) * 2.0 - 1.0)) * cell; }
// When a place starts to fly: the blow runs outward.
float startOf(vec2 s) { return 0.34 + length((s - hit) / unit) * 0.34; }
layout(binding = 1) uniform sampler2D source;

void main() {
    vec2 mine = seedOf(id);
    float d0 = length(place - mine), rim = 1e5;
    for (int y = -2; y <= 2; y++) {
        for (int x = -2; x <= 2; x++) {
            if (x == 0 && y == 0)
                continue;
            vec2 o = seedOf(id + vec2(float(x), float(y)));
            rim = min(rim, dot(0.5 * (mine + o) - place, normalize(o - mine)));
        }
    }
    float loose = clamp((at - startOf(mine)) * 5.0, 0.0, 1.0);
    // Over the seams while it is whole, so that none shows.
    float in_ = clamp(rim + mix(1.6, 0.5, loose), 0.0, 1.0);
    if (in_ <= 0.0 || place.x < 0.0 || place.y < 0.0 || place.x > full.x || place.y > full.y) {
        fragColor = vec4(0.0);
        return;
    }
    vec3 c = texture(source, place / full).rgb;
    // The cracks run out ahead of the flight, thinner the farther.
    float reach = length((place - hit) / unit);
    float cracked = smoothstep(0.0, 0.06, at * 3.4 - reach);
    vec3 ice = mix(accent.rgb, vec3(0.88, 0.97, 1.0), 0.6);
    // Ice stays ice under a warm accent.
    ice = mix(ice, vec3(0.72, 0.91, 1.0), 0.85 * step(accent.b, accent.r));
    c += ice * cracked * (exp(-rim * 0.9) * 0.95 + exp(-rim * 0.10) * 0.16 * (1.0 + loose));
    // A bevel, and the gleam of a turning pane.
    float gleam = pow(max(0.0, 1.0 - abs(state.x - 0.35 + (place.x - mine.x + place.y - mine.y) / unit) * 2.2), 3.0);
    c = c * (1.0 + 0.7 * state.x * loose) + ice * gleam * 0.55 * loose;
    float a = in_ * (1.0 - state.y);
    fragColor = vec4(c, 1.0) * a * qt_Opacity;
}
