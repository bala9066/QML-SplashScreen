import QtQuick 2.14
import QtQuick.Controls 2.14
import "../components"

Item {
    id: root
    width: 600
    height: 400
    
    BackButton {}

    property string title: "RADAR WARNING RECEIVER"
    property string status: "SCANNING SECTOR 7G..."

    Rectangle {
        anchors.fill: parent
        color: "#051005"
        
        // Background grid and rings
        Canvas {
            anchors.fill: parent
            onPaint: {
                var ctx = getContext("2d");
                ctx.clearRect(0, 0, width, height);
                var cx = width / 2;
                var cy = height / 2;
                var maxR = Math.min(width, height) / 2 - 20;

                ctx.strokeStyle = "#113311";
                ctx.lineWidth = 1;

                // Concentric circles
                for (var r = maxR/4; r <= maxR; r += maxR/4) {
                    ctx.beginPath();
                    ctx.arc(cx, cy, r, 0, Math.PI * 2);
                    ctx.stroke();
                }

                // Crosshairs
                ctx.beginPath();
                ctx.moveTo(cx, cy - maxR);
                ctx.lineTo(cx, cy + maxR);
                ctx.moveTo(cx - maxR, cy);
                ctx.lineTo(cx + maxR, cy);
                ctx.stroke();
            }
        }

        // Sweeping beam
        Item {
            id: radarBeam
            anchors.centerIn: parent
            width: Math.min(parent.width, parent.height) - 40
            height: Math.min(parent.width, parent.height) - 40

            ConicalGradient {
                anchors.fill: parent
                angle: sweepAnim.angle
                source: Item { width: radarBeam.width; height: radarBeam.height }
                gradient: Gradient {
                    GradientStop { position: 0.0; color: "transparent" }
                    GradientStop { position: 0.95; color: "#004000" }
                    GradientStop { position: 1.0; color: "#00ff00" }
                }
            }

            RotationAnimation on rotation {
                id: sweepAnim
                from: 0
                to: 360
                duration: 3000
                loops: Animation.Infinite
                running: true
            }
        }

        // Blips
        Repeater {
            model: 5
            Rectangle {
                width: 6; height: 6; radius: 3
                color: "#00ff00"
                x: parent.width/2 + (Math.random() * 200 - 100)
                y: parent.height/2 + (Math.random() * 200 - 100)
                opacity: 0

                SequentialAnimation on opacity {
                    loops: Animation.Infinite
                    PauseAnimation { duration: Math.random() * 3000 }
                    NumberAnimation { from: 1; to: 0; duration: 2500; easing.type: Easing.OutExpo }
                }
            }
        }

        // UI Overlay
        Column {
            anchors.top: parent.top
            anchors.left: parent.left
            anchors.margins: 20
            spacing: 5
            
            Text {
                text: root.title
                color: "#00ff00"
                font.pixelSize: 22
                font.bold: true
                font.family: "Courier New"
                font.letterSpacing: 2
            }
            Text {
                text: root.status
                color: "#00aa00"
                font.pixelSize: 14
                font.family: "Courier New"
            }
        }
    }
}
