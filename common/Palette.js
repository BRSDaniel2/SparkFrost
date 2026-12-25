.pragma library
// Colours made to fit each other. All take and give Qt colours.
function chroma(c) {
    return Math.max(c.r, c.g, c.b) - Math.min(c.r, c.g, c.b);
}
function light(c) {
    const f = v => v <= 0.04045 ? v / 12.92 : Math.pow((v + 0.055) / 1.055, 2.4);
    return 0.2126 * f(c.r) + 0.7152 * f(c.g) + 0.0722 * f(c.b);
}
function contrast(a, b) {
    const x = light(a), y = light(b);
    return (Math.max(x, y) + 0.05) / (Math.min(x, y) + 0.05);
}
// Lighter, step by step, until it can be read on `on`.
function legible(c, on, least) {
    let l = c.hslLightness, out = c;
    for (let i = 0; i < 40 && contrast(out, on) < least && l < 1; i++) {
        l = Math.min(1, l + 0.02);
        out = Qt.hsla(Math.max(0, c.hslHue), c.hslHue < 0 ? 0 : c.hslSaturation, l, c.a);
    }
    return out;
}
// Material's roles are pastel. The same hue as strong as `like`; a grey
// picture stays grey.
function vivid(c, like) {
    const k = Math.max(0, Math.min(1, (chroma(c) - 0.03) / 0.15));
    return Qt.hsla(Math.max(0, c.hslHue), like.hslSaturation * k, like.hslLightness, 1);
}
function plane(c) {
    const m = Math.max(c.r, c.g, c.b, 0.001);
    return [(2 * c.r - c.g - c.b) * 0.4082483 / m, (c.g - c.b) * 0.7071068 / m];
}
// What shaders/shift.glsl takes to turn `from` into `to`.
function turn(from, to, which) {
    const a = plane(from), b = plane(to), la = Math.hypot(a[0], a[1]), lb = Math.hypot(b[0], b[1]);
    // The ice as a whole is a little bluer than its accent.
    const by = lb < 0.02 ? 0 : Math.atan2(b[1], b[0]) - (which === 0 ? -2.88 : Math.atan2(a[1], a[0])), s = Math.min(1.5, lb / Math.max(0.05, la));
    return Qt.vector4d(Math.cos(by) * s, Math.sin(by) * s, which, which === 0 ? 1 + 0.6 * Math.min(1, (1 - Math.cos(by)) * 1.2) : 1);
}
// A colour of the shell's own, leaning as `pick` does from `usual`.
function lean(base, pick, usual) {
    if (Qt.colorEqual(pick, usual))
        return base;
    const s = pick.hslHue < 0 ? 0 : Math.min(1, base.hslSaturation * Math.min(1.6, pick.hslSaturation / Math.max(0.05, usual.hslSaturation)));
    return Qt.hsla(Math.max(0, pick.hslHue), s, base.hslLightness, base.a);
}
// A dark plate in the hue of `pick`, as dark as it was.
function plate(base, pick, usual) {
    if (Qt.colorEqual(pick, usual))
        return base;
    return Qt.hsla(Math.max(0, pick.hslHue), pick.hslHue < 0 ? 0 : pick.hslSaturation * 0.5, base.hslLightness, base.a);
}
