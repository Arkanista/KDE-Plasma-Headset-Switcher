import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts

import org.kde.kcmutils as KCM
import org.kde.kirigami as Kirigami

KCM.SimpleKCM {
    id: configPage

    property alias cfg_onlyUsb: onlyUsbCheck.checked
    property alias cfg_requireBoth: requireBothCheck.checked
    property alias cfg_moveActiveStreams: moveActiveStreamsCheck.checked
    property alias cfg_wakeMicOnSwitch: wakeMicOnSwitchCheck.checked
    property alias cfg_showVolumeInfo: showVolumeInfoCheck.checked
    property alias cfg_showMuteButtons: showMuteButtonsCheck.checked
    property alias cfg_showTrayIcon: showTrayIconCheck.checked
    property string cfg_customNames: "{}"
    property string cfg_hiddenDevices: "[]"

    property bool cfg_onlyUsbDefault
    property bool cfg_requireBothDefault
    property bool cfg_moveActiveStreamsDefault
    property bool cfg_wakeMicOnSwitchDefault
    property bool cfg_showVolumeInfoDefault
    property bool cfg_showMuteButtonsDefault
    property bool cfg_showTrayIconDefault
    property string cfg_customNamesDefault: "{}"
    property string cfg_hiddenDevicesDefault: "[]"

    AudioController {
        id: previewController
        onlyUsb: false
        requireBoth: false
    }

    function getCustomNamesMap() {
        try {
            const parsed = JSON.parse(cfg_customNames || "{}");
            return (parsed && typeof parsed === "object" && !Array.isArray(parsed)) ? parsed : {};
        } catch (e) {
            return {};
        }
    }

    function setCustomName(deviceKey, newName) {
        const map = getCustomNamesMap();
        const trimmed = (newName || "").trim();
        if (trimmed.length > 0) {
            map[deviceKey] = trimmed;
        } else {
            delete map[deviceKey];
        }
        cfg_customNames = JSON.stringify(map);
    }

    function getHiddenList() {
        try {
            const parsed = JSON.parse(cfg_hiddenDevices || "[]");
            return Array.isArray(parsed) ? parsed : [];
        } catch (e) {
            return [];
        }
    }

    function isDeviceVisible(deviceKey) {
        return getHiddenList().indexOf(deviceKey) === -1;
    }

    function setDeviceVisible(deviceKey, visible) {
        const list = getHiddenList().filter(function(k) { return k !== deviceKey; });
        if (!visible) {
            list.push(deviceKey);
        }
        cfg_hiddenDevices = JSON.stringify(list);
    }

    Kirigami.FormLayout {
        QQC2.CheckBox {
            id: onlyUsbCheck
            Kirigami.FormData.label: "Filtering:"
            text: "USB devices only"
        }

        QQC2.CheckBox {
            id: requireBothCheck
            text: "Require both headphones and microphone"
        }

        QQC2.CheckBox {
            id: moveActiveStreamsCheck
            Kirigami.FormData.label: "Switching:"
            text: "Move active streams to the selected headset (excluding EasyEffects/virtual devices)"
        }

        QQC2.CheckBox {
            id: wakeMicOnSwitchCheck
            text: "Wake microphone hardware on switch (fixes silent USB mics after sleep)"
        }

        QQC2.CheckBox {
            id: showVolumeInfoCheck
            Kirigami.FormData.label: "Appearance:"
            text: "Show volume and mute status"
        }

        QQC2.CheckBox {
            id: showMuteButtonsCheck
            text: "Show quick mute buttons"
        }

        QQC2.CheckBox {
            id: showTrayIconCheck
            text: "Show icon in System Tray"
        }

        Item {
            Kirigami.FormData.isSection: true
            Kirigami.FormData.label: "Detected devices (custom names and visibility)"
        }

        QQC2.Label {
            visible: previewController.allPhysicalDevicesModel.count === 0
            text: "No physical audio devices detected."
            color: Kirigami.Theme.disabledTextColor
        }

        ColumnLayout {
            Kirigami.FormData.label: "Devices:"
            Layout.fillWidth: true
            spacing: Kirigami.Units.smallSpacing

            Repeater {
                model: previewController.allPhysicalDevicesModel

                delegate: RowLayout {
                    id: deviceRow

                    required property string deviceKey
                    required property string defaultDisplayName
                    required property bool isUsb

                    Layout.fillWidth: true
                    spacing: Kirigami.Units.smallSpacing

                    QQC2.CheckBox {
                        id: visibleCheck
                        Component.onCompleted: checked = configPage.isDeviceVisible(deviceRow.deviceKey)
                        Connections {
                            target: configPage
                            function onCfg_hiddenDevicesChanged() {
                                visibleCheck.checked = configPage.isDeviceVisible(deviceRow.deviceKey);
                            }
                        }
                        onToggled: configPage.setDeviceVisible(deviceRow.deviceKey, checked)

                        QQC2.ToolTip.visible: hovered
                        QQC2.ToolTip.delay: Kirigami.Units.toolTipDelay
                        QQC2.ToolTip.text: "Show this device in the widget"
                    }

                    QQC2.TextField {
                        id: nameField
                        Layout.fillWidth: true
                        Layout.minimumWidth: Kirigami.Units.gridUnit * 12
                        placeholderText: deviceRow.defaultDisplayName
                        Component.onCompleted: {
                            const map = configPage.getCustomNamesMap();
                            text = map[deviceRow.deviceKey] || "";
                        }
                        Connections {
                            target: configPage
                            function onCfg_customNamesChanged() {
                                if (!nameField.activeFocus) {
                                    const map = configPage.getCustomNamesMap();
                                    nameField.text = map[deviceRow.deviceKey] || "";
                                }
                            }
                        }
                        onTextEdited: configPage.setCustomName(deviceRow.deviceKey, text)
                    }

                    QQC2.Label {
                        text: deviceRow.isUsb ? "[USB]" : "[Other]"
                        color: Kirigami.Theme.disabledTextColor
                        font.pointSize: Kirigami.Theme.smallFont.pointSize
                    }
                }
            }
        }
    }
}
