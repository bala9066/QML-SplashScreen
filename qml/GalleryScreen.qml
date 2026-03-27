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
                        
                        // New Tactical & Aerospace
                        ListElement { name: "Radar Sweep";       icon: "🧭"; target: "splashes/Splash11_RadarSweep.qml";    accent: "#3fb950" }
                        ListElement { name: "Sonar matrix";      icon: "🔊"; target: "splashes/Splash12_SonarPing.qml";     accent: "#0077ff" }
                        ListElement { name: "Avionics HUD";      icon: "✈";  target: "splashes/Splash13_AvionicsHUD.qml";    accent: "#44ff00" }
                        ListElement { name: "Target Lock";       icon: "🎯"; target: "splashes/Splash14_TargetLock.qml";    accent: "#ff3333" }
                        ListElement { name: "Orbital Track";     icon: "🌍"; target: "splashes/Splash15_SatelliteOrbit.qml"; accent: "#88bbff" }
                        ListElement { name: "Launch Monitor";    icon: "🚀"; target: "splashes/Splash16_LaunchTelemetry.qml";accent: "#ffaa00" }
                        ListElement { name: "Drone FLIR";        icon: "🚁"; target: "splashes/Splash17_DronePayload.qml";   accent: "#00ff66" }
                        ListElement { name: "Ballistics Arc";    icon: "☄";  target: "splashes/Splash18_BallisticsArc.qml";   accent: "#ff7b72" }
                        ListElement { name: "Quantum-Crypto";    icon: "🔐"; target: "splashes/Splash19_QuantumEncryption.qml";accent: "#58a6ff" }
                        ListElement { name: "ECM Jamming";       icon: "⚡"; target: "splashes/Splash20_ElectronicJamming.qml";accent: "#ffca28" }
                        ListElement { name: "C4ISR Node";        icon: "☊";  target: "splashes/Splash21_NetworkC4ISR.qml";   accent: "#00ffcc" }
                        ListElement { name: "Cyber Alert";       icon: "⚠️"; target: "splashes/Splash22_CyberBreach.qml";    accent: "#ff3333" }
                        ListElement { name: "Lidar Scans";       icon: "🗺"; target: "splashes/Splash23_LidarPointCloud.qml"; accent: "#00ccff" }
                        ListElement { name: "Thermal View";      icon: "🌡"; target: "splashes/Splash24_ThermalImaging.qml";  accent: "#ff3300" }
                        ListElement { name: "Phase Array";       icon: "📡"; target: "splashes/Splash25_PhasedArray.qml";    accent: "#79c0ff" }
                        ListElement { name: "Deep Sea Nav";      icon: "⚓"; target: "splashes/Splash26_SubmarineNav.qml";    accent: "#00f0ff" }
                        ListElement { name: "Tactical Hex";      icon: "⬡";  target: "splashes/Splash27_HexGridMap.qml";     accent: "#238636" }
                        ListElement { name: "AWACS Control";     icon: "📡"; target: "splashes/Splash28_AWACSPlot.qml";      accent: "#00ffcc" }
                        ListElement { name: "Aegis Shield";      icon: "🛡"; target: "splashes/Splash29_DefenseShield.qml";   accent: "#00ccff" }
                        ListElement { name: "MIL-STD Boot";      icon: "📟"; target: "splashes/Splash30_SystemBoot.qml";      accent: "#00ff00" }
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
