import QtQuick
import QtQuick.Layouts

import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PlasmaComponents3

Item {
    id: rowRoot

    required property string deviceKey
    required property string sinkName
    required property string sourceName
    required property string displayName
    required property bool hasSink
    required property bool hasSource
    required property bool isSinkDefault
    required property bool isSourceDefault
    required property bool isActive
    required property bool isPartiallyActive
    required property bool sinkMuted
    required property bool sourceMuted
    required property int sinkVolumePercent
    required property int sourceVolumePercent

    property bool showVolumeInfo: true
    property bool showMuteButtons: true

    signal activated(string sinkName, string sourceName)
    signal toggleSinkMute(string sinkName)
    signal toggleSourceMute(string sourceName)

    readonly property bool hovered: cardMouseArea.containsMouse

    activeFocusOnTab: true
    Accessible.role: Accessible.RadioButton
    Accessible.name: rowRoot.displayName
    Accessible.checked: rowRoot.isActive

    Keys.onSpacePressed: rowRoot.activated(rowRoot.sinkName, rowRoot.sourceName)
    Keys.onReturnPressed: rowRoot.activated(rowRoot.sinkName, rowRoot.sourceName)

    implicitHeight: contentRow.implicitHeight + Kirigami.Units.smallSpacing * 3
    implicitWidth: contentRow.implicitWidth + Kirigami.Units.smallSpacing * 4

    function buildSubtitle() {
        const parts = [];
        if (isPartiallyActive) {
            if (isSinkDefault && !isSourceDefault) {
                parts.push("Tylko wyjście aktywne — kliknij, aby przełączyć też mikrofon");
            } else if (!isSinkDefault && isSourceDefault) {
                parts.push("Tylko mikrofon aktywny — kliknij, aby przełączyć też dźwięk");
            }
            return parts.join(" • ");
        }

        if (hasSink) {
            parts.push(sinkMuted
                ? "Słuchawki: wyciszone"
                : ("Słuchawki: " + sinkVolumePercent + "%"));
        }
        if (hasSource) {
            parts.push(sourceMuted
                ? "Mikrofon: wyciszony"
                : ("Mikrofon: " + sourceVolumePercent + "%"));
        }
        return parts.join("  •  ");
    }

    Rectangle {
        id: cardBg
        anchors.fill: parent
        radius: Kirigami.Units.smallSpacing * 1.5

        color: {
            if (rowRoot.isActive) {
                return Qt.alpha(Kirigami.Theme.highlightColor, rowRoot.hovered ? 0.22 : 0.15);
            }
            if (rowRoot.isPartiallyActive) {
                return Qt.alpha(Kirigami.Theme.neutralTextColor, rowRoot.hovered ? 0.18 : 0.10);
            }
            if (rowRoot.hovered) {
                return Qt.alpha(Kirigami.Theme.textColor, 0.08);
            }
            return Qt.alpha(Kirigami.Theme.backgroundColor, 0.45);
        }

        border.width: (rowRoot.isActive || rowRoot.activeFocus) ? 2 : 1
        border.color: {
            if (rowRoot.isActive) {
                return Kirigami.Theme.highlightColor;
            }
            if (rowRoot.activeFocus) {
                return Kirigami.Theme.focusColor;
            }
            if (rowRoot.isPartiallyActive) {
                return Kirigami.Theme.neutralTextColor;
            }
            if (rowRoot.hovered) {
                return Qt.alpha(Kirigami.Theme.textColor, 0.28);
            }
            return Qt.alpha(Kirigami.Theme.textColor, 0.14);
        }

        Behavior on color {
            ColorAnimation { duration: Kirigami.Units.shortDuration }
        }
        Behavior on border.color {
            ColorAnimation { duration: Kirigami.Units.shortDuration }
        }
    }

    MouseArea {
        id: cardMouseArea
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: rowRoot.activated(rowRoot.sinkName, rowRoot.sourceName)
    }

    RowLayout {
        id: contentRow
        anchors {
            fill: parent
            leftMargin: Kirigami.Units.smallSpacing * 2
            rightMargin: Kirigami.Units.smallSpacing * 2
            topMargin: Kirigami.Units.smallSpacing * 1.5
            bottomMargin: Kirigami.Units.smallSpacing * 1.5
        }
        spacing: Kirigami.Units.smallSpacing * 1.5

        // Selection indicator
        Rectangle {
            Layout.alignment: Qt.AlignVCenter
            width: Kirigami.Units.iconSizes.small
            height: Kirigami.Units.iconSizes.small
            radius: width / 2
            color: rowRoot.isActive ? Kirigami.Theme.highlightColor : "transparent"
            border.width: 2
            border.color: {
                if (rowRoot.isActive) {
                    return Kirigami.Theme.highlightColor;
                }
                if (rowRoot.isPartiallyActive) {
                    return Kirigami.Theme.neutralTextColor;
                }
                return Qt.alpha(Kirigami.Theme.textColor, 0.4);
            }

            Kirigami.Icon {
                anchors.centerIn: parent
                width: Math.round(parent.width * 0.72)
                height: Math.round(parent.height * 0.72)
                source: "checkmark"
                visible: rowRoot.isActive
                color: Kirigami.Theme.highlightedTextColor
            }
        }

        Kirigami.Icon {
            Layout.alignment: Qt.AlignVCenter
            Layout.preferredWidth: Kirigami.Units.iconSizes.medium
            Layout.preferredHeight: Kirigami.Units.iconSizes.medium
            source: "audio-headset"
        }

        ColumnLayout {
            Layout.fillWidth: true
            Layout.alignment: Qt.AlignVCenter
            spacing: 2

            PlasmaComponents3.Label {
                Layout.fillWidth: true
                text: rowRoot.displayName
                font.bold: rowRoot.isActive
                elide: Text.ElideRight
            }

            PlasmaComponents3.Label {
                Layout.fillWidth: true
                visible: rowRoot.showVolumeInfo || rowRoot.isPartiallyActive
                text: rowRoot.buildSubtitle()
                font.pointSize: Kirigami.Theme.smallFont.pointSize
                color: rowRoot.isPartiallyActive
                    ? Kirigami.Theme.neutralTextColor
                    : Kirigami.Theme.disabledTextColor
                elide: Text.ElideRight
            }
        }

        // Quick mute buttons (sitting above the card MouseArea)
        RowLayout {
            visible: rowRoot.showMuteButtons
            Layout.alignment: Qt.AlignVCenter
            spacing: Kirigami.Units.smallSpacing / 2

            PlasmaComponents3.ToolButton {
                visible: rowRoot.hasSink
                icon.name: rowRoot.sinkMuted
                    ? "audio-volume-muted"
                    : "audio-volume-high"
                checked: rowRoot.sinkMuted
                onClicked: rowRoot.toggleSinkMute(rowRoot.sinkName)

                PlasmaComponents3.ToolTip.visible: hovered
                PlasmaComponents3.ToolTip.delay: Kirigami.Units.toolTipDelay
                PlasmaComponents3.ToolTip.text: rowRoot.sinkMuted
                    ? "Odcisz słuchawki"
                    : "Wycisz słuchawki"
            }

            PlasmaComponents3.ToolButton {
                visible: rowRoot.hasSource
                icon.name: rowRoot.sourceMuted
                    ? "microphone-sensitivity-muted"
                    : "microphone-sensitivity-high"
                checked: rowRoot.sourceMuted
                onClicked: rowRoot.toggleSourceMute(rowRoot.sourceName)

                PlasmaComponents3.ToolTip.visible: hovered
                PlasmaComponents3.ToolTip.delay: Kirigami.Units.toolTipDelay
                PlasmaComponents3.ToolTip.text: rowRoot.sourceMuted
                    ? "Odcisz mikrofon"
                    : "Wycisz mikrofon"
            }
        }
    }
}
