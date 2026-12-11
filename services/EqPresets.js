.pragma library

// The equalizer's presets, in the order they are offered: music, then one
// per kind of game, then "custom", which is yours and always last. Gains in
// dB for the ten bands at 31, 63, 125, 250, 500, 1k, 2k, 4k, 8k, 16k Hz.
// Why each curve looks the way it does: docs/egalizator-jocuri.md.
//
// The bands overlap (Q 1.0), so what you hear is their sum, not the sliders:
// two neighbours at +4 dB give about +5 dB between them. The presets are
// drawn on that sum, and everything below (the pre-amp, the curve on the
// page) works on it, with the filters exactly as PipeWire computes them.
const frequencies = [31, 63, 125, 250, 500, 1000, 2000, 4000, 8000, 16000];

const presets = [
    { key: "flat", group: "music", gains: [0, 0, 0, 0, 0, 0, 0, 0, 0, 0] },
    { key: "bass", group: "music", gains: [4, 4.5, 2, 0.5, 0, 0, 0, 0, 0, 0] },
    { key: "treble", group: "music", gains: [0, 0, 0, 0, 0, 0, 0.5, 1.5, 3.5, 5] },
    { key: "vocal", group: "music", gains: [-2, -2, -1, 0, 0.5, 2, 2.5, 1.5, 0, -0.5] },
    { key: "pop", group: "music", gains: [-0.5, 1, 1, 0.5, 1, 2.5, 2.5, 1, 0, 0] },
    { key: "rock", group: "music", gains: [3, 3.5, 2, -0.5, -1.5, -0.5, 1, 2, 3, 3] },
    { key: "jazz", group: "music", gains: [2, 2.5, 2, 1, -0.5, -1, 0, 1, 2, 2.5] },
    { key: "classic", group: "music", gains: [3, 2.5, 1, 0, 0, -1, -1, -0.5, 0.5, 1.5] },

    { key: "shooter", group: "game", gains: [-8, -3, -1, 0, 0, 0.5, 2, 3, 2, 0] },
    { key: "moba", group: "game", gains: [0, 1, 0, -1, -0.5, 0, 1, 1.5, 2.5, 2] },
    { key: "rpg", group: "game", gains: [3, 3, 2, 1, 0, 0, 0, 1, 2, 1] },
    { key: "racing", group: "game", gains: [-1, 0, 1, 1.5, 1, 1.5, 1, 1, 0.5, 0] },
    { key: "horror", group: "game", gains: [1, 2, 1, 0, 0, 1, 2, 2, 1.5, 0] },
    { key: "fighting", group: "game", gains: [0, 0, 0, 0, 0, 0, 0, 0, 0, 0] },
    { key: "rhythm", group: "game", gains: [0, 0, 0, 0, 0, 0, 0, 0, 0, 0] },
    { key: "mmo", group: "game", gains: [1, 2, 0.5, -1, 0, 0, 0.5, 1, 1, 0] },
    { key: "strategy", group: "game", gains: [0, 1, 0, -1, 0, 0.5, 1.5, 1.5, 1, 0] },
    { key: "survival", group: "game", gains: [-4, -2, -0.5, 0.5, 1, 0.5, 1.5, 2, 2, 0.5] },
    { key: "voice", group: "game", gains: [-12, -4, -2, -1, 0, 1, 3, 3, 1, 0] },

    { key: "custom", group: "custom", gains: null }
];

// Keys that older versions saved, and what they are now: the competitive,
// battle royale, tactical and hero shooter curves became one.
const renamed = {
    competitive: "shooter",
    battleRoyale: "shooter",
    tactical: "shooter",
    hero: "shooter"
};

function current(key) {
    return renamed[key] ?? key;
}

function byKey(key) {
    const k = current(key);
    return presets.find(p => p.key === k) ?? null;
}

function inGroup(group) {
    return presets.filter(p => p.group === group);
}

// ── What the bands do together

// The filters as the EQ runs them: a low shelf at 31 Hz and a high shelf at
// 16 kHz (Q 0.7), peaks between (Q 1.0), at 48 kHz.
const rate = 48000;
const shelfQ = 0.7;
const peakQ = 1.0;

function kindOf(i) {
    return i === 0 ? "bq_lowshelf" : (i === 9 ? "bq_highshelf" : "bq_peaking");
}
function qOf(i) {
    return (i === 0 || i === 9) ? shelfQ : peakQ;
}

// One band's biquad, normalized ([b0, b1, b2, a1, a2]), with the formulas of
// PipeWire's biquad.c.
function coefficients(i, gain) {
    const w = Math.PI * Math.min(1, frequencies[i] * 2 / rate);
    const A = Math.pow(10, (Number(gain) || 0) / 40), c = Math.cos(w), s = Math.sin(w);
    const alpha = s / (2 * qOf(i));
    if (i === 0 || i === 9) {
        const k2 = 2 * Math.sqrt(A) * alpha, p = A + 1, m = A - 1;
        if (i === 0) {
            const a0 = p + m * c + k2;
            return [A * (p - m * c + k2) / a0, 2 * A * (m - p * c) / a0, A * (p - m * c - k2) / a0, -2 * (m + p * c) / a0, (p + m * c - k2) / a0];
        }
        const a0 = p - m * c + k2;
        return [A * (p + m * c + k2) / a0, -2 * A * (m + p * c) / a0, A * (p + m * c - k2) / a0, 2 * (m - p * c) / a0, (p - m * c - k2) / a0];
    }
    const a0 = 1 + alpha / A;
    return [(1 + alpha * A) / a0, -2 * c / a0, (1 - alpha * A) / a0, -2 * c / a0, (1 - alpha / A) / a0];
}

function allCoefficients(gains) {
    const out = [];
    for (let i = 0; i < 10; i++)
        out.push(coefficients(i, gains[i] ?? 0));
    return out;
}

// |H|² of one biquad at a frequency given by cos ω and cos 2ω.
function stage(k, c1, c2) {
    const num = k[0] * k[0] + k[1] * k[1] + k[2] * k[2] + 2 * (k[0] * k[1] + k[1] * k[2]) * c1 + 2 * k[0] * k[2] * c2;
    const den = 1 + k[3] * k[3] + k[4] * k[4] + 2 * (k[3] + k[3] * k[4]) * c1 + 2 * k[4] * c2;
    return num / den;
}
function power(cs, c1, c2) {
    let p = 1;
    for (let i = 0; i < cs.length; i++)
        p *= stage(cs[i], c1, c2);
    return p;
}

// What the ten bands do together, in dB, at each of the frequencies.
function responseDb(gains, freqs) {
    const cs = allCoefficients(gains);
    const out = [];
    for (let j = 0; j < freqs.length; j++) {
        const c1 = Math.cos(2 * Math.PI * freqs[j] / rate);
        out.push(10 * Math.log10(power(cs, c1, 2 * c1 * c1 - 1)));
    }
    return out;
}

// The grid the sum is looked at on: every 1/48 octave from 10 Hz to 20 kHz
// (below 20 Hz too, where the 31 Hz shelf has its whole boost), with the band
// centres on top. Loudness is weighed like LUFS (the K filter of BS.1770) on
// pink noise, which has the same power in every octave, so each point of the
// logarithmic grid from 20 Hz up counts the same before the K filter.
const kWeighting = [
    [1.53512485958697, -2.69169618940638, 1.19839281085285, -1.69065929318241, 0.73248077421585],
    [1.0, -2.0, 1.0, -1.99004745483398, 0.99007225036621]
];
const grid = (() => {
    const pts = [];
    let weight = 0;
    function add(f, counts) {
        const c1 = Math.cos(2 * Math.PI * f / rate), c2 = 2 * c1 * c1 - 1;
        const k = counts ? power(kWeighting, c1, c2) : 0;
        weight += k;
        pts.push({ f: f, c1: c1, c2: c2, k: k });
    }
    for (let i = 0; 10 * Math.pow(2, i / 48) < 20000; i++) {
        const f = 10 * Math.pow(2, i / 48);
        add(f, f >= 20);
    }
    add(20000, true);
    for (const f of frequencies)
        add(f, false);
    return { pts: pts, weight: weight };
})();

// Of a curve: the highest point of the sum (peak, dB), how much louder it
// makes pink noise to the ear (loudness, dB: the change in LUFS), and its
// highest point between 2 and 5 kHz, where boosts tire the ear first.
function analyse(gains) {
    const cs = allCoefficients(gains);
    let peak = 0, sum = 0, presence = -Infinity;
    for (const p of grid.pts) {
        const h = power(cs, p.c1, p.c2);
        const db = 10 * Math.log10(h);
        peak = Math.max(peak, db);
        if (p.f >= 2000 && p.f <= 5000)
            presence = Math.max(presence, db);
        sum += p.k * h;
    }
    return { peak: peak, loudness: 10 * Math.log10(sum / grid.weight), presence: presence };
}

// The pre-amp in front of the bands, in dB. Two jobs, one number: the same
// 6 dB of room for every curve, Flat included, plus what the curve adds in
// loudness, so a preset changes the colour of the sound and not how loud it
// is; and never less than the peak of the sum and half a dB, so nothing
// clips. Rounded down to half a dB.
const headroom = 6;
function preampFrom(a) {
    const need = Math.max(headroom + a.loudness, a.peak + 0.5);
    return -Math.ceil(need * 2 - 1e-6) / 2;
}
function preampDb(gains) {
    return preampFrom(analyse(gains));
}

// Above this much in the 2–5 kHz range, a curve of your own is flagged:
// it is where the ear is most sensitive.
const presenceLimit = 4;
