import QtQuick 2.14
import QtQuick.Controls 2.14
import "../components"

Item {
    id: root
    width: 600
    height: 400
    
    BackButton {}

    property string title: "PHASED ARRAY BEAMFORMING"
    property string status: "ELECTRONICALLY STEERING BEAM..."

    Rectangle {
        anchors.fill: parent
        color: "#0d1117"

        // Grid of antenna elements
        Grid {
            id: antennaGrid
            anchors.centerIn: parent
            columns: 10
            spacing: 10
            
            Repeater {
                model: 50
                Rectangle {
                    width: 15; height: 15; radius: 2
                    color: "#30363d"
                    
                    SequentialAnimation on color {
                        loops: Animation.Infinite
                        PauseAnimation { duration: index * 100 }
                        ColorAnimation { to: "#79c0ff"; duration: 200 }
                        ColorAnimation { to: "#30363d"; duration: 800 }
                    }
                }
            }
        }

        // Steerable Beam
        Canvas {
            anchors.fill: parent
            property real angle: 0
            NumberAnimation on angle { from: -0.5; to: 0.5; duration: 4000; loops: Animation.Infinite; easing.type: Easing.InOutSine }
            onAngleChanged: requestPaint()

            onPaint: {
                var ctx = getContext("2d");
                ctx.clearRect(0, 0, width, height);
                var cx = width/2; var cy = height/2;
                
                var gradient = ctx.createLinearGradient(cx, cy, cx + Math.sin(angle)*300, cy - Math.cos(angle)*300);
                gradient.addColorStop(0, "transparent");
                gradient.addColorStop(1, "#4479c0ff");
                
                ctx.fillStyle = gradient;
                ctx.beginPath();
                ctx.moveTo(cx, cy);
                ctx.arc(cx, cy, 400, -Math.PI/2 + angle - 0.2, -Math.PI/2 + angle + 0.2);
                ctx.closePath();
                ctx.fill();
                
                ctx.strokeStyle = "#79c0ff";
                ctx.lineWidth = 2;
                ctx.setLineDash([5, 10]);
                ctx.stroke();
            }
        }

        // Metrics
        Column {
            anchors.bottom: parent.bottom
            anchors.right: parent.right
            anchors.margins: 20
            
            Text { text: "AZIMUTH: 12.4°"; color: "#79c0ff"; font.pixelSize: 14; font.family: "Consolas" }
            Text { text: "FREQUENCY: 9.6 GHz"; color: "#79c0ff"; font.pixelSize: 14; font.family: "Consolas" }
        }

        // UI Overlay
        Column {
            anchors.top: parent.top
            anchors.left: parent.left
            anchors.margins: 20
            spacing: 5
            
            Text {
                text: root.title
                color: "#79c0ff"
                font.pixelSize: 22
                font.bold: true
                font.family: "Verdana"
            }
            Text {
                text: root.status
                color: "#8b949e"
                font.pixelSize: 14
                font.family: "Consolas"
            }
        }
    }
}
