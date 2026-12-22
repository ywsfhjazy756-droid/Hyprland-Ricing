import QtQuick
import qs.services

// A Nerd Font glyph.
Text {
    property int size: 14

    color: Theme.text
    font.family: Theme.monoFont
    font.pixelSize: size
    horizontalAlignment: Text.AlignHCenter
    verticalAlignment: Text.AlignVCenter
}
