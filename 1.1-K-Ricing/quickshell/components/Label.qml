import QtQuick
import qs.services

Text {
    property bool mono: false
    property bool dim: false

    color: dim ? Theme.textDim : Theme.text
    font.family: mono ? Theme.monoFont : Theme.uiFont
    font.pixelSize: 12
    elide: Text.ElideRight
    textFormat: Text.PlainText
}
