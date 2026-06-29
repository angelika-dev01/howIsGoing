import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import QtMultimedia
import org.kde.plasma.plasmoid
import org.kde.plasma.components as PlasmaComponents
import org.kde.kirigami as Kirigami
import org.kde.plasma.plasma5support as P5Support

PlasmoidItem {
    id: root

    property int lastTriggeredBlock: {
        var now = new Date();
        var totalMinutes = now.getHours() * 60 + now.getMinutes();
        var interval = Plasmoid.configuration.intervalMinutes || 60;
        return Math.floor(totalMinutes / interval);
    }
    property bool promptActive: false
    property bool promptIsAuto: false

    function intervalLabel(minutes) {
        if (minutes < 60) return minutes + " minutes";
        if (minutes === 60) return "hour";
        return (minutes / 60) + " hours";
    }

    Plasmoid.icon: Qt.resolvedUrl("../icons/bell.svg")

    toolTipMainText: "How Is Going"
    toolTipSubText: Plasmoid.configuration.soundEnabled
        ? "Bell rings every " + intervalLabel(Plasmoid.configuration.intervalMinutes)
        : "Bell is disabled"

    function nextRingTimes(intervalMinutes) {
        var now = new Date();
        var total = now.getHours() * 60 + now.getMinutes();
        var next = (Math.floor(total / intervalMinutes) + 1) * intervalMinutes;
        var times = [];
        for (var i = 0; i < 5; i++) {
            var t = (next + i * intervalMinutes) % (24 * 60);
            var h = Math.floor(t / 60);
            var m = t % 60;
            times.push((h < 10 ? "0" : "") + h + ":" + (m < 10 ? "0" : "") + m);
        }
        return times.join("  ·  ");
    }

    function soundFileForVariant(variant) {
        switch (variant) {
            case "classic": return "../sounds/bell.wav";
            case "cuckoo-modern": return "../sounds/cuckoo_modern.wav";
            case "cuckoo-classic": return "../sounds/cuckoo_classic.wav";
            case "gong": return "../sounds/gong.wav";
            case "gong-tech": return "../sounds/gong_tech.wav";
            case "boxing-single": return "../sounds/boxing_single.wav";
            case "boxing-double": return "../sounds/boxing_double.wav";
            case "gong-real": return "../sounds/gong_real.wav";
            case "cuckoo-real": return "../sounds/cuckoo_real.wav";
            case "cuckoobird-real": return "../sounds/cuckoobird_real.wav";
            default: return "../sounds/bell_reverb.wav";
        }
    }

    MediaPlayer {
        id: bellPlayer
        source: Qt.resolvedUrl(root.soundFileForVariant(Plasmoid.configuration.soundVariant))
        audioOutput: AudioOutput {}
    }

    P5Support.DataSource {
        id: runner
        engine: "executable"
        connectedSources: []
        onNewData: {
            disconnectSource(sourceName)
        }
    }

    function saveEntry(text, isAuto) {
        var scriptPath = Qt.resolvedUrl("../scripts/save_entry.py").toString().replace("file://", "")
        var saveFolder = Plasmoid.configuration.saveFolder
        var interval = Plasmoid.configuration.intervalMinutes
        var mode = isAuto ? "auto" : "manual"
        var safeText = text.replace(/'/g, "'\"'\"'")
        var safeFolder = saveFolder.replace(/'/g, "'\"'\"'")
        runner.connectSource(
            "printf '%s' '" + safeText + "' | python3 " + scriptPath + " '" + safeFolder + "' " + interval + " " + mode
        )
    }

    Timer {
        interval: 1000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: {
            var now = new Date();
            var totalMinutes = now.getHours() * 60 + now.getMinutes();
            var interval = Plasmoid.configuration.intervalMinutes || 60;
            var block = Math.floor(totalMinutes / interval);
            if (totalMinutes % interval === 0 && root.lastTriggeredBlock !== block) {
                root.lastTriggeredBlock = block;
                if (Plasmoid.configuration.soundEnabled) {
                    bellPlayer.stop();
                    bellPlayer.play();
                    if (Plasmoid.configuration.popupEnabled) {
                        root.promptIsAuto = true;
                        root.promptActive = true;
                        root.expanded = true;
                    }
                }
            }
        }
    }

    compactRepresentation: Item {
        id: compactRoot
        implicitWidth: rowLayout.implicitWidth + Kirigami.Units.smallSpacing * 2
        implicitHeight: Kirigami.Units.iconSizes.small
        Layout.minimumWidth: implicitWidth
        Layout.minimumHeight: implicitHeight

        // MouseArea first so the RowLayout children render on top and receive clicks first
        MouseArea {
            anchors.fill: parent
            onClicked: root.expanded = !root.expanded
        }

        RowLayout {
            id: rowLayout
            anchors.centerIn: parent
            spacing: Kirigami.Units.smallSpacing

            Kirigami.Icon {
                source: Qt.resolvedUrl("../icons/bell.svg")
                isMask: true
                color: Kirigami.Theme.textColor
                Layout.preferredWidth: Kirigami.Units.iconSizes.small
                Layout.preferredHeight: Kirigami.Units.iconSizes.small
                opacity: Plasmoid.configuration.soundEnabled ? 1.0 : 0.45
            }

            QQC2.Label {
                text: Plasmoid.configuration.soundEnabled ? "ON" : "OFF"
                font.bold: true
                color: Kirigami.Theme.textColor
                opacity: Plasmoid.configuration.soundEnabled ? 1.0 : 0.6
            }
        }
    }

    fullRepresentation: Item {
        implicitWidth: Kirigami.Units.gridUnit * 28
        implicitHeight: root.promptActive ? Kirigami.Units.gridUnit * 14 : Kirigami.Units.gridUnit * 8

        Behavior on implicitHeight {
            NumberAnimation { duration: 150 }
        }

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: Kirigami.Units.smallSpacing * 2
            spacing: Kirigami.Units.smallSpacing

            QQC2.Label {
                text: "How Is Going"
                font.bold: true
                Layout.alignment: Qt.AlignHCenter
            }

            // Interval selector — always visible
            RowLayout {
                Layout.alignment: Qt.AlignHCenter
                spacing: Kirigami.Units.smallSpacing

                QQC2.Label { text: "Ring every:" }

                QQC2.ComboBox {
                    id: intervalCombo
                    textRole: "text"
                    model: ListModel {
                        ListElement { text: "5 minutes";  value: 5  }
                        ListElement { text: "15 minutes"; value: 15 }
                        ListElement { text: "30 minutes"; value: 30 }
                        ListElement { text: "1 hour";     value: 60 }
                        ListElement { text: "Custom";     value: -1 }
                    }
                    Component.onCompleted: {
                        var val = Plasmoid.configuration.intervalMinutes
                        for (var i = 0; i < model.count - 1; i++) {
                            if (model.get(i).value === val) { currentIndex = i; return; }
                        }
                        currentIndex = model.count - 1
                    }
                    onActivated: {
                        if (model.get(currentIndex).value !== -1)
                            Plasmoid.configuration.intervalMinutes = model.get(currentIndex).value
                    }
                }

                QQC2.SpinBox {
                    visible: intervalCombo.currentIndex === intervalCombo.model.count - 1
                    from: 1
                    to: 480
                    value: Plasmoid.configuration.intervalMinutes
                    onValueModified: Plasmoid.configuration.intervalMinutes = value
                }
            }

            // Normal mode
            RowLayout {
                visible: !root.promptActive
                Layout.fillWidth: true
                spacing: Kirigami.Units.smallSpacing

                QQC2.Button {
                    Layout.fillWidth: true
                    text: "Log now"
                    icon.name: "document-edit"
                    onClicked: {
                        root.promptIsAuto = false
                        root.promptActive = true
                        activityInput.forceActiveFocus()
                    }
                }

                QQC2.Button {
                    text: "Open log folder"
                    icon.name: "folder-open"
                    onClicked: runner.connectSource("xdg-open " + Plasmoid.configuration.saveFolder)
                }
            }

            ColumnLayout {
                visible: !root.promptActive
                Layout.alignment: Qt.AlignHCenter
                spacing: Kirigami.Units.smallSpacing

                QQC2.Switch {
                    text: Plasmoid.configuration.soundEnabled ? "Bell: ON" : "Bell: OFF"
                    checked: Plasmoid.configuration.soundEnabled
                    onToggled: Plasmoid.configuration.soundEnabled = checked
                    Layout.alignment: Qt.AlignHCenter
                }

                QQC2.Switch {
                    text: "Ask for a log (show popup)"
                    checked: Plasmoid.configuration.popupEnabled
                    onToggled: Plasmoid.configuration.popupEnabled = checked
                    Layout.alignment: Qt.AlignHCenter
                }
            }

            // Prompt mode
            QQC2.Label {
                visible: root.promptActive
                Layout.maximumHeight: root.promptActive ? implicitHeight : 0
                text: "What have you been up to?"
                wrapMode: Text.WordWrap
                Layout.fillWidth: true
                horizontalAlignment: Text.AlignHCenter
            }

            QQC2.TextArea {
                id: activityInput
                visible: root.promptActive
                Layout.fillWidth: true
                Layout.preferredHeight: root.promptActive ? Kirigami.Units.gridUnit * 4 : 0
                Layout.maximumHeight: root.promptActive ? Kirigami.Units.gridUnit * 4 : 0
                placeholderText: "Describe your activity..."
                wrapMode: Text.WordWrap

                Keys.onReturnPressed: (event) => {
                    if (text.trim().length > 0) {
                        root.saveEntry(text, root.promptIsAuto)
                        text = ""
                        root.promptActive = false
                        root.expanded = false
                    }
                }
                Keys.onEnterPressed: (event) => {
                    if (text.trim().length > 0) {
                        root.saveEntry(text, root.promptIsAuto)
                        text = ""
                        root.promptActive = false
                        root.expanded = false
                    }
                }
            }

            RowLayout {
                visible: root.promptActive
                Layout.maximumHeight: root.promptActive ? implicitHeight : 0
                Layout.alignment: Qt.AlignHCenter
                spacing: Kirigami.Units.smallSpacing

                QQC2.Button {
                    text: "Save"
                    icon.name: "document-save"
                    enabled: activityInput.text.trim().length > 0
                    onClicked: {
                        root.saveEntry(activityInput.text, root.promptIsAuto)
                        activityInput.text = ""
                        root.promptActive = false
                        root.expanded = false
                    }
                }

                QQC2.Button {
                    text: "Skip"
                    icon.name: "dialog-cancel"
                    onClicked: {
                        activityInput.text = ""
                        root.promptActive = false
                        root.expanded = false
                    }
                }
            }
        }
    }
}
