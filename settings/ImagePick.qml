import QtQuick
import "../common"

// A path field for an image, with a button that opens the system's file
// picker (zenity or kdialog, whichever is installed). While the picker is
// open the settings step aside: they sit above every window and hold the
// keyboard, so the picker would otherwise open underneath them.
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
        onClicked: {
            ShellState.settingsAside = true;
            // Starts in Pictures (or Imagini) when there is one; $1 is the
            // title, $2 the filter's name.
            dialog.run(["sh", "-c", 'dir="$HOME/Pictures"; [ -d "$HOME/Imagini" ] && dir="$HOME/Imagini"; [ -d "$dir" ] || dir="$HOME"; ' + 'if command -v zenity >/dev/null; then zenity --file-selection --title="$1" --filename="$dir/" --file-filter="$2 | *.png *.jpg *.jpeg *.webp *.gif *.PNG *.JPG *.JPEG *.WEBP *.GIF"; ' + 'elif command -v kdialog >/dev/null; then kdialog --title "$1" --getopenfilename "$dir" "image/png image/jpeg image/webp image/gif"; fi', "sh", I18n.t("chooseImage"), I18n.t("images")], out => {
                ShellState.settingsAside = false;
                const path = String(out).trim();
                if (path !== "")
                    root.picked(path);
            });
        }
    }
    Cmd {
        id: dialog
    }
}
