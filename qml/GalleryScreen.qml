import QtQuick 2.14
import QtQuick.Controls 2.14
import QtQuick.Layouts 1.14
import "components"

Item {
    id: root

    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            GradientStop { position: 0.0; color: "#0a0e14" }
            GradientStop { position: 1.0; color: "#0d1117" }
        }
    }

    Flickable {
        anchors.fill: parent
        contentHeight: mainCol.height + 30
        clip: true
        boundsBehavior: Flickable.StopAtBounds

        ColumnLayout {
            id: mainCol
            width: parent.width
            spacing: 14

            Item { Layout.preferredHeight: 14 }

            // Header
            Row {
                Layout.alignment: Qt.AlignHCenter
                spacing: 10
                Text { text: "📡"; font.pixelSize: 24 }
                Text { text: "RF & Hardware Splash Gallery"; color: "#e6edf3"; font.pixelSize: 24; font.bold: true }
            }

            // Config Panel
            Rectangle {
                Layout.fillWidth: true
                Layout.leftMargin: 20; Layout.rightMargin: 20
                Layout.preferredHeight: 80
                color: "#161b22"; radius: 8
                border.color: "#21262d"

                RowLayout {
                    anchors.fill: parent; anchors.margins: 12; spacing: 14

                    ColumnLayout {
                        Layout.fillWidth: true; spacing: 3
                        Text { text: "APPLICATION TITLE"; color: "#8b949e"; font.pixelSize: 10; font.bold: true; font.letterSpacing: 1 }
                        TextField {
                            id: titleInput; Layout.fillWidth: true; text: globalSettings.splashTitle
                            color: "#e6edf3"; font.pixelSize: 14; font.bold: true
                            background: Rectangle { color: "#0d1117"; radius: 4; border.color: titleInput.activeFocus ? "#58a6ff" : "#30363d" }
                            onTextChanged: globalSettings.splashTitle = text
                        }
                    }
                    ColumnLayout {
                        Layout.fillWidth: true; Layout.preferredWidth: 440; spacing: 3
                        Text { text: "STATUS SEQUENCE (comma separated)"; color: "#8b949e"; font.pixelSize: 10; font.bold: true; font.letterSpacing: 1 }
                        TextField {
                            id: statusInput; Layout.fillWidth: true; text: globalSettings.statusMessages.join(", ")
                            color: "#e6edf3"; font.pixelSize: 12
                            background: Rectangle { color: "#0d1117"; radius: 4; border.color: statusInput.activeFocus ? "#58a6ff" : "#30363d" }
                            onTextChanged: {
                                var arr = text.split(",").map(function(s){ return s.trim(); }).filter(function(s){ return s !== ""; });
                                if (arr.length > 0) globalSettings.statusMessages = arr;
                            }
                        }
                    }
                }
            }

            // Grid of 10 cards (5 cols × 2 rows)
            GridLayout {
                columns: 5
                columnSpacing: 10; rowSpacing: 10
                Layout.alignment: Qt.AlignHCenter
                Layout.leftMargin: 20; Layout.rightMargin: 20

                Repeater {
                    model: ListModel {
                        ListElement { name: "Spectrum Analyzer"; icon: "📊"; target: "splashes/Splash1_Spectrum.qml";       accent: "#58a6ff" }
                        ListElement { name: "Constellation";     icon: "✦";  target: "splashes/Splash2_Constellation.qml";  accent: "#d2a8ff" }
                        ListElement { name: "Radar PPI";         icon: "📡"; target: "splashes/Splash3_Radar.qml";          accent: "#3fb950" }
                        ListElement { name: "Oscilloscope";      icon: "〰"; target: "splashes/Splash4_Oscilloscope.qml";   accent: "#f0883e" }
                        ListElement { name: "Circuit Trace";     icon: "⚡"; target: "splashes/Splash5_CircuitTrace.qml";   accent: "#7ee787" }
                        ListElement { name: "RF Propagation";    icon: "🔊"; target: "splashes/Splash6_RFPropagation.qml";  accent: "#f78166" }
                        ListElement { name: "Satellite Link";    icon: "🛰"; target: "splashes/Splash7_Satellite.qml";      accent: "#79c0ff" }
                        ListElement { name: "Waveform Gen";      icon: "∿";  target: "splashes/Splash8_Waveform.qml";       accent: "#a371f7" }
                        ListElement { name: "Waterfall FFT";     icon: "🌊"; target: "splashes/Splash9_Waterfall.qml";      accent: "#da3633" }
                        ListElement { name: "Network Topo";      icon: "🌐"; target: "splashes/Splash10_Network.qml";       accent: "#56d364" }
                    }

                    delegate: SplashCard {
                        Layout.preferredWidth: 162; Layout.preferredHeight: 90
                        title: model.name; iconText: model.icon; accentColor: model.accent
                        onClicked: stackView.push(Qt.resolvedUrl(model.target))
                    }
                }
            }

            Item { Layout.preferredHeight: 8 }
        }
    }
}
