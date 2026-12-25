.pragma library
// What a player calls a song, as a lyrics service knows it.

// "(Official Video)", "[4K]", "| Lyrics" and the like are not in the name.
var EXTRA = /\s*[(\[【][^)\]】]*(official|video|audio|lyrics?|visuali[sz]er|remaster(ed)?|hd|hq|4k|mv|m\/v|clip|oficial|versuri|live at|explicit|prod\.?)[^)\]】]*[)\]】]/ig;

function clean(title) {
    return String(title || "").replace(EXTRA, "").replace(/\s+[|｜]\s.*$/, "").replace(/\s+-\s+(\d{4}\s+)?remaster(ed)?(\s+\d{4})?$/i, "").replace(/\s*[(\[]?\b(feat|ft)\.?\s[^)\]]*[)\]]?/i, "").replace(/\s+/g, " ").trim();
}
function artist(name) {
    return String(name || "").replace(/\s*-\s*Topic$/i, "").replace(/VEVO$/, "").split(/\s*[,;]\s*|\s+(?:feat|ft)\.?\s+/i)[0].trim();
}
// The title and artist pairs to ask for, the likeliest first. A video says
// "Artist - Title" and gives the channel for the artist.
function pairs(title, by, web) {
    const t = clean(title), a = artist(by), out = [];
    const cut = t.match(/^(.+?)\s+[-–—]\s+(.+)$/);
    if (web && cut)
        out.push([cut[2], artist(cut[1])]);
    out.push([t, a]);
    return out.filter(function (p, i) { return p[0] !== "" && (i > 0 || p[1] !== "" || out.length === 1); });
}
// Sites that play songs, where a title is a song's.
function musicSite(site) {
    return /(^|\.)(music\.youtube|soundcloud|spotify|deezer|tidal|bandcamp|qobuz|music\.apple|music\.amazon)\./.test(String(site || "") + ".");
}
// The last line that has begun; -1 before the first.
function lineAt(lines, ms) {
    let lo = 0, hi = lines.length;
    while (lo < hi) {
        const mid = (lo + hi) >> 1;
        if (lines[mid][0] <= ms)
            lo = mid + 1;
        else
            hi = mid;
    }
    return lo - 1;
}
