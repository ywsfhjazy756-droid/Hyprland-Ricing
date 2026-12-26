import QtQuick
import qs.components
import qs.services

// Wi-Fi only; Bluetooth, display, audio and system have their own pages.
Page {
    id: page
    title: "Wi-Fi"

    WifiSection {
        width: page.width - 28
    }

}
