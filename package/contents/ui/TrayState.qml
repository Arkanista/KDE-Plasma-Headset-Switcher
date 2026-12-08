pragma Singleton

import QtCore
import QtQuick

QtObject {
    id: trayState

    property bool showTrayIcon: true

    readonly property Settings store: Settings {
        location: StandardPaths.writableLocation(StandardPaths.GenericConfigLocation) + "/com.arkanis.headsetswitcher.conf"
        category: "Tray"
    }

    Component.onCompleted: {
        const saved = store.value("showTrayIcon", true);
        showTrayIcon = (saved === true || saved === "true");
    }

    function setShowTrayIcon(enabled) {
        const value = !!enabled;
        if (showTrayIcon !== value) {
            showTrayIcon = value;
        }
        store.setValue("showTrayIcon", value);
        store.sync();
    }
}
