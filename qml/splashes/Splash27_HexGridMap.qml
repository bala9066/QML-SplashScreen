import QtQuick 2.14
import QtQuick.Controls 2.14
import "../components"

Item {
    id: root
    width: 600
    height: 400
    
    BackButton {}

    property string title: "JOINT TACTICAL MAP"
    property string status: "UPDATING UNIT POSITIONS..."

    Rectangle {
        anchors.fill: parent
        color: "#0d1117"

        // Hex Grid Background
        Canvas {
            anchors.fill: parent
            opacity: 0.4
            onPaint: {
                var ctx = getContext("2d");
                ctx.strokeStyle = "#30363d";
                ctx.lineWidth = 1;
                var size = 30;
                var h = size * 2;
                var w = Math.sqrt(3) / 2 * h;
                
                for (var y = 0; y < height + size; y += h * 0.75) {
                    for (var x = 0; x < width + size; x += w) {
                        var xOffset = (Math.floor(y / (h * 0.75)) % 2) * (w / 2);
                        drawHex(ctx, x + xOffset, y, size);
                    }
                }
                ctx.stroke();
            }
            
            function drawHex(ctx, x, y, s) {
                ctx.beginPath();
                for (var i = 0; i < 6; i++) {
                    var angle = (Math.PI / 3) * i + (Math.PI / 6);
                    ctx.lineTo(x + s * Math.cos(angle), y + s * Math.sin(angle));
                }
                ctx.closePath();
            }
        }

        // Tactical Unit Markers
        Repeater {
            model: 6
            Rectangle {
                width: 16; height: 16
                color: index < 3 ? "#238636" : "#f85149"
                x: 100 + Math.random() * 400
                y: 50 + Math.random() * 300
                rotation: 45
                
                SequentialAnimation on opacity {
                    loops: Animation.Infinite
                    NumberAnimation { from: 1; to: 0.5; duration: 500 }
                    NumberAnimation { from: 0.5; to: 1; duration: 500 }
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
                color: "#e6edf3"
                font.pixelSize: 22
                font.bold: true
                font.family: "Arial"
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
