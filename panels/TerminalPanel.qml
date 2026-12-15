pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import "../common"
import "../services"

// The Terminal: the game's ESC menu as a desktop menu. On the left the
// portrait arch over a banner and the ribbon; beside it the title tag, the
// name, an ID line and a bio box; then the profile rows, a grid of bare-icon
// shortcuts and the power row (two steps, like the game's confirm).
Column {
    id: root

    property string armed: ""

    spacing: 14

    function run(action) {
        switch (action) {
        case "settings":
            ShellState.close();
            ShellState.openSettings("");
            return;
        case "cc":
        case "media":
        case "calendar":
        case "network":
        case "thermals":
        case "storage":
        case "gpu":
            ShellState.toggle(action, ShellState.panelScreen, -1);
            return;
        case "lock":
            ShellState.close();
            Quickshell.execDetached(["loginctl", "lock-session"]);
            return;
        default:
            ShellState.close();
            Quickshell.execDetached(["sh", "-c", action]);
        }
    }

    function labelFor(item) {
        if (item.label)
            return item.label;
        const run = String(item.run ?? "");
        if (run === "settings")
            return I18n.t("settings");
        if (run === "media")
            return I18n.t("music");
        if (run === "calendar")
            return I18n.t("calendar");
        if (run === "lock")
            return I18n.t("lock");
        if (run === "cc")
            return I18n.t("controlCenter");
        if (run === "network")
            return I18n.t("network");
        if (run.startsWith("xdg-open"))
            return I18n.t("files");
        return run.split(" ")[0];
    }

    // ── Header
    PanelTitle {
        width: root.width
        title: I18n.t("terminal")
    }

    // ── Profile
    Item {
        width: root.width
        height: Math.max(arch.height + 30 + ribbon.height + 12, info.implicitHeight)

        ProfileArch {
            id: arch
            x: 12
            y: 12
            play: ShellState.panelOpen
        }
        Ribbon {
            id: ribbon
            anchors.horizontalCenter: arch.horizontalCenter
            y: arch.y + arch.height + 30
            text: Profile.ribbon
        }

        Column {
            id: info
            x: arch.x + arch.width + 30
            y: 14
            width: root.width - x
            spacing: 10

            TitleTag {
                text: Profile.titleTag
                design: Tags.current
            }
            Txt {
                width: parent.width
                text: Profile.name
                font.pixelSize: 24
                weight: Font.DemiBold
            }
            Row {
                spacing: 8

                Txt {
                    text: I18n.t("idLabel")
                    font.pixelSize: 12
                    color: Theme.gold
                }
                Txt {
                    text: Profile.id
                    mono: true
                    font.pixelSize: 12
                    color: Theme.text1
                }
            }
            Rectangle {
                width: parent.width
                height: Math.max(48, bio.implicitHeight + 24)
                radius: 14
                color: Theme.alpha(Theme.raised, 0.9)
                border.width: 1
                border.color: Theme.hairline

                Txt {
                    id: bio
                    anchors.fill: parent
                    anchors.margins: 12
                    wrapMode: Text.WordWrap
                    text: Profile.bio !== "" ? Profile.bio : I18n.t("noBio")
                    font.pixelSize: 13
                    color: Profile.bio !== "" ? Theme.text1 : Theme.text3
                }
            }
            Column {
                id: rowsCol
                width: parent.width
                spacing: 2

                Repeater {
                    model: Profile.rows

                    // By id: a rebuilt row can be without a parent a moment.
                    delegate: Item {
                        id: row
                        required property var modelData
                        width: rowsCol.width
                        height: 26

                        Txt {
                            anchors.verticalCenter: parent.verticalCenter
                            text: row.modelData.label
                            font.pixelSize: 13
                            color: Theme.gold
                        }
                        Txt {
                            anchors.right: parent.right
                            anchors.verticalCenter: parent.verticalCenter
                            width: Math.min(implicitWidth, parent.width * 0.62)
                            horizontalAlignment: Text.AlignRight
                            text: row.modelData.value
                            font.pixelSize: 13
                            weight: Font.Medium
                            color: Theme.text1
                        }
                        Rectangle {
                            anchors.bottom: parent.bottom
                            width: parent.width
                            height: 1
                            color: Theme.alpha(Theme.hairline, 0.7)
                        }
                    }
                }
            }
        }
    }

    // ── Shortcuts
    SectionLabel {
        width: root.width
        text: I18n.t("shortcuts")
    }
    Grid {
        id: grid
        columns: 4
        spacing: 8

        Repeater {
            model: Settings.o.shortcuts

            delegate: Item {
                id: cell
                required property var modelData
                width: (root.width - 3 * grid.spacing) / 4
                height: 68

                Rectangle {
                    anchors.fill: parent
                    color: Theme.alpha(Theme.lift, 0.6)
                    border.width: 1
                    border.color: Theme.hoverEdge
                    opacity: mouse.containsMouse ? 1 : 0

                    Behavior on opacity {
                        OpacityAnimator {
                            duration: Theme.t200
                        }
                    }
                }
                Sheen {
                    id: cellSheen
                }
                Icon {
                    anchors.horizontalCenter: parent.horizontalCenter
                    y: 12
                    name: cell.modelData.icon ?? "star"
                    size: 24
                    stroke: 1.4
                    color: mouse.containsMouse ? Theme.select : Theme.text1
                }
                Txt {
                    anchors.horizontalCenter: parent.horizontalCenter
                    y: 42
                    width: Math.min(implicitWidth, parent.width - 8)
                    horizontalAlignment: Text.AlignHCenter
                    text: root.labelFor(cell.modelData)
                    font.pixelSize: 12
                    weight: Font.Medium
                    color: mouse.containsMouse ? Theme.select : Theme.text1
                }
                Ripple {
                    id: cellRipple
                    size: 76
                    color: Theme.khaki
                }
                MouseArea {
                    id: mouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onEntered: cellSheen.play()
                    onClicked: m => {
                        cellRipple.burst(m.x, m.y);
                        root.run(String(cell.modelData.run ?? ""));
                    }
                }
            }
        }
    }

    // ── Power: first click arms, second runs.
    Rule {
        width: root.width
        color: Theme.alpha(Theme.text1, 0.22)
    }
    Row {
        spacing: 8

        Repeater {
            model: [
                {
                    key: "shutdown",
                    icon: "power",
                    cmd: ["systemctl", "poweroff"]
                },
                {
                    key: "reboot",
                    icon: "reboot",
                    cmd: ["systemctl", "reboot"]
                },
                {
                    key: "logout",
                    icon: "logout",
                    cmd: ["sh", "-c", "loginctl terminate-session \"$XDG_SESSION_ID\""]
                }
            ]

            delegate: QuickToggle {
                required property var modelData
                width: (root.width - 16) / 3
                implicitHeight: 58
                icon: modelData.icon
                text: root.armed === modelData.key ? I18n.t("confirm") : I18n.t(modelData.key)
                on: root.armed === modelData.key
                onClicked: {
                    if (root.armed === modelData.key)
                        Quickshell.execDetached(modelData.cmd);
                    else
                        root.armed = modelData.key;
                }
            }
        }
    }
}
