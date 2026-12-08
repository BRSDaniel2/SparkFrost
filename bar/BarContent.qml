import QtQuick
import "../common"

// What the bar shows, in the style chosen in Settings → Bar:
//   "line"   A, the resonance line;
//   "band"   B, the Terminal band;
//   "shards" C, crystal shards.
Item {
    id: frame

    property var screen: null

    Loader {
        anchors.fill: parent
        sourceComponent: Theme.barStyle === "band" ? band : (Theme.barStyle === "shards" ? shards : line)
    }

    Component {
        id: line

        BarLine {
            screen: frame.screen
        }
    }
    Component {
        id: band

        BarBand {
            screen: frame.screen
        }
    }
    Component {
        id: shards

        BarShards {
            screen: frame.screen
        }
    }
}
