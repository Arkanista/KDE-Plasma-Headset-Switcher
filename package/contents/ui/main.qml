import QtQuick

import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.plasmoid

import "."

PlasmoidItem {
    id: root

    readonly property bool inPanel: [
        PlasmaCore.Types.TopEdge,
        PlasmaCore.Types.RightEdge,
        PlasmaCore.Types.BottomEdge,
        PlasmaCore.Types.LeftEdge,
    ].includes(Plasmoid.location)

    readonly property bool inSystemTray: Boolean(
        Plasmoid.containmentDisplayHints & PlasmaCore.Types.ContainmentDrawsPlasmoidHeading
    )

    property bool trayStateReady: false

    Plasmoid.backgroundHints: PlasmaCore.Types.DefaultBackground | PlasmaCore.Types.ConfigurableBackground
    Plasmoid.icon: inPanel ? "audio-headset-symbolic" : "audio-headset"
    Plasmoid.status: {
        if (inSystemTray) {
            if (!TrayState.showTrayIcon) {
                return PlasmaCore.Types.HiddenStatus;
            }
            return audioController.headsetsModel.count > 0
                ? PlasmaCore.Types.ActiveStatus
                : PlasmaCore.Types.PassiveStatus;
        }
        return PlasmaCore.Types.ActiveStatus;
    }

    // Leaving preferredRepresentation null in panels/System Tray allows System Tray
    // left-click to activate and expand the popup, while desktop keeps full view.
    preferredRepresentation: inPanel ? null : fullRepresentation

    compactRepresentation: CompactRepresentation {
        controller: audioController
        plasmoidItem: root
    }

    fullRepresentation: FullRepresentation {
        controller: audioController
    }

    toolTipMainText: audioController.activeHeadset
        ? audioController.activeHeadset.displayName
        : "USB Headset Switcher"

    toolTipSubText: {
        if (audioController.activeHeadset) {
            const h = audioController.activeHeadset;
            const outText = h.hasSink
                ? (h.sinkMuted ? "muted" : (h.sinkVolumePercent + "%"))
                : "none";
            const micText = h.hasSource
                ? (h.sourceMuted ? "muted" : (h.sourceVolumePercent + "%"))
                : "none";
            return "Headphones: " + outText + " • Microphone: " + micText;
        }
        if (audioController.isMismatched) {
            return "Output and microphone are set to different devices";
        }
        return "Click a headset to switch both audio output and microphone";
    }

    Component.onCompleted: {
        if (Plasmoid.configuration.showTrayIcon !== TrayState.showTrayIcon) {
            Plasmoid.configuration.showTrayIcon = TrayState.showTrayIcon;
        }
        trayStateReady = true;
    }

    Connections {
        target: Plasmoid.configuration
        function onShowTrayIconChanged() {
            if (root.trayStateReady) {
                TrayState.setShowTrayIcon(Plasmoid.configuration.showTrayIcon);
            }
        }
    }

    Connections {
        target: TrayState
        function onShowTrayIconChanged() {
            if (Plasmoid.configuration.showTrayIcon !== TrayState.showTrayIcon) {
                Plasmoid.configuration.showTrayIcon = TrayState.showTrayIcon;
            }
        }
    }

    AudioController {
        id: audioController
        onlyUsb: Plasmoid.configuration.onlyUsb
        requireBoth: Plasmoid.configuration.requireBoth
        moveActiveStreams: Plasmoid.configuration.moveActiveStreams
        wakeMicOnSwitch: Plasmoid.configuration.wakeMicOnSwitch
        customNamesJson: Plasmoid.configuration.customNames
        hiddenDevicesJson: Plasmoid.configuration.hiddenDevices
    }
}
