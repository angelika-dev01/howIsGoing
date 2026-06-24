import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import QtMultimedia
import org.kde.plasma.plasmoid
import org.kde.plasma.components as PlasmaComponents
import org.kde.kirigami as Kirigami

PlasmoidItem {
    id: root

    property int lastTriggeredBlock: -1

    function intervalLabel(minutes) {
        if (minutes < 60) return minutes + " minutes";
        if (minutes === 60) return "hour";
        return (minutes / 60) + " hours";
    }

    Plasmoid.icon: Qt.resolvedUrl("../icons/bell.svg")

    toolTipMainText: "Cuckoo Alert"
    toolTipSubText: Plasmoid.configuration.soundEnabled
        ? "Bell rings every " + intervalLabel(Plasmoid.configuration.intervalMinutes)
        : "Bell is disabled"

    function soundFileForVariant(variant) {
        switch (variant) {
            case "classic": return "../sounds/bell.wav";
            case "cuckoo-modern": return "../sounds/cuckoo_modern.wav";
            case "cuckoo-classic": return "../sounds/cuckoo_classic.wav";
            case "gong": return "../sounds/gong.wav";
            case "gong-tech": return "../sounds/gong_tech.wav";
            case "boxing-single": return "../sounds/boxing_single.wav";
            case "boxing-double": return "../sounds/boxing_double.wav";
            default: return "../sounds/bell_reverb.wav";
        }
    }

    MediaPlayer {
        id: bellPlayer
        source: Qt.resolvedUrl(root.soundFileForVariant(Plasmoid.configuration.soundVariant))
        audioOutput: AudioOutput {}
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

        MouseArea {
            anchors.fill: parent
            onClicked: {
                Plasmoid.configuration.soundEnabled = !Plasmoid.configuration.soundEnabled;
            }
        }
    }

    fullRepresentation: Item {
        implicitWidth: Kirigami.Units.gridUnit * 12
        implicitHeight: Kirigami.Units.gridUnit * 4

        ColumnLayout {
            anchors.centerIn: parent

            QQC2.Label {
                text: "Cuckoo Alert"
                font.bold: true
                Layout.alignment: Qt.AlignHCenter
            }

            QQC2.Switch {
                Layout.alignment: Qt.AlignHCenter
                text: Plasmoid.configuration.soundEnabled ? "ON" : "OFF"
                checked: Plasmoid.configuration.soundEnabled
                onToggled: Plasmoid.configuration.soundEnabled = checked
            }
        }
    }
}
