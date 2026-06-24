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
        id: previewPlayer
        audioOutput: AudioOutput {}
    }

    ColumnLayout {
        QQC2.Label {
            text: "Ring every:"
        }

        QQC2.ComboBox {
            id: intervalCombo
            textRole: "text"

            model: ListModel {
                ListElement { text: "5 minutes"; value: 5 }
                ListElement { text: "15 minutes"; value: 15 }
                ListElement { text: "30 minutes"; value: 30 }
                ListElement { text: "1 hour"; value: 60 }
                ListElement { text: "2 hours"; value: 120 }
            }

            Component.onCompleted: {
                for (var i = 0; i < model.count; i++) {
                    if (model.get(i).value === page.cfg_intervalMinutes) {
                        currentIndex = i;
                        break;
                    }
                }
            }

            onActivated: {
                page.cfg_intervalMinutes = model.get(currentIndex).value;
            }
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
                    ListElement { text: "Bell Reverb"; value: "reverb" }
                    ListElement { text: "Classic (original)"; value: "classic" }
                    ListElement { text: "Cuckoo clock (modern)"; value: "cuckoo-modern" }
                    ListElement { text: "Cuckoo clock (classic)"; value: "cuckoo-classic" }
                    ListElement { text: "Gong"; value: "gong" }
                    ListElement { text: "Gong Tech"; value: "gong-tech" }
                    ListElement { text: "Boxing bell (single strike)"; value: "boxing-single" }
                    ListElement { text: "Boxing bell (double strike)"; value: "boxing-double" }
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
    }
}
