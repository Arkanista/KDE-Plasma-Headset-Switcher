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
        : "Przełącznik słuchawek USB"

    toolTipSubText: {
        if (audioController.activeHeadset) {
            const h = audioController.activeHeadset;
            const outText = h.hasSink
                ? (h.sinkMuted ? "wyciszone" : (h.sinkVolumePercent + "%"))
                : "brak";
            const micText = h.hasSource
                ? (h.sourceMuted ? "wyciszony" : (h.sourceVolumePercent + "%"))
                : "brak";
            return "Słuchawki: " + outText + " • Mikrofon: " + micText;
        }
        if (audioController.isMismatched) {
            return "Wyjście i mikrofon na różnych urządzeniach";
        }
        return "Kliknij zestaw, aby przełączyć wyjście dźwięku i mikrofon";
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
