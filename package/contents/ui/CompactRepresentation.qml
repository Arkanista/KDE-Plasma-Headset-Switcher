import QtQuick
import QtQuick.Layouts

import org.kde.kirigami as Kirigami
import org.kde.plasma.plasmoid

Item {
    id: compactRoot

    required property var controller
    required property PlasmoidItem plasmoidItem

    Layout.minimumWidth: Kirigami.Units.iconSizes.small
    Layout.minimumHeight: Kirigami.Units.iconSizes.small

    readonly property bool micMuted: !!(controller.activeHeadset && controller.activeHeadset.sourceMuted)
    readonly property bool showStatusDot: micMuted || controller.isMismatched

    Kirigami.Icon {
        anchors.fill: parent
        source: Plasmoid.icon
        active: compactMouse.containsMouse
    }

    Rectangle {
        visible: compactRoot.showStatusDot
        width: Math.max(8, Math.round(parent.width * 0.34))
        height: width
        radius: width / 2
        anchors {
            right: parent.right
            bottom: parent.bottom
        }
        color: compactRoot.micMuted
            ? Kirigami.Theme.negativeTextColor
            : Kirigami.Theme.neutralTextColor
        border.width: 1
        border.color: Kirigami.Theme.backgroundColor
    }

    MouseArea {
        id: compactMouse
        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton | Qt.MiddleButton

        property bool wasExpanded: false

        onPressed: function(mouse) {
            if (mouse.button === Qt.LeftButton) {
                wasExpanded = compactRoot.plasmoidItem.expanded;
            }
        }

        onClicked: function(mouse) {
            if (mouse.button === Qt.MiddleButton) {
                if (compactRoot.controller.activeHeadset && compactRoot.controller.activeHeadset.sourceName) {
                    compactRoot.controller.toggleSourceMute(compactRoot.controller.activeHeadset.sourceName);
                }
            } else {
                compactRoot.plasmoidItem.expanded = !wasExpanded;
            }
        }
    }
}
