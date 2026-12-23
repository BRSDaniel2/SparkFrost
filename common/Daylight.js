.pragma library

// Sunrise and sunset in local hours for a place and a day, computed here (no
// network). Good to a few minutes, which is what a bar can show.
function hours(date, latitude, longitude) {
    const n = Math.floor((date - new Date(date.getFullYear(), 0, 0)) / 86400000);
    const phi = latitude * Math.PI / 180;
    const decl = 0.409 * Math.sin(2 * Math.PI / 365 * n - 1.39);
    const c = (Math.sin(-0.0145) - Math.sin(phi) * Math.sin(decl)) / (Math.cos(phi) * Math.cos(decl));
    const b = 2 * Math.PI * (n - 81) / 364;
    const eot = 9.87 * Math.sin(2 * b) - 7.53 * Math.cos(b) - 1.5 * Math.sin(b);
    const noon = 12 - longitude / 15 - eot / 60 - date.getTimezoneOffset() / 60;
    // Days without a sunrise, or a place in another time zone than the
    // clock's: an even day.
    if (!(Math.abs(c) < 1) || Math.abs(noon - 12) > 4)
        return { rise: 6, set: 18 };
    const half = Math.acos(c) * 12 / Math.PI;
    return { rise: noon - half, set: noon + half };
}

// Where the year is, 0..4 from the first of March: 0..1 spring, 1..2 summer,
// 2..3 autumn, 3..4 winter; half a year off south of the equator.
function year(date, latitude) {
    const y = date.getFullYear(), m = date.getMonth();
    const at = ((m + 10) % 12) + (date.getDate() - 1) / new Date(y, m + 1, 0).getDate();
    return (at / 3 + (latitude < 0 ? 2 : 0)) % 4;
}
// How much of each season shows, spring first; one gives way to the next
// over about eleven days.
function seasons(at) {
    const out = [0, 0, 0, 0], a = ((at % 4) + 4) % 4, i = Math.floor(a), k = a - i, e = 0.06;
    const soft = x => x * x * (3 - 2 * x);
    const into = k < e ? soft(0.5 + k / e / 2) : (k > 1 - e ? soft(0.5 + (1 - k) / e / 2) : 1);
    out[i] = into;
    out[(i + (k < 0.5 ? 3 : 1)) % 4] = 1 - into;
    return out;
}
