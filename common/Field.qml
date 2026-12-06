import QtQuick
import QtQuick.Controls.Basic as C
import qs.common

// Single-line text input in the shell's style.
C.TextField {
    id: root

    implicitHeight: 32
    leftPadding: Theme.s3
    rightPadding: Theme.s3
    color: Theme.text1
    placeholderTextColor: Theme.text3
    selectionColor: Theme.alpha(Theme.accent, 0.4)
    selectedTextColor: Theme.text1
    font.family: Theme.sans
    font.pixelSize: Theme.fsBody
    verticalAlignment: Text.AlignVCenter

    background: Rectangle {
        radius: Theme.rBtn
        color: Theme.alpha(Theme.deepest, 0.6)
        border.width: root.activeFocus ? 2 : 1
        border.color: root.activeFocus ? Theme.accent : Theme.hairline
    }
}
