import QtQuick
import org.kde.plasma.private.volume as PA
import org.kde.kitemmodels as KItemModels

Item {
    id: controller
    visible: false

    // Configuration inputs (bound from Plasmoid.configuration in main.qml)
    property bool onlyUsb: true
    property bool requireBoth: true
    property bool moveActiveStreams: true
    property bool wakeMicOnSwitch: true
    property string customNamesJson: "{}"
    property string hiddenDevicesJson: "[]"

    // State for restoring the temporary hardware microphone wake-up nudge
    property string pendingWakeSourceName: ""
    property real pendingWakeOriginalVolume: 0
    property bool wakeNeedsRestore: false

    // Exposed reactive models and state (primitive values only — no raw C++ pointers)
    readonly property alias headsetsModel: headsetsListModel
    readonly property alias allPhysicalDevicesModel: allPhysicalListModel
    property var activeHeadset: null
    property bool isMismatched: false
    property string defaultSinkName: ""
    property string defaultSourceName: ""

    onOnlyUsbChanged: rebuildTimer.restart()
    onRequireBothChanged: rebuildTimer.restart()
    onCustomNamesJsonChanged: rebuildTimer.restart()
    onHiddenDevicesJsonChanged: rebuildTimer.restart()

    ListModel { id: headsetsListModel }
    ListModel { id: allPhysicalListModel }

    PA.CardModel { id: cardModel }
    PA.SinkModel { id: sinkModel }
    PA.SourceModel { id: sourceModel }
    PA.SinkInputModel { id: sinkInputModel }
    PA.SourceOutputModel { id: sourceOutputModel }

    Timer {
        id: rebuildTimer
        interval: 50
        repeat: false
        onTriggered: controller.rebuild()
    }

    // Nudge the hardware capture mixer after switching so USB headsets waking from
    // sleep send a real USB volume packet, then immediately restore original volume.
    Timer {
        id: wakePhase1Timer
        interval: 150
        repeat: false
        onTriggered: {
            const sourceName = controller.pendingWakeSourceName;
            if (!controller.wakeMicOnSwitch || !sourceName) {
                controller.pendingWakeSourceName = "";
                return;
            }
            const src = controller.findSourceByName(sourceName);
            if (!src || src.muted || !src.volumeWritable) {
                controller.pendingWakeSourceName = "";
                return;
            }
            const origVol = src.volume;
            const base = src.baseVolume > 0 ? src.baseVolume : 65536;
            const step = Math.max(1000, Math.round(base * 0.05));
            let nudgedVol = origVol;
            if (origVol >= base) {
                nudgedVol = Math.round(base * 0.95);
            } else if (origVol > step) {
                nudgedVol = origVol - step;
            } else {
                nudgedVol = origVol + step;
            }
            if (nudgedVol === origVol) {
                controller.pendingWakeSourceName = "";
                return;
            }
            controller.pendingWakeOriginalVolume = origVol;
            controller.wakeNeedsRestore = true;
            src.volume = nudgedVol;
            wakeRestoreTimer.restart();
        }
    }

    Timer {
        id: wakeRestoreTimer
        interval: 120
        repeat: false
        onTriggered: controller.restorePendingWake()
    }

    Component.onDestruction: restorePendingWake()

    Connections {
        target: cardModel
        function onRowsInserted() { rebuildTimer.restart() }
        function onRowsRemoved() { rebuildTimer.restart() }
        function onModelReset() { rebuildTimer.restart() }
        function onDataChanged() { rebuildTimer.restart() }
        function onCountChanged() { rebuildTimer.restart() }
    }

    Connections {
        target: sinkModel
        function onRowsInserted() { rebuildTimer.restart() }
        function onRowsRemoved() { rebuildTimer.restart() }
        function onModelReset() { rebuildTimer.restart() }
        function onDataChanged() { rebuildTimer.restart() }
        function onCountChanged() { rebuildTimer.restart() }
    }

    Connections {
        target: sourceModel
        function onRowsInserted() { rebuildTimer.restart() }
        function onRowsRemoved() { rebuildTimer.restart() }
        function onModelReset() { rebuildTimer.restart() }
        function onDataChanged() { rebuildTimer.restart() }
        function onCountChanged() { rebuildTimer.restart() }
    }

    Connections {
        target: PA.PreferredDevice
        function onSinkChanged() { rebuildTimer.restart() }
        function onSourceChanged() { rebuildTimer.restart() }
    }

    Component.onCompleted: rebuildTimer.restart()

    readonly property var modelKeys: [
        "deviceKey",
        "sinkName",
        "sourceName",
        "hasSink",
        "hasSource",
        "isUsb",
        "defaultDisplayName",
        "displayName",
        "isHidden",
        "isSinkDefault",
        "isSourceDefault",
        "isActive",
        "isPartiallyActive",
        "sinkMuted",
        "sourceMuted",
        "sinkVolumePercent",
        "sourceVolumePercent"
    ]

    function parseJsonSafe(raw, fallback) {
        if (!raw || typeof raw !== "string") {
            return fallback;
        }
        try {
            const parsed = JSON.parse(raw);
            return parsed !== null && typeof parsed === "object" ? parsed : fallback;
        } catch (e) {
            return fallback;
        }
    }

    function getPulseObjectRole(model) {
        if (!model) {
            return -1;
        }
        let roleId = -1;
        try {
            roleId = model.role("PulseObject");
        } catch (e) {
            roleId = -1;
        }
        if (roleId < 0 && model.KItemModels && model.KItemModels.KRoleNames) {
            roleId = model.KItemModels.KRoleNames.role("PulseObject");
        }
        return roleId;
    }

    function collectObjects(model) {
        const result = [];
        if (!model) {
            return result;
        }
        const roleId = getPulseObjectRole(model);
        if (roleId < 0) {
            return result;
        }
        const count = model.rowCount();
        for (let i = 0; i < count; i++) {
            const obj = model.data(model.index(i, 0), roleId);
            if (obj) {
                result.push(obj);
            }
        }
        return result;
    }

    function getProps(obj) {
        if (!obj) {
            return {};
        }
        if (obj.pulseProperties && Object.keys(obj.pulseProperties).length > 0) {
            return obj.pulseProperties;
        }
        return obj.properties || {};
    }

    function isVirtual(dev) {
        if (!dev) {
            return true;
        }
        if (dev.virtualDevice === true) {
            return true;
        }
        const name = dev.name || "";
        if (name === "auto_null" || name.endsWith(".monitor") || name.indexOf("easyeffects") !== -1) {
            return true;
        }
        const props = getProps(dev);
        if (props["node.virtual"] === "true" || props["node.virtual"] === true) {
            return true;
        }
        return false;
    }

    function normalizeDevicePrefix(name) {
        if (!name) {
            return "";
        }
        let stripped = name.replace(/^alsa_(output|input)\./, "");
        const lastDot = stripped.lastIndexOf(".");
        if (lastDot > 0) {
            stripped = stripped.substring(0, lastDot);
        }
        return stripped;
    }

    function groupingKeyForDevice(dev) {
        const invalidCard = 4294967295;
        if (dev.cardIndex !== undefined && dev.cardIndex !== null && dev.cardIndex !== invalidCard) {
            return "card:" + dev.cardIndex;
        }
        const props = getProps(dev);
        if (props["device.bus-id"]) {
            return "busid:" + props["device.bus-id"];
        }
        if (props["device.bus_path"]) {
            return "buspath:" + props["device.bus_path"];
        }
        return "name:" + normalizeDevicePrefix(dev.name || "");
    }

    function cleanDescription(desc) {
        if (!desc) {
            return "";
        }
        return desc
            .replace(/\s+Analogowe stereo$/i, "")
            .replace(/\s+Analog Stereo$/i, "")
            .replace(/\s+Mono$/i, "")
            .trim();
    }

    function volumePercent(dev) {
        if (!dev) {
            return 0;
        }
        const base = dev.baseVolume > 0 ? dev.baseVolume : 65536;
        return Math.round((dev.volume / base) * 100);
    }

    // Update a ListModel in place so delegates, animations, and input focus stay intact.
    function syncListModel(listModel, newItems) {
        const targetKeys = {};
        for (let i = 0; i < newItems.length; i++) {
            targetKeys[newItems[i].deviceKey] = true;
        }

        for (let i = listModel.count - 1; i >= 0; i--) {
            const existing = listModel.get(i);
            if (!targetKeys[existing.deviceKey]) {
                listModel.remove(i);
            }
        }

        for (let i = 0; i < newItems.length; i++) {
            const target = newItems[i];
            let existingIdx = -1;
            for (let j = i; j < listModel.count; j++) {
                if (listModel.get(j).deviceKey === target.deviceKey) {
                    existingIdx = j;
                    break;
                }
            }

            if (existingIdx === -1) {
                listModel.insert(i, target);
            } else {
                if (existingIdx !== i) {
                    listModel.move(existingIdx, i, 1);
                }
                const current = listModel.get(i);
                for (let k = 0; k < modelKeys.length; k++) {
                    const key = modelKeys[k];
                    if (current[key] !== target[key]) {
                        listModel.setProperty(i, key, target[key]);
                    }
                }
            }
        }
    }

    function findDeviceByName(model, name) {
        if (!name) {
            return null;
        }
        const objects = collectObjects(model);
        for (let i = 0; i < objects.length; i++) {
            if (objects[i].name === name) {
                return objects[i];
            }
        }
        return null;
    }

    function findSinkByName(name) {
        return findDeviceByName(sinkModel, name);
    }

    function findSourceByName(name) {
        return findDeviceByName(sourceModel, name);
    }

    function rebuild() {
        const customNames = parseJsonSafe(customNamesJson, {});
        const hiddenArr = parseJsonSafe(hiddenDevicesJson, []);
        const hiddenSet = {};
        if (Array.isArray(hiddenArr)) {
            for (let i = 0; i < hiddenArr.length; i++) {
                hiddenSet[hiddenArr[i]] = true;
            }
        }

        const cardsByIndex = {};
        const cards = collectObjects(cardModel);
        for (let i = 0; i < cards.length; i++) {
            const card = cards[i];
            cardsByIndex[card.index] = card;
        }

        const sinks = collectObjects(sinkModel);
        const sources = collectObjects(sourceModel);

        const groups = {};
        const groupOrder = [];

        function ensureGroup(dev) {
            const key = groupingKeyForDevice(dev);
            if (!groups[key]) {
                const invalidCard = 4294967295;
                const card = (dev.cardIndex !== undefined && dev.cardIndex !== null && dev.cardIndex !== invalidCard)
                    ? (cardsByIndex[dev.cardIndex] || null)
                    : null;
                groups[key] = {
                    groupKey: key,
                    card: card,
                    sink: null,
                    source: null
                };
                groupOrder.push(key);
            }
            return groups[key];
        }

        let fallbackDefaultSink = null;
        let fallbackDefaultSource = null;

        for (let i = 0; i < sinks.length; i++) {
            const sink = sinks[i];
            if (isVirtual(sink)) {
                continue;
            }
            const g = ensureGroup(sink);
            if (!g.sink || sink.default) {
                g.sink = sink;
            }
            if (sink.default) {
                fallbackDefaultSink = sink;
            }
        }

        for (let i = 0; i < sources.length; i++) {
            const source = sources[i];
            if (isVirtual(source)) {
                continue;
            }
            const g = ensureGroup(source);
            if (!g.source || source.default) {
                g.source = source;
            }
            if (source.default) {
                fallbackDefaultSource = source;
            }
        }

        const prefSink = PA.PreferredDevice.sink || fallbackDefaultSink;
        const prefSource = PA.PreferredDevice.source || fallbackDefaultSource;

        defaultSinkName = prefSink ? (prefSink.description || prefSink.name || "") : "";
        defaultSourceName = prefSource ? (prefSource.description || prefSource.name || "") : "";

        const allDevices = [];
        const filteredDevices = [];
        let foundActive = null;

        for (let i = 0; i < groupOrder.length; i++) {
            const g = groups[groupOrder[i]];
            const card = g.card;
            const sink = g.sink;
            const source = g.source;

            const cardProps = getProps(card);
            const sinkProps = getProps(sink);
            const sourceProps = getProps(source);

            const sinkName = sink ? (sink.name || "") : "";
            const sourceName = source ? (source.name || "") : "";

            const deviceKey = (card && card.name)
                || sinkProps["device.bus-id"]
                || sourceProps["device.bus-id"]
                || sinkName
                || sourceName;

            const isUsb = cardProps["device.bus"] === "usb"
                || sinkProps["device.bus"] === "usb"
                || sourceProps["device.bus"] === "usb"
                || deviceKey.indexOf(".usb-") !== -1
                || sinkName.indexOf(".usb-") !== -1
                || sourceName.indexOf(".usb-") !== -1;

            const rawName = cardProps["device.product.name"]
                || sinkProps["device.product.name"]
                || sourceProps["device.product.name"]
                || cardProps["device.description"]
                || sinkProps["device.description"]
                || sourceProps["device.description"]
                || (sink ? cleanDescription(sink.description) : "")
                || (source ? cleanDescription(source.description) : "")
                || deviceKey;

            const defaultDisplayName = rawName || deviceKey;
            const displayName = (customNames[deviceKey] && customNames[deviceKey].trim().length > 0)
                ? customNames[deviceKey].trim()
                : defaultDisplayName;

            const isSinkDefault = sink !== null
                && (sink.default || (prefSink !== null && prefSink.name === sinkName));
            const isSourceDefault = source !== null
                && (source.default || (prefSource !== null && prefSource.name === sourceName));

            const hasBoth = sink !== null && source !== null;
            const isActive = hasBoth
                ? (isSinkDefault && isSourceDefault)
                : (isSinkDefault || isSourceDefault);
            const isPartiallyActive = !isActive && (isSinkDefault || isSourceDefault);

            const entry = {
                deviceKey: deviceKey,
                sinkName: sinkName,
                sourceName: sourceName,
                hasSink: sink !== null,
                hasSource: source !== null,
                isUsb: isUsb,
                defaultDisplayName: defaultDisplayName,
                displayName: displayName,
                isHidden: !!hiddenSet[deviceKey],
                isSinkDefault: isSinkDefault,
                isSourceDefault: isSourceDefault,
                isActive: isActive,
                isPartiallyActive: isPartiallyActive,
                sinkMuted: sink ? !!sink.muted : false,
                sourceMuted: source ? !!source.muted : false,
                sinkVolumePercent: volumePercent(sink),
                sourceVolumePercent: volumePercent(source)
            };

            allDevices.push(entry);

            if (onlyUsb && !entry.isUsb) {
                continue;
            }
            if (requireBoth && (!entry.hasSink || !entry.hasSource)) {
                continue;
            }
            if (entry.isHidden) {
                continue;
            }
            filteredDevices.push(entry);
            if (entry.isActive && !foundActive) {
                foundActive = entry;
            }
        }

        const byName = function(a, b) {
            return a.displayName.localeCompare(b.displayName);
        };
        allDevices.sort(byName);
        filteredDevices.sort(byName);

        let mismatch = false;
        if (prefSink && prefSource && !isVirtual(prefSink) && !isVirtual(prefSource)) {
            mismatch = groupingKeyForDevice(prefSink) !== groupingKeyForDevice(prefSource);
        }

        syncListModel(allPhysicalListModel, allDevices);
        syncListModel(headsetsListModel, filteredDevices);
        activeHeadset = foundActive;
        isMismatched = mismatch;
    }

    function activateHeadset(sinkName, sourceName) {
        const targetSink = findSinkByName(sinkName);
        const targetSource = findSourceByName(sourceName);

        if (targetSink) {
            targetSink.default = true;
        }
        if (targetSource) {
            targetSource.default = true;
        }

        if (moveActiveStreams) {
            const virtualSinkIndices = {};
            const allSinks = collectObjects(sinkModel);
            for (let i = 0; i < allSinks.length; i++) {
                if (isVirtual(allSinks[i])) {
                    virtualSinkIndices[allSinks[i].index] = true;
                }
            }

            const virtualSourceIndices = {};
            const allSources = collectObjects(sourceModel);
            for (let i = 0; i < allSources.length; i++) {
                if (isVirtual(allSources[i])) {
                    virtualSourceIndices[allSources[i].index] = true;
                }
            }

            if (targetSink) {
                const sinkInputs = collectObjects(sinkInputModel);
                for (let i = 0; i < sinkInputs.length; i++) {
                    const stream = sinkInputs[i];
                    if (stream && !stream.virtualStream
                        && !virtualSinkIndices[stream.deviceIndex]
                        && stream.deviceIndex !== targetSink.index) {
                        stream.deviceIndex = targetSink.index;
                    }
                }
            }

            if (targetSource) {
                const sourceOutputs = collectObjects(sourceOutputModel);
                for (let i = 0; i < sourceOutputs.length; i++) {
                    const stream = sourceOutputs[i];
                    if (stream && !stream.virtualStream
                        && !virtualSourceIndices[stream.deviceIndex]
                        && stream.deviceIndex !== targetSource.index) {
                        stream.deviceIndex = targetSource.index;
                    }
                }
            }
        }

        if (wakeMicOnSwitch && targetSource && !targetSource.muted && targetSource.volumeWritable) {
            scheduleMicWake(sourceName);
        } else {
            restorePendingWake();
        }

        rebuildTimer.restart();
    }

    function restorePendingWake() {
        wakePhase1Timer.stop();
        wakeRestoreTimer.stop();
        const sourceName = pendingWakeSourceName;
        const origVol = pendingWakeOriginalVolume;
        const needsRestore = wakeNeedsRestore;
        pendingWakeSourceName = "";
        wakeNeedsRestore = false;

        if (needsRestore && sourceName) {
            const src = findSourceByName(sourceName);
            if (src && src.volumeWritable) {
                src.volume = origVol;
            }
            rebuildTimer.restart();
        }
    }

    function scheduleMicWake(sourceName) {
        restorePendingWake();
        if (!wakeMicOnSwitch || !sourceName) {
            return;
        }
        pendingWakeSourceName = sourceName;
        wakePhase1Timer.restart();
    }

    function toggleSinkMute(sinkName) {
        const targetSink = findSinkByName(sinkName);
        if (!targetSink) {
            return;
        }
        targetSink.muted = !targetSink.muted;
        rebuildTimer.restart();
    }

    function toggleSourceMute(sourceName) {
        const targetSource = findSourceByName(sourceName);
        if (!targetSource) {
            return;
        }
        targetSource.muted = !targetSource.muted;
        rebuildTimer.restart();
    }
}
