pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Services.Notifications
import "../common"

// Notifications. Inside Ryoku the shell owns the server, the banners and Do
// Not Disturb, and SparkFrost lists the shell's history. On its own it runs
// its own server: popups show for a few seconds (critical ones stay), and
// everything stays in the list until dismissed.
Singleton {
    id: root

    readonly property bool bridged: Host.inRyoku
    property var popups: []          // Notification objects currently on screen
    readonly property var all: root.bridged ? Host.ryoku.notifications : (loader.item?.trackedNotifications.values ?? [])
    readonly property int count: root.all.length
    readonly property bool dnd: root.bridged ? Host.ryoku.dnd : Settings.o.dnd
    // Do not disturb, or a game playing (Settings → Game mode).
    readonly property bool hush: root.dnd || Privacy.on || (ShellState.quiet && Settings.o.gameDnd)

    // Streaming mode: what a notification says stays off the screen. Its own
    // popups are held back above; Ryoku's are Ryoku's, so Do Not Disturb goes
    // on there for as long, unless it already was.
    readonly property bool covered: Privacy.on && root.bridged
    readonly property bool sealed: Privacy.on
    function summaryOf(n) {
        return root.sealed ? I18n.t("contentHidden") : n?.summary ?? "";
    }
    function bodyOf(n) {
        return root.sealed ? "" : n?.body ?? "";
    }
    function follow() {
        if (!root.bridged)
            return;
        if (Privacy.on && !root.dnd) {
            Settings.o.dndByStream = true;
            root.setDnd(true);
        } else if (!Privacy.on && Settings.o.dndByStream) {
            Settings.o.dndByStream = false;
            root.setDnd(false);
        }
    }
    onCoveredChanged: Qt.callLater(root.follow)
    onBridgedChanged: Qt.callLater(root.follow)

    function setDnd(on) {
        if (root.bridged) {
            if (Host.ryoku.dnd !== on)
                Host.ryoku.toggleDnd();
        } else {
            Settings.o.dnd = on;
        }
    }
    function toggleDnd() {
        root.setDnd(!root.dnd);
    }

    function dismissPopup(n) {
        root.popups = root.popups.filter(p => p !== n);
    }
    function dismiss(n) {
        root.dismissPopup(n);
        if (root.bridged)
            Host.ryoku.dismiss(n);
        else
            n?.dismiss();
    }
    function clearAll() {
        if (root.bridged) {
            Host.ryoku.clearAll();
        } else {
            for (const n of root.all.slice())
                n.dismiss();
        }
        root.popups = [];
    }

    // Only when SparkFrost runs on its own: inside Ryoku the shell already
    // owns notifications. Off as well when another daemon owns them
    // (Settings → System).
    LazyLoader {
        id: loader
        active: Settings.o.notifServer && ShellState.standalone

        NotificationServer {
            keepOnReload: false
            actionsSupported: true
            bodySupported: true
            bodyMarkupSupported: false
            imageSupported: true
            persistenceSupported: true

            onNotification: notification => {
                notification.tracked = true;
                notification.closed.connect(() => root.dismissPopup(notification));
                if (!root.hush || notification.urgency === NotificationUrgency.Critical)
                    root.popups = [notification, ...root.popups].slice(0, 4);
            }
        }
    }
}
