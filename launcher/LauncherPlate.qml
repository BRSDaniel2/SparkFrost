pragma ComponentBehavior: Bound

import QtQuick
import "../common"
import "../services"

// The launcher's plate: a line to type in, what it finds (or, before you
// type, your favourites and games), and the picked thing in full beside it.
// The keyboard never leaves the line; every key is read here.
Crystal {
    id: root

    property bool shown: false
    property real areaWidth: 1920
    property real areaHeight: 1080
    signal dismissed

    // Width, height, icons and covers in a row, rows of favourites.
    readonly property var sizes: ({
            compact: [860, 540, 5, 4, 1],
            normal: [1000, 634, 6, 5, 2],
            large: [1200, 740, 7, 6, 3]
        })
    readonly property var size: root.sizes[Settings.o.launcherSize] ?? root.sizes.normal
    readonly property bool leading: Settings.o.launcherLead
    readonly property int leadWidth: root.leading ? Math.round(root.width * 0.34) : 0
    readonly property int coverPer: root.size[3]

    property string tab: "all"
    property int row: 0
    property int col: 0
    property int picks: 0
    // In the pane at the right, on this step.
    property bool inSteps: false
    property int step: 0
    // A grave action asked for once; a second time runs it.
    property string armed: ""

    readonly property string query: field.text
    // Kept while it fades out, not worked on while closed.
    property var rows: []
    readonly property var wantedRows: root.shown ? root.build(root.query, root.tab) : null
    onWantedRowsChanged: if (root.wantedRows !== null) {
        // The same thing stays picked when the list around it changes (a
        // favourite added, a window closed).
        const id = root.picked?.id;
        root.rows = root.wantedRows;
        const r = id && root.picked?.id !== id ? root.rows.findIndex(l => (l.items ?? []).some(i => i.id === id)) : -1;
        if (r >= 0) {
            root.row = r;
            root.col = root.rows[r].items.findIndex(i => i.id === id);
        } else if (!root.canPick(root.row))
            root.home();
        else
            root.col = Math.min(root.col, root.rows[root.row].items.length - 1);
        root.settle();
    }
    readonly property var picked: root.rows[root.row]?.items?.[root.col] ?? null
    readonly property int found: root.rows.reduce((n, r) => n + (r.items?.length ?? 0), 0)

    // ── The lines of the list
    function chunk(kind, list, per) {
        const out = [];
        for (let i = 0; i < list.length; i += per)
            out.push({
                kind: kind,
                items: list.slice(i, i + per),
                per: per
            });
        return out;
    }
    function build(text, tab) {
        const q = text.trim(), per = root.size[2], out = [];
        const head = key => out.push({
                kind: "head",
                text: I18n.t(key)
            });
        const list = items => items.forEach((it, i) => out.push({
                    kind: "item",
                    items: [it],
                    per: 1,
                    n: i + 1
                }));
        if (q === "") {
            if (tab === "all") {
                head("lnFavourites");
                out.push(...root.chunk("tiles", Apps.favourites(per * root.size[4]), per));
                if (Apps.games.length > 0) {
                    head("lnGames");
                    out.push(...root.chunk("covers", Apps.games.slice(0, root.coverPer), root.coverPer));
                }
                if (Apps.games.length === 0 && Apps.windows.length > 0) {
                    head("lnWindows");
                    list(Apps.windows.slice(0, 6));
                }
            } else if (tab === "apps") {
                out.push(...root.chunk("tiles", Apps.apps, per));
            } else if (tab === "games") {
                out.push(...root.chunk("covers", Apps.games, root.coverPer));
            } else {
                list(Apps.search("", tab));
            }
            return out;
        }
        if (q.startsWith("?")) {
            const w = Apps.web(q.slice(1).trim());
            list(w && w.title !== "" ? [w] : []);
            return out;
        }
        if (q.startsWith("/")) {
            list(Apps.search(q.slice(1), "actions"));
            return out;
        }
        const sum = tab === "all" ? Apps.sumOf(q) : null;
        const hits = q.startsWith("=") ? [] : Apps.search(q, tab);
        const web = tab === "all" && !q.startsWith("=") ? Apps.web(q) : null;
        list([].concat(sum ? [sum] : [], hits, web ? [web] : []));
        return out;
    }
    function heightOf(line) {
        switch (line?.kind) {
        case "head":
            return 32;
        case "tiles":
            return 102;
        case "covers":
            return Math.round(list.width / root.coverPer * 1.42);
        }
        return 54;
    }

    // ── Picking
    function canPick(i) {
        return (root.rows[i]?.items?.length ?? 0) > 0;
    }
    function pick(r, c) {
        if (!root.canPick(r))
            return;
        const col = Math.max(0, Math.min(root.rows[r].items.length - 1, c));
        if (r === root.row && col === root.col)
            return;
        root.row = r;
        root.col = col;
        root.inSteps = false;
        root.armed = "";
        root.picks++;
        root.settle();
        root.reach();
    }
    // A list moves its current line by itself when lines come and go; this
    // puts it back.
    function settle() {
        list.forceLayout();
        list.currentIndex = root.row;
    }
    function home() {
        root.row = Math.max(0, root.rows.findIndex(r => (r.items?.length ?? 0) > 0));
        root.col = 0;
        root.inSteps = false;
        root.armed = "";
        root.picks++;
        glide.stop();
        root.settle();
        list.positionViewAtBeginning();
    }
    function moveRow(by) {
        let r = root.row;
        do {
            r += by;
        } while (r >= 0 && r < root.rows.length && !root.canPick(r));
        if (!root.canPick(r)) {
            // Past an end: up shows the first heading, a list goes round.
            if (by < 0)
                root.slide(() => list.positionViewAtBeginning());
            return;
        }
        // Straight up or down, whatever the number of columns.
        const a = root.rows[root.row]?.per ?? 1, b = root.rows[r].per;
        root.pick(r, a === b ? root.col : Math.floor((root.col + 0.5) / a * b));
    }
    function moveCol(by) {
        const n = root.rows[root.row]?.items?.length ?? 0;
        if (root.col + by >= 0 && root.col + by < n) {
            root.pick(root.row, root.col + by);
            return;
        }
        const r = root.row + (by > 0 ? 1 : -1);
        if ((root.rows[r]?.per ?? 1) > 1)
            root.pick(r, by > 0 ? 0 : 99);
    }
    // The list glides to what was picked.
    function reach() {
        root.slide(() => list.positionViewAtIndex(root.row, ListView.Contain));
    }
    function slide(place) {
        const was = list.contentY;
        glide.stop();
        list.forceLayout();
        place();
        const to = list.contentY;
        if (Theme.k <= 0 || Math.abs(to - was) < 1)
            return;
        list.contentY = was;
        glide.from = was;
        glide.to = to;
        glide.restart();
    }
    property point pointer: Qt.point(-1, -1)
    function point(r, c, at) {
        // The first report after opening is only where the pointer rests.
        const still = root.pointer.x < 0 || (Math.abs(at.x - root.pointer.x) < 2 && Math.abs(at.y - root.pointer.y) < 2);
        root.pointer = at;
        if (!still)
            root.pick(r, c);
    }
    function press(r, c, button) {
        root.pick(r, c);
        if (button === Qt.RightButton) {
            const it = root.picked;
            if (it?.kind === "app" || it?.kind === "game")
                Apps.pin(it.id);
            return;
        }
        root.take(root.picked, null);
    }

    // ── Doing
    readonly property var steps: {
        const it = root.picked;
        if (!it)
            return [];
        const out = [], open = Apps.windowsOf(it);
        const add = (text, icon, run) => out.push({
                text: text,
                icon: icon,
                run: run
            });
        const first = {
            app: ["lnOpen", "arrowUpRight"],
            game: ["lnPlay", "play"],
            window: ["lnGo", "arrowUpRight"],
            action: ["lnRun", it.glyph],
            sum: ["lnCopy", "check"],
            web: ["lnSearch", "search"]
        }[it.kind];
        add(root.armed === it.id ? I18n.t("confirm") : I18n.t(first[0]), first[1], () => root.take(it, null));
        for (const w of open.slice(0, 3))
            add(I18n.t("lnGoTo").replace("%1", w.title), "layout", () => root.take(w, null));
        if (it.kind === "app")
            for (const a of Array.from(it.entry.actions ?? []).slice(0, 6))
                add(a.name, "chevronRight", () => root.take(it, a));
        if (it.kind === "app" || it.kind === "game")
            add(I18n.t(Apps.pinned(it.id) ? "lnUnpin" : "lnPin"), "star", () => Apps.pin(it.id));
        if (it.kind === "window")
            add(I18n.t("lnClose"), "x", () => it.window.close());
        return out;
    }
    function take(item, action) {
        if (!item || !root.shown)
            return;
        if (item.grave && root.armed !== item.id) {
            root.armed = item.id;
            return;
        }
        if (item.kind === "sum") {
            Apps.open(item, null);
            root.dismissed();
            return;
        }
        root.dismissed();
        // Once the keyboard is given back, so a window can take it.
        Qt.callLater(() => Apps.open(item, action));
    }

    readonly property var tabs: ["all", "apps"].concat(Settings.o.launcherGames && Apps.games.length > 0 ? ["games"] : [], ["windows", "actions"])
    function turn(by) {
        const n = root.tabs.length;
        root.show(root.tabs[(root.tabs.indexOf(root.tab) + by + n) % n]);
    }
    function show(tab) {
        root.tab = tab;
        root.home();
    }

    function key(event) {
        const ctrl = event.modifiers & Qt.ControlModifier, alt = event.modifiers & Qt.AltModifier, shift = event.modifiers & Qt.ShiftModifier;
        const wide = (root.rows[root.row]?.per ?? 1) > 1;
        const k = event.key;
        event.accepted = true;
        if (k === Qt.Key_Escape) {
            if (root.inSteps)
                root.inSteps = false;
            else if (root.query !== "")
                field.text = "";
            else
                root.dismissed();
        } else if (ctrl && (k === Qt.Key_Tab || k === Qt.Key_PageDown)) {
            root.turn(1);
        } else if (ctrl && (k === Qt.Key_Backtab || k === Qt.Key_PageUp)) {
            root.turn(-1);
        } else if (k === Qt.Key_Tab || k === Qt.Key_Backtab) {
            const n = root.steps.length;
            if (!root.leading)
                root.turn(k === Qt.Key_Tab ? 1 : -1);
            else if (!root.inSteps && n > 1) {
                root.inSteps = true;
                root.step = k === Qt.Key_Tab ? 1 : n - 1;
            } else if (root.inSteps)
                root.inSteps = false;
        } else if (k === Qt.Key_Return || k === Qt.Key_Enter) {
            if (root.inSteps)
                root.steps[root.step]?.run();
            else
                root.take(root.picked, null);
        } else if (k === Qt.Key_Down || (ctrl && (k === Qt.Key_J || k === Qt.Key_N))) {
            if (root.inSteps)
                root.step = Math.min(root.steps.length - 1, root.step + 1);
            else
                root.moveRow(1);
        } else if (k === Qt.Key_Up || (ctrl && (k === Qt.Key_K || k === Qt.Key_P))) {
            if (root.inSteps)
                root.step = Math.max(0, root.step - 1);
            else
                root.moveRow(-1);
        } else if (k === Qt.Key_PageDown || k === Qt.Key_PageUp) {
            for (let i = 0; i < 4; i++)
                root.moveRow(k === Qt.Key_PageDown ? 1 : -1);
        } else if (root.inSteps && k === Qt.Key_Left) {
            root.inSteps = false;
        } else if (wide && root.query === "" && (k === Qt.Key_Left || k === Qt.Key_Right)) {
            root.moveCol(k === Qt.Key_Right ? 1 : -1);
        } else if ((k === Qt.Key_Right || k === Qt.Key_End) && !shift && field.cursorPosition === field.text.length && ghost.rest !== "") {
            field.text = field.text + ghost.rest;
        } else if (alt && k >= Qt.Key_1 && k <= Qt.Key_9) {
            const all = [].concat(...root.rows.map((r, i) => (r.items ?? []).map((_, c) => [i, c])));
            const at = all[k - Qt.Key_1];
            if (at) {
                root.pick(at[0], at[1]);
                root.take(root.picked, null);
            }
        } else if (ctrl && k === Qt.Key_D) {
            const it = root.picked;
            if (it?.kind === "app" || it?.kind === "game")
                Apps.pin(it.id);
        } else {
            event.accepted = false;
        }
    }

    onShownChanged: root.begin()
    Component.onCompleted: root.begin()
    function begin() {
        if (!root.shown)
            return;
        field.text = "";
        root.tab = "all";
        root.pointer = Qt.point(-1, -1);
        root.home();
        field.forceActiveFocus();
        root.bloom();
        ShellState.panelEpoch++;
    }

    // ── The plate
    cut: 14
    tint: Theme.panel
    tintTop: Theme.panelTop
    scene: true
    sceneSeed: 0.62
    sceneRunning: root.shown
    anchor: 0.5
    art: Settings.o.panelArt !== "" ? "file://" + encodeURI(Settings.o.panelArt) : ""
    artOpacity: Settings.o.panelArtOpacity / 100
    artPlay: root.shown
    width: Math.min(root.leading ? root.size[0] : Math.round(root.size[0] * 0.68), root.areaWidth - 48)
    height: Math.min(root.size[1], root.areaHeight - 48)
    x: Math.round((root.areaWidth - width) / 2)
    y: Math.round((root.areaHeight - height) * (Settings.o.launcherPlace === "top" ? 0.12 : 0.5)) + (root.shown ? 0 : 14)
    opacity: root.shown ? 1 : 0
    scale: root.shown ? 1 : 0.97

    Behavior on opacity {
        NumberAnimation {
            duration: root.shown ? Theme.t300 : Theme.t200
            easing.type: root.shown ? Easing.OutCubic : Easing.InCubic
        }
    }
    Behavior on y {
        NumberAnimation {
            duration: root.shown ? Theme.t300 : Theme.t200
            easing.type: root.shown ? Easing.OutCubic : Easing.InCubic
        }
    }
    Behavior on scale {
        NumberAnimation {
            duration: root.shown ? Theme.t300 : Theme.t200
            easing.type: Easing.OutCubic
        }
    }

    // Clicks between things do not fall through and close it.
    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.AllButtons
    }

    // ── The line
    Item {
        id: line
        x: 28
        y: 18
        width: root.width - 56
        height: 48

        Item {
            id: mark
            width: 34
            height: 34
            anchors.verticalCenter: parent.verticalCenter

            // A key struck: the mark answers.
            property real hit: 0
            NumberAnimation {
                id: strike
                target: mark
                property: "hit"
                from: 1
                to: 0
                duration: Theme.t500
                easing.type: Easing.OutCubic
            }
            Loader {
                anchors.centerIn: parent
                active: Theme.ryoku
                sourceComponent: RyokuMark {
                    size: 28
                    tip: Theme.accent
                    scale: 1 + 0.14 * mark.hit
                }
            }
            Star {
                visible: !Theme.ryoku
                anchors.centerIn: parent
                size: 30
                color: Theme.select
                glow: 0.35 + 0.6 * mark.hit + 0.08 * Math.sin(breath.t * 1.6)
                rotation: 45 * mark.hit
                scale: 1 + 0.2 * mark.hit
            }
            Pulse {
                id: breath
                anchors.fill: parent
                want: root.shown
            }
        }

        TextInput {
            id: field
            x: 48
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width - x - 130
            clip: true
            font.family: Theme.sans
            font.pixelSize: 23
            color: Theme.text1
            selectionColor: Theme.alpha(Theme.accent, 0.4)
            selectedTextColor: Theme.text1
            focus: true
            Accessible.role: Accessible.EditableText
            Accessible.name: I18n.t("lnAsk")
            onTextChanged: {
                // Once what it finds is in.
                Qt.callLater(root.home);
                Apps.work(field.text);
                if (Theme.k > 0 && field.text !== "")
                    strike.restart();
            }
            Keys.priority: Keys.BeforeItem
            Keys.onPressed: event => root.key(event)

            cursorDelegate: Rectangle {
                width: 2
                color: Theme.accent
                visible: field.activeFocus
                opacity: 0.65 + 0.35 * Math.sin(breath.t * 4)
            }
        }
        Txt {
            x: field.x + 6
            anchors.verticalCenter: parent.verticalCenter
            width: field.width
            visible: field.text === ""
            text: I18n.t("lnAsk")
            font.pixelSize: 23
            color: Theme.text3
        }
        // The rest of the first name found, faint after what is typed.
        Txt {
            id: ghost
            readonly property string rest: {
                const t = root.rows[0]?.items?.[0];
                const q = field.text;
                return q !== "" && (t?.kind === "app" || t?.kind === "game") && t.title.toLowerCase().startsWith(q.toLowerCase()) ? t.title.slice(q.length) : "";
            }
            x: field.x + Math.min(field.width, field.contentWidth)
            anchors.verticalCenter: parent.verticalCenter
            width: Math.max(0, field.width - field.contentWidth)
            text: ghost.rest
            font.pixelSize: 23
            color: Theme.alpha(Theme.text1, 0.28)
        }
        Txt {
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            visible: root.query !== ""
            text: I18n.t("lnFound").replace("%1", root.found)
            font.pixelSize: 12
            color: Theme.text3
        }
    }
    // The rule under it lights from the middle as you type.
    Rectangle {
        x: 28
        y: 70
        width: root.width - 56
        height: 1
        color: Theme.alpha(Theme.text1, 0.16)
        Rectangle {
            anchors.horizontalCenter: parent.horizontalCenter
            width: parent.width * (root.query === "" ? 0.12 : Math.min(1, 0.25 + root.query.length * 0.09))
            height: 2
            opacity: 0.55 + 0.45 * mark.hit
            gradient: Gradient {
                orientation: Gradient.Horizontal
                GradientStop {
                    position: 0
                    color: "transparent"
                }
                GradientStop {
                    position: 0.5
                    color: Theme.accent
                }
                GradientStop {
                    position: 1
                    color: "transparent"
                }
            }
            Behavior on width {
                NumberAnimation {
                    duration: Theme.t500
                    easing.type: Easing.OutCubic
                }
            }
        }
    }

    Reveal {
        x: 28
        y: 80
        width: root.width - 56 - root.leadWidth
        height: 34
        Tabs {
            width: parent.width
            options: root.tabs.map(t => ({
                        label: I18n.t("lnTab_" + t),
                        value: t
                    }))
            current: root.tab
            onPicked: v => {
                root.show(v);
                field.forceActiveFocus();
            }
        }
    }

    // ── What was found
    Reveal {
        x: 28
        y: 120
        width: root.width - 56 - root.leadWidth - (root.leading ? 8 : 0)
        height: root.height - 120 - 50
        order: 1

        ListView {
            id: list
            // Room for the frame's corners.
            x: -8
            width: parent.width + 16
            height: parent.height
            leftMargin: 0
            clip: true
            boundsBehavior: Flickable.StopAtBounds
            cacheBuffer: 200
            // A number, so a new list changes the lines instead of remaking them.
            model: root.rows.length
            keyNavigationEnabled: false
            highlightFollowsCurrentItem: false
            onMovementStarted: glide.stop()

            delegate: Item {
                id: slot
                required property int index
                width: list.width
                height: root.heightOf(root.rows[slot.index])
                z: 1
                LauncherRow {
                    x: 8
                    width: parent.width - 16
                    height: parent.height
                    line: root.rows[slot.index] ?? null
                    at: slot.index
                    plate: root
                }
            }

            PickFrame {
                id: frame
                parent: list.contentItem
                z: 0
                visible: root.picked !== null
                epoch: root.picks
                tight: spot.line?.kind === "covers"
                opacity: root.inSteps ? 0.45 : 1

                // Holds its place while the line it goes to is being made.
                QtObject {
                    id: spot
                    readonly property var line: root.rows[root.row] ?? null
                    readonly property Item on: list.currentItem
                    readonly property real cell: (list.width - 16) / (spot.line?.per ?? 1)
                    readonly property real inset: spot.line?.kind === "covers" ? 5 : (spot.line?.kind === "tiles" ? 3 : 2)
                }
                x: 8 + root.col * spot.cell + spot.inset
                y: (spot.on?.y ?? 0) + spot.inset
                width: spot.cell - 2 * spot.inset
                height: Math.max(10, root.heightOf(spot.line) - 2 * spot.inset)

                Behavior on x {
                    enabled: root.shown && root.picks > 1
                    NumberAnimation {
                        duration: Theme.t200
                        easing.type: Easing.OutCubic
                    }
                }
                Behavior on y {
                    enabled: root.shown && root.picks > 1
                    NumberAnimation {
                        duration: Theme.t200
                        easing.type: Easing.OutCubic
                    }
                }
                Behavior on width {
                    NumberAnimation {
                        duration: Theme.t200
                        easing.type: Easing.OutCubic
                    }
                }
                Behavior on height {
                    NumberAnimation {
                        duration: Theme.t200
                        easing.type: Easing.OutCubic
                    }
                }
            }
            NumberAnimation {
                id: glide
                target: list
                property: "contentY"
                duration: Theme.t200
                easing.type: Easing.OutCubic
            }
        }
        Column {
            anchors.centerIn: parent
            visible: root.found === 0
            spacing: 12
            Icon {
                anchors.horizontalCenter: parent.horizontalCenter
                name: "search"
                size: 30
                color: Theme.khaki
            }
            Txt {
                anchors.horizontalCenter: parent.horizontalCenter
                text: I18n.t("lnNothing")
                color: Theme.text2
            }
        }
    }

    Loader {
        active: root.leading
        sourceComponent: Reveal {
            parent: root
            x: root.width - 28 - width
            y: 84
            width: root.leadWidth - 12
            height: root.height - 84 - 50
            order: 2
            LeadPane {
                width: parent.width
                height: parent.height
                item: root.picked
                plate: root
            }
        }
    }

    // ── The keys
    Row {
        x: 28
        y: root.height - 38
        spacing: 16
        Repeater {
            model: [["Enter", "lnKeyOpen"], ["Tab", root.leading ? "lnKeyMore" : "lnKeyTab"], ["Ctrl D", "lnKeyPin"], ["Alt 1–9", "lnKeyQuick"], ["Esc", "lnKeyClose"]]
            delegate: Row {
                id: hint
                required property var modelData
                spacing: 6
                Txt {
                    text: hint.modelData[0]
                    mono: true
                    font.pixelSize: 11
                    color: Theme.gold
                }
                Txt {
                    text: I18n.t(hint.modelData[1])
                    font.pixelSize: 11
                    color: Theme.text3
                }
            }
        }
    }
    Row {
        anchors.right: parent.right
        anchors.rightMargin: 28
        visible: root.width > 720
        y: root.height - 26
        spacing: 8
        Txt {
            anchors.verticalCenter: parent.verticalCenter
            text: "SF · LN-09"
            mono: true
            font.pixelSize: 9
            font.letterSpacing: 1.2
            color: Theme.alpha(Theme.text1, 0.4)
        }
        Barcode {
            anchors.verticalCenter: parent.verticalCenter
        }
    }
}
