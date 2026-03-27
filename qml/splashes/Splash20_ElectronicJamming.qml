import QtQuick 2.14
import QtQuick.Controls 2.14
import "../components"

Item {
    id: root
    width: 600
    height: 400
    
    BackButton {}

    property string title: "ELECTRONIC COUNTERMEASURES"
    property string status: "INITIATING WIDEBAND JAMMING..."

    Rectangle {
        anchors.fill: parent
        color: "#0d1117"

        // Spectrum Grid
        Canvas {
            anchors.fill: parent
            onPaint: {
                var ctx = getContext("2d");
                ctx.strokeStyle = "#30363d";
                ctx.lineWidth = 1;
                for (var x = 0; x < width; x += 50) {
                    ctx.beginPath(); ctx.moveTo(x, 0); ctx.lineTo(x, height); ctx.stroke();
                }
                for (var y = 0; y < height; y += 50) {
                    ctx.beginPath(); ctx.moveTo(0, y); ctx.lineTo(width, y); ctx.stroke();
                }
            }
        }

        // Jamming Waves (Noise)
        Repeater {
            model: 80
            Rectangle {
                width: 6
                height: 50 + Math.random() * 250
                x: index * (root.width / 80)
                anchors.bottom: parent.bottom
                anchors.bottomMargin: 50
                color: "#ffca28"
                opacity: 0.4
                
                Timer {
                    running: true; repeat: true; interval: 50
                    onTriggered: parent.height = 50 + Math.random() * 250
                }
            }
        }

        // Clean Signal (being overridden)
        Canvas {
            anchors.fill: parent
            property real offset: 0
            NumberAnimation on offset { from: 0; to: Math.PI * 4; duration: 2000; loops: Animation.Infinite }
            onOffsetChanged: requestPaint()

            onPaint: {
                var ctx = getContext("2d");
                ctx.clearRect(0, 0, width, height);
                ctx.strokeStyle = "#58a6ff";
                ctx.lineWidth = 2;
                ctx.beginPath();
                ctx.moveTo(0, height/2);
                for (var x = 0; x < width; x++) {
                    var y = height/2 + Math.sin(x*0.05 + offset) * 30;
                    ctx.lineTo(x, y);
                }
                ctx.stroke();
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
                color: "#ffca28"
                font.pixelSize: 22
                font.bold: true
                font.family: "Arial Narrow"
            }
            Text {
                text: root.status
                color: "#8b949e"
                font.pixelSize: 14
                font.family: "Consolas"
            }
        }
        
        Text {
            anchors.centerIn: parent
            text: "SIGNAL INTERFERENCE DETECTED"
            color: "#ffca28"
            font.pixelSize: 20
            font.bold: true
            opacity: 0.8
            SequentialAnimation on opacity {
                loops: Animation.Infinite
                NumberAnimation { from:0.2; to:0.8; duration:300 }
                NumberAnimation { from:0.8; to:0.2; duration:300 }
            }
        }
    }
}
