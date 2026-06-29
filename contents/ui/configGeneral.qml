import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2
import QtMultimedia
import org.kde.kcmutils as KCM
import org.kde.kirigami as Kirigami

KCM.SimpleKCM {
    id: page

    property int cfg_intervalMinutes: 60
    property string cfg_soundVariant: "reverb"
    property string cfg_saveFolder: "~/howIsGoing"
    property bool cfg_popupEnabled: true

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
        return times.join(", ");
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
        id: previewPlayer
        audioOutput: AudioOutput {}
    }

    ColumnLayout {
        RowLayout {
            QQC2.Label { text: "Ring every:" }

            QQC2.ComboBox {
                id: cfgIntervalCombo
                textRole: "text"
                model: ListModel {
                    ListElement { text: "5 minutes";  value: 5  }
                    ListElement { text: "15 minutes"; value: 15 }
                    ListElement { text: "30 minutes"; value: 30 }
                    ListElement { text: "1 hour";     value: 60 }
                    ListElement { text: "Custom";     value: -1 }
                }
                Component.onCompleted: {
                    var val = page.cfg_intervalMinutes
                    for (var i = 0; i < model.count - 1; i++) {
                        if (model.get(i).value === val) { currentIndex = i; return; }
                    }
                    currentIndex = model.count - 1
                }
                onActivated: {
                    if (model.get(currentIndex).value !== -1)
                        page.cfg_intervalMinutes = model.get(currentIndex).value
                }
            }

            QQC2.SpinBox {
                visible: cfgIntervalCombo.currentIndex === cfgIntervalCombo.model.count - 1
                from: 1
                to: 480
                value: page.cfg_intervalMinutes
                onValueModified: page.cfg_intervalMinutes = value
            }
        }

        QQC2.Label {
            text: "Next rings at " + page.nextRingTimes(page.cfg_intervalMinutes)
            font.pixelSize: Kirigami.Theme.smallFont.pixelSize
            color: Kirigami.Theme.disabledTextColor
        }

        QQC2.Label {
            text: "Bell sound:"
            Layout.topMargin: Kirigami.Units.smallSpacing
        }

        RowLayout {
            QQC2.ComboBox {
                id: soundCombo
                textRole: "text"

                model: ListModel {
                    ListElement { text: "Classic (original)"; value: "classic" }
                    ListElement { text: "Bell Reverb"; value: "reverb" }
                    ListElement { text: "Boxing bell (double strike)"; value: "boxing-double" }
                    ListElement { text: "Boxing bell (single strike)"; value: "boxing-single" }
                    ListElement { text: "Cuckoo bird (real)"; value: "cuckoobird-real" }
                    ListElement { text: "Cuckoo clock (classic)"; value: "cuckoo-classic" }
                    ListElement { text: "Cuckoo clock (modern)"; value: "cuckoo-modern" }
                    ListElement { text: "Cuckoo clock (real)"; value: "cuckoo-real" }
                    ListElement { text: "Gong"; value: "gong" }
                    ListElement { text: "Gong (real)"; value: "gong-real" }
                    ListElement { text: "Gong Tech (high vibration)"; value: "gong-tech" }
                }

                Component.onCompleted: {
                    for (var i = 0; i < model.count; i++) {
                        if (model.get(i).value === page.cfg_soundVariant) {
                            currentIndex = i;
                            break;
                        }
                    }
                }

                onActivated: {
                    page.cfg_soundVariant = model.get(currentIndex).value;
                }
            }

            QQC2.Button {
                text: "Play"
                icon.name: "media-playback-start"
                onClicked: {
                    previewPlayer.stop();
                    previewPlayer.source = Qt.resolvedUrl(page.soundFileForVariant(soundCombo.model.get(soundCombo.currentIndex).value));
                    previewPlayer.play();
                }
            }
        }

        QQC2.Switch {
            text: page.cfg_popupEnabled ? "Ask for a log (show popup)" : "Just ring (no popup)"
            checked: page.cfg_popupEnabled
            onToggled: page.cfg_popupEnabled = checked
            Layout.topMargin: Kirigami.Units.smallSpacing
        }

        QQC2.Label {
            text: "Log folder:"
            Layout.topMargin: Kirigami.Units.smallSpacing
        }

        QQC2.TextField {
            Layout.fillWidth: true
            text: page.cfg_saveFolder
            placeholderText: "~/howIsGoing"
            onTextChanged: page.cfg_saveFolder = text
        }

        QQC2.Label {
            text: "Folder where daily YYYY-MM-DD WeekDay.md files are saved"
            font.pixelSize: Kirigami.Theme.smallFont.pixelSize
            color: Kirigami.Theme.disabledTextColor
        }
    }
}
