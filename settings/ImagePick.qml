import QtQuick
import "../common"

// A path field for an image, with a button that opens the system's file
// picker (zenity or kdialog, whichever is installed).
Row {
    id: root

    property string value: ""
    property string placeholder: ""

    signal picked(string path)

    spacing: 8

    Field {
        id: field
        width: 250
        text: root.value
        placeholderText: root.placeholder
        onEditingFinished: {
            if (field.text !== root.value)
                root.picked(field.text);
        }
    }
    Btn {
        text: I18n.t("choose")
        onClicked: dialog.run(["sh", "-c", "if command -v zenity >/dev/null; then zenity --file-selection --file-filter='*.png *.jpg *.jpeg *.webp *.gif'; elif command -v kdialog >/dev/null; then kdialog --getopenfilename \"$HOME\" 'image/png image/jpeg image/webp image/gif'; fi"], out => {
            const path = String(out).trim();
            if (path !== "")
                root.picked(path);
        })
    }
    Cmd {
        id: dialog
    }
}
