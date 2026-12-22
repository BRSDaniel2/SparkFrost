pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Services.Notifications
import "../common"
import "../services"

// One popup. Rises in, stays five seconds (paused while hovered), and the
// first action is the primary button. Critical ones stay until dismissed.
Crystal {
    id: root

    property var notification: null
    readonly property bool critical: root.notification?.urgency === NotificationUrgency.Critical

    implicitHeight: col.implicitHeight + 2 * Theme.s4
    cut: 10
    scene: true
    constellation: false
    sceneSeed: 0.71
    tint: Theme.panel
    tintTop: Qt.rgba(0.11, 0.15, 0.19, Theme.panelAlpha)
    opacity: 0
    transform: Translate {
        id: shift
        y: 8
    }

    Component.onCompleted: enter.start()

    ParallelAnimation {
        id: enter
        NumberAnimation {
            target: root
            property: "opacity"
            to: 1
            duration: Theme.enter
            easing.type: Easing.BezierSpline
            easing.bezierCurve: Theme.curve
        }
        NumberAnimation {
            target: shift
            property: "y"
            to: 0
            duration: Theme.enter
            easing.type: Easing.BezierSpline
            easing.bezierCurve: Theme.curve
        }
    }

    Timer {
        interval: 5000
        running: !root.critical && !hover.hovered
        onTriggered: Notifs.dismissPopup(root.notification)
    }

    HoverHandler {
        id: hover
    }

    Column {
        id: col
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.margins: Theme.s4
        spacing: Theme.s2

        Item {
            width: parent.width
            height: 20

            Row {
                anchors.left: parent.left
                anchors.verticalCenter: parent.verticalCenter
                spacing: Theme.s2

                Rectangle {
                    anchors.verticalCenter: parent.verticalCenter
                    width: 6
                    height: 6
                    radius: 3
                    color: root.critical ? Theme.critical : Theme.accent
                }
                Txt {
                    anchors.verticalCenter: parent.verticalCenter
                    text: root.notification?.appName || I18n.t("notification")
                    font.pixelSize: Theme.fsMeta
                    color: Theme.text2
                }
                Txt {
                    visible: root.critical
                    anchors.verticalCenter: parent.verticalCenter
                    text: I18n.t("urgent")
                    font.pixelSize: Theme.fsMeta
                    color: Theme.critical
                }
            }
            Row {
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                spacing: Theme.s1

                Txt {
                    anchors.verticalCenter: parent.verticalCenter
                    text: I18n.t("now")
                    mono: true
                    color: Theme.text3
                }
                IconBtn {
                    anchors.verticalCenter: parent.verticalCenter
                    implicitWidth: 24
                    implicitHeight: 24
                    radius: Theme.rCtrl
                    icon: "x"
                    iconSize: 14
                    label: I18n.t("dismiss")
                    onClicked: Notifs.dismiss(root.notification)
                }
            }
        }

        Txt {
            width: parent.width
            text: root.notification?.summary ?? ""
            weight: Font.Medium
            wrapMode: Text.Wrap
            maximumLineCount: 2
        }
        Txt {
            visible: text !== ""
            width: parent.width
            text: root.notification?.body ?? ""
            color: Theme.text2
            wrapMode: Text.Wrap
            maximumLineCount: 4
            lineHeight: 1.25
        }

        Row {
            visible: (root.notification?.actions ?? []).length > 0
            spacing: Theme.s2
            topPadding: Theme.s1

            Repeater {
                model: (root.notification?.actions ?? []).slice(0, 3)

                delegate: Btn {
                    ends: false
                    required property var modelData
                    required property int index
                    text: modelData.text
                    primary: index === 0
                    onClicked: {
                        modelData.invoke();
                        Notifs.dismissPopup(root.notification);
                    }
                }
            }
        }
    }
}
