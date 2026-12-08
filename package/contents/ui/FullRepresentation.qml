import QtQuick
import QtQuick.Layouts

import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PlasmaComponents3
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.extras as PlasmaExtras
import org.kde.plasma.plasmoid

Item {
    id: fullRoot

    required property var controller

    readonly property bool onlyUsb: Plasmoid.configuration.onlyUsb
    readonly property bool showVolumeInfo: Plasmoid.configuration.showVolumeInfo
    readonly property bool showMuteButtons: Plasmoid.configuration.showMuteButtons
    readonly property bool showHeader: !(Plasmoid.containmentDisplayHints & PlasmaCore.Types.ContainmentDrawsPlasmoidHeading)
    readonly property int headsetCount: controller.headsetsModel.count
    readonly property real listHeight: headsetCount > 0
        ? Math.min(headsetListView.contentHeight, Kirigami.Units.gridUnit * 24)
        : Math.max(emptyPlaceholder.implicitHeight, Kirigami.Units.gridUnit * 6)
    readonly property real contentPreferredHeight:
        (headerRow.visible ? headerRow.implicitHeight + mainColumn.spacing : 0)
        + (mismatchBanner.visible ? mismatchBanner.implicitHeight + mainColumn.spacing : 0)
        + listHeight
        + mainColumn.anchors.topMargin + mainColumn.anchors.bottomMargin

    implicitWidth: Kirigami.Units.gridUnit * 21
    implicitHeight: contentPreferredHeight

    Layout.minimumWidth: Kirigami.Units.gridUnit * 14
    Layout.minimumHeight: Math.min(contentPreferredHeight, Kirigami.Units.gridUnit * 6)
    Layout.preferredWidth: Kirigami.Units.gridUnit * 21
    Layout.preferredHeight: contentPreferredHeight

    ColumnLayout {
        id: mainColumn
        anchors {
            fill: parent
            margins: Kirigami.Units.smallSpacing * 2
        }
        spacing: Kirigami.Units.smallSpacing * 1.5

        // Header
        RowLayout {
            id: headerRow
            visible: fullRoot.showHeader
            Layout.fillWidth: true
            spacing: Kirigami.Units.smallSpacing

            Kirigami.Icon {
                Layout.preferredWidth: Kirigami.Units.iconSizes.smallMedium
                Layout.preferredHeight: Kirigami.Units.iconSizes.smallMedium
                source: "audio-headset"
            }

            PlasmaExtras.Heading {
                Layout.fillWidth: true
                level: 4
                text: "Headset"
                elide: Text.ElideRight
            }

            Rectangle {
                visible: fullRoot.controller.isMismatched || fullRoot.headsetCount > 0
                radius: height / 2
                implicitWidth: badgeLabel.implicitWidth + Kirigami.Units.smallSpacing * 2
                implicitHeight: badgeLabel.implicitHeight + Kirigami.Units.smallSpacing
                color: fullRoot.controller.isMismatched
                    ? Qt.alpha(Kirigami.Theme.neutralTextColor, 0.18)
                    : Qt.alpha(Kirigami.Theme.highlightColor, 0.15)
                border.width: 1
                border.color: fullRoot.controller.isMismatched
                    ? Kirigami.Theme.neutralTextColor
                    : Qt.alpha(Kirigami.Theme.highlightColor, 0.45)

                PlasmaComponents3.Label {
                    id: badgeLabel
                    anchors.centerIn: parent
                    font.pointSize: Kirigami.Theme.smallFont.pointSize
                    color: fullRoot.controller.isMismatched
                        ? Kirigami.Theme.neutralTextColor
                        : Kirigami.Theme.textColor
                    text: fullRoot.controller.isMismatched
                        ? "Mismatch"
                        : (fullRoot.onlyUsb
                            ? (fullRoot.headsetCount + " USB")
                            : (fullRoot.headsetCount + " dev."))
                }

                MouseArea {
                    id: badgeHover
                    anchors.fill: parent
                    hoverEnabled: true
                    acceptedButtons: Qt.NoButton
                }

                PlasmaComponents3.ToolTip.visible: badgeHover.containsMouse
                PlasmaComponents3.ToolTip.delay: Kirigami.Units.toolTipDelay
                PlasmaComponents3.ToolTip.text: fullRoot.controller.isMismatched
                    ? "Output and microphone are currently set to different devices."
                    : "Number of detected headsets."
            }
        }

        // Mismatch warning banner
        Rectangle {
            id: mismatchBanner
            visible: fullRoot.controller.isMismatched
            Layout.fillWidth: true
            implicitHeight: mismatchLabel.implicitHeight + Kirigami.Units.smallSpacing * 2
            radius: Kirigami.Units.smallSpacing
            color: Qt.alpha(Kirigami.Theme.neutralTextColor, 0.14)
            border.width: 1
            border.color: Qt.alpha(Kirigami.Theme.neutralTextColor, 0.5)

            PlasmaComponents3.Label {
                id: mismatchLabel
                anchors {
                    fill: parent
                    margins: Kirigami.Units.smallSpacing
                }
                text: "Output and microphone are using different devices — click a headset to synchronize them."
                font.pointSize: Kirigami.Theme.smallFont.pointSize
                color: Kirigami.Theme.neutralTextColor
                wrapMode: Text.WordWrap
            }
        }

        // Headset list
        PlasmaComponents3.ScrollView {
            Layout.fillWidth: true
            Layout.fillHeight: true
            visible: fullRoot.headsetCount > 0
            PlasmaComponents3.ScrollBar.horizontal.policy: PlasmaComponents3.ScrollBar.AlwaysOff

            ListView {
                id: headsetListView
                model: fullRoot.controller.headsetsModel
                spacing: Kirigami.Units.smallSpacing
                clip: true
                boundsBehavior: Flickable.StopAtBounds

                delegate: HeadsetRow {
                    width: ListView.view ? ListView.view.width : 0
                    showVolumeInfo: fullRoot.showVolumeInfo
                    showMuteButtons: fullRoot.showMuteButtons

                    onActivated: (sinkName, sourceName) => fullRoot.controller.activateHeadset(sinkName, sourceName)
                    onToggleSinkMute: (sinkName) => fullRoot.controller.toggleSinkMute(sinkName)
                    onToggleSourceMute: (sourceName) => fullRoot.controller.toggleSourceMute(sourceName)
                }
            }
        }

        // Empty state
        PlasmaExtras.PlaceholderMessage {
            id: emptyPlaceholder
            Layout.fillWidth: true
            Layout.fillHeight: true
            visible: fullRoot.headsetCount === 0
            iconName: "audio-headset"
            text: fullRoot.onlyUsb ? "No USB headsets detected" : "No audio devices detected"
            explanation: fullRoot.onlyUsb
                ? "Plug in a USB headset or adjust filters in the widget settings."
                : "Connect an audio device or adjust filters in the widget settings."
        }
    }
}
