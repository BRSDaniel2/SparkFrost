.pragma library

// The equalizer's presets, in the order they are offered: music, then one
// per kind of game, then "custom", which is yours and always last. Gains in
// dB for the ten bands at 31, 63, 125, 250, 500, 1k, 2k, 4k, 8k, 16k Hz.
// Why each game curve looks the way it does: docs/egalizator-jocuri.md.
const frequencies = [31, 63, 125, 250, 500, 1000, 2000, 4000, 8000, 16000];

const presets = [
    { key: "flat", group: "music", gains: [0, 0, 0, 0, 0, 0, 0, 0, 0, 0] },
    { key: "bass", group: "music", gains: [6, 5, 4, 2, 0, 0, 0, 0, 0, 0] },
    { key: "treble", group: "music", gains: [0, 0, 0, 0, 0, 1, 2, 4, 5, 6] },
    { key: "vocal", group: "music", gains: [-2, -1, 0, 2, 4, 4, 3, 1, 0, -1] },
    { key: "pop", group: "music", gains: [-1, 1, 3, 4, 3, 0, -1, -1, 1, 2] },
    { key: "rock", group: "music", gains: [4, 3, 2, 0, -1, -1, 1, 2, 3, 4] },
    { key: "jazz", group: "music", gains: [3, 2, 1, 2, -1, -1, 0, 1, 2, 3] },
    { key: "classic", group: "music", gains: [4, 3, 2, 1, -1, -1, 0, 2, 3, 4] },

    { key: "shooter", group: "game", gains: [-5, -3, -2, -1, 0, 1, 3, 4, 1, 0] },
    { key: "moba", group: "game", gains: [-2, -1, -1, 0, 0, 1, 2, 2, 0, 0] },
    { key: "rpg", group: "game", gains: [3, 3, 2, 1, 0, 0, 0, 1, 2, 1] },
    { key: "racing", group: "game", gains: [0, 0, 0, 0, 0, 1, 2, 1, 0, 0] },
    { key: "horror", group: "game", gains: [1, 1, 0, 0, 0, 1, 2, 2, 1, 0] },
    { key: "fighting", group: "game", gains: [0, 0, 0, 0, 0, 0, 0, 0, 0, 0] },
    { key: "rhythm", group: "game", gains: [0, 0, 0, 0, 0, 0, 0, 0, 0, 0] },
    { key: "mmo", group: "game", gains: [1, 1, 0, 0, 0, 1, 1, 1, 0, -1] },
    { key: "strategy", group: "game", gains: [-2, -1, -1, 0, 0, 1, 2, 1, 0, 0] },
    { key: "survival", group: "game", gains: [-3, -2, -1, 0, 0, 1, 3, 3, 1, 0] },
    { key: "voice", group: "game", gains: [-6, -4, -2, -1, 0, 1, 3, 2, 0, 0] },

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

// The attenuation that keeps the loudest boost from clipping: the largest
// positive gain, as a negative pre-amp in dB.
function preampDb(gains) {
    let top = 0;
    for (const g of gains)
        top = Math.max(top, Number(g) || 0);
    return -top;
}
