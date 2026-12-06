pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Services.Notifications
import "../common"

// Notification daemon. Popups show for a few seconds (critical ones stay);
// everything stays in the list until dismissed.
Singleton {
    id: root

    property var popups: []          // Notification objects currently on screen
    readonly property var all: loader.item?.trackedNotifications.values ?? []
    readonly property int count: root.all.length
    readonly property bool dnd: Settings.o.dnd

    function dismissPopup(n) {
        root.popups = root.popups.filter(p => p !== n);
    }
    function dismiss(n) {
        root.dismissPopup(n);
        n?.dismiss();
    }
    function clearAll() {
        for (const n of root.all.slice())
            n.dismiss();
        root.popups = [];
    }

    // Off when another daemon owns notifications (Settings → System).
    LazyLoader {
        id: loader
        active: Settings.o.notifServer && !ShellState.hosted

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
                if (!root.dnd || notification.urgency === NotificationUrgency.Critical)
                    root.popups = [notification, ...root.popups].slice(0, 4);
            }
        }
    }
}
