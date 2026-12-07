import QtQuick

import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.plasmoid

PlasmoidItem {
    id: root

    Plasmoid.backgroundHints: PlasmaCore.Types.DefaultBackground | PlasmaCore.Types.ConfigurableBackground

    preferredRepresentation: (Plasmoid.formFactor === PlasmaCore.Types.Horizontal
        || Plasmoid.formFactor === PlasmaCore.Types.Vertical)
        ? compactRepresentation
        : fullRepresentation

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

    AudioController {
        id: audioController
        onlyUsb: Plasmoid.configuration.onlyUsb
        requireBoth: Plasmoid.configuration.requireBoth
        moveActiveStreams: Plasmoid.configuration.moveActiveStreams
        customNamesJson: Plasmoid.configuration.customNames
        hiddenDevicesJson: Plasmoid.configuration.hiddenDevices
    }
}
