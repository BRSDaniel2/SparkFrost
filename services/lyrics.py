#!/usr/bin/env python3
"""The words of one song, as JSON on one line.

    lyrics.py get <cache dir> <own dir> <file or ""> <seconds> <title> <artist> ...
    lyrics.py clear <cache dir>

Looks beside the song's own file, then in <own dir> ("Artist - Title.lrc"),
then in the cache, and only then asks lrclib.net, which is given the title
and the artist and nothing else. More title/artist pairs can follow; they are
tried in turn. Answers {"kind": "synced" | "plain" | "instrumental" | "none" |
"offline", "lines": [[ms, text], ...], "from": "file" | "web"}.
"""

import hashlib
import json
import os
import re
import sys
import time
import unicodedata
import urllib.parse
import urllib.request

KEEP = 300
STAMP = re.compile(r"\[(\d{1,3}):(\d{1,2})(?:[.:](\d{1,3}))?\]")


def parse(text):
    """LRC text as sorted [ms, words]; words without times come out as plain."""
    timed, plain, shift = [], [], 0
    for raw in str(text or "").replace("\r", "").split("\n"):
        line = raw.strip()
        tag = re.match(r"^\[offset:\s*([+-]?\d+)\s*\]$", line, re.I)
        if tag:
            shift = int(tag.group(1))
            continue
        if re.match(r"^\[[a-z#]+:.*\]$", line, re.I):
            continue
        marks = STAMP.findall(line)
        words = re.sub(r"<\d+:\d+(?:\.\d+)?>", "", STAMP.sub("", line)).strip()[:300]
        if marks:
            for m, s, f in marks:
                timed.append([max(0, (int(m) * 60 + int(s)) * 1000 + int((f + "000")[:3] if f else 0) - shift), words])
        else:
            plain.append(words)
    if timed:
        timed.sort(key=lambda x: x[0])
        return "synced", timed[:600]
    while plain and not plain[0]:
        plain.pop(0)
    while plain and not plain[-1]:
        plain.pop()
    return ("plain", [[-1, w] for w in plain[:600]]) if plain else ("none", [])


def flat(text):
    text = unicodedata.normalize("NFKD", str(text or "")).casefold()
    return " ".join(re.sub(r"[^\w]+", " ", "".join(c for c in text if not unicodedata.combining(c))).split())


def same_song(hit, title, artist):
    a, b = flat(hit.get("trackName")), flat(title)
    if not a or not b or not (a == b or a in b or b in a):
        return False
    mine, theirs = set(flat(artist).split()), set(flat(hit.get("artistName")).split())
    # "TaylorSwiftVEVO" is one word.
    return not mine or bool(mine & theirs) or "".join(flat(artist).split()) == "".join(flat(hit.get("artistName")).split())


def choose(hits, title, artist, seconds):
    """The words that fit: timed ones only from a recording as long as this."""
    good = [h for h in hits if isinstance(h, dict) and same_song(h, title, artist)]

    def off(h):
        return abs(float(h.get("duration") or 0) - seconds) if seconds > 0 else 0

    # An exact title before one that only holds it.
    good.sort(key=lambda h: (flat(h.get("trackName")) != flat(title), off(h)))
    for h in good:
        if h.get("syncedLyrics") and off(h) <= 4:
            kind, lines = parse(h["syncedLyrics"])
            if kind == "synced":
                return {"kind": kind, "lines": lines}
    for h in good:
        text = h.get("plainLyrics") or STAMP.sub("", h.get("syncedLyrics") or "")
        kind, lines = parse(text)
        if lines:
            return {"kind": "plain", "lines": [[-1, w] for _, w in lines]}
    if any(h.get("instrumental") and off(h) <= 4 for h in good):
        return {"kind": "instrumental", "lines": []}
    return None


def ask(title, artist):
    query = {"track_name": title}
    if artist:
        query["artist_name"] = artist
    request = urllib.request.Request("https://lrclib.net/api/search?" + urllib.parse.urlencode(query), headers={"User-Agent": "lyrics-client/1.0"})
    with urllib.request.urlopen(request, timeout=9) as answer:
        return json.loads(answer.read(4_000_000))


def read(path):
    try:
        if os.path.getsize(path) > 400_000:
            return None
        with open(path, encoding="utf-8-sig", errors="replace") as f:
            kind, lines = parse(f.read())
        return {"kind": kind, "lines": lines, "from": "file"} if lines else None
    except OSError:
        return None


def own(folder, song, pairs):
    if song:
        found = read(os.path.splitext(song)[0] + ".lrc")
        if found:
            return found
    try:
        names = {flat(os.path.splitext(n)[0]): n for n in os.listdir(folder) if n.lower().endswith(".lrc")}
    except OSError:
        return None
    for title, artist in pairs:
        for want in (f"{artist} - {title}", title):
            if flat(want) in names:
                return read(os.path.join(folder, names[flat(want)]))
    return None


def tidy(cache):
    files = [os.path.join(cache, n) for n in os.listdir(cache) if re.fullmatch(r"[0-9a-f]{40}\.json", n)]
    for old in sorted(files, key=os.path.getmtime)[:-KEEP]:
        os.unlink(old)


def get(cache, folder, song, seconds, pairs):
    found = own(folder, song, pairs)
    if found:
        return found
    # The names of the files say nothing of what you listen to.
    key = hashlib.sha256(json.dumps([[flat(t), flat(a)] for t, a in pairs] + [round(seconds / 3)]).encode()).hexdigest()[:40]
    path = os.path.join(cache, key + ".json")
    try:
        with open(path, encoding="utf-8") as f:
            kept = json.load(f)
        # "None" is asked again after a week: words get added.
        if kept.get("kind") != "none" or time.time() - os.path.getmtime(path) < 7 * 86400:
            return kept
    except (OSError, ValueError):
        pass
    result = None
    try:
        for title, artist in pairs[:2]:
            result = choose(ask(title, artist), title, artist, seconds)
            if result:
                break
    except (OSError, ValueError):
        return {"kind": "offline", "lines": []}
    result = dict(result or {"kind": "none", "lines": []}, **{"from": "web"})
    try:
        os.makedirs(cache, mode=0o700, exist_ok=True)
        with open(path + ".new", "w", encoding="utf-8") as f:
            json.dump(result, f, ensure_ascii=False)
        os.replace(path + ".new", path)
        tidy(cache)
    except OSError:
        pass
    return result


def main():
    args = sys.argv[1:]
    if args[:1] == ["clear"] and len(args) == 2:
        try:
            for name in os.listdir(args[1]):
                if re.fullmatch(r"[0-9a-f]{40}\.json(\.new)?", name):
                    os.unlink(os.path.join(args[1], name))
        except OSError:
            pass
    elif args[:1] == ["get"] and len(args) >= 7:
        rest = args[5:]
        pairs = [(rest[i], rest[i + 1]) for i in range(0, len(rest) - 1, 2)]
        print(json.dumps(get(args[1], args[2], args[3], float(args[4] or 0), pairs), ensure_ascii=False))


main()
