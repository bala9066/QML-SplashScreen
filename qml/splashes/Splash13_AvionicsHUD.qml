import QtQuick 2.14
import QtQuick.Controls 2.14
import "../components"

Item {
    id: root
    width: 600
    height: 400
    
    BackButton {}

    property string title: "AEROSPACE AVIONICS"
    property string status: "ENGAGING FLIGHT DIRECTORS..."

    Rectangle {
        anchors.fill: parent
        color: "#111115" // Base dark

        // HUD Reticle
        Canvas {
            anchors.fill: parent
            onPaint: {
                var ctx = getContext("2d");
                ctx.clearRect(0, 0, width, height);
                var cx = width / 2;
                var cy = height / 2;

                ctx.strokeStyle = "#44ff00"; // Bright HUD green
                ctx.lineWidth = 2;

                // Center Reticle
                ctx.beginPath();
                ctx.moveTo(cx - 50, cy);
                ctx.lineTo(cx - 20, cy);
                ctx.lineTo(cx - 15, cy + 10);
                
                ctx.moveTo(cx + 50, cy);
                ctx.lineTo(cx + 20, cy);
                ctx.lineTo(cx + 15, cy + 10);
                
                ctx.moveTo(cx, cy - 20);
                ctx.lineTo(cx, cy - 50);
                ctx.stroke();

                // Pitch Ladder (Static rendering)
                ctx.lineWidth = 1;
                for(var i=-3; i<=3; i++) {
                    if (i === 0) continue;
                    var yOffset = i * 40;
                    ctx.beginPath();
                    var lineLen = 80 - Math.abs(i) * 10;
                    ctx.moveTo(cx - lineLen, cy + yOffset);
                    ctx.lineTo(cx - 30, cy + yOffset);
                    if(i > 0) ctx.lineTo(cx - 30, cy + yOffset - 10); // Positive pitch ticks down? Wait, usually opposite.
                    else ctx.lineTo(cx - 30, cy + yOffset + 10);
                    
                    ctx.moveTo(cx + lineLen, cy + yOffset);
                    ctx.lineTo(cx + 30, cy + yOffset);
                    if(i > 0) ctx.lineTo(cx + 30, cy + yOffset - 10);
                    else ctx.lineTo(cx + 30, cy + yOffset + 10);
                    ctx.stroke();
                }
            }
        }

        // Animated Horizon Roll
        Item {
            anchors.centerIn: parent
            width: parent.width; height: parent.height
            
            SequentialAnimation on rotation {
                loops: Animation.Infinite
                NumberAnimation { from: 0; to: 15; duration: 2000; easing.type: Easing.InOutSine }
                NumberAnimation { from: 15; to: -10; duration: 3500; easing.type: Easing.InOutSine }
                NumberAnimation { from: -10; to: 0; duration: 1500; easing.type: Easing.InOutSine }
            }

            Rectangle {
                width: 2000
                height: 2
                color: "#44ff00"
                anchors.centerIn: parent
                opacity: 0.5
            }
        }

        // HUD Data
        Column {
            anchors.bottom: parent.bottom
            anchors.left: parent.left
            anchors.margins: 20
            
            Text { text: "CAS: 450 KTS"; color: "#44ff00"; font.pixelSize: 18; font.family: "Courier New" }
            Text { text: "MACH: 0.85"; color: "#44ff00"; font.pixelSize: 18; font.family: "Courier New" }
        }

        Column {
            anchors.bottom: parent.bottom
            anchors.right: parent.right
            anchors.margins: 20
            
            Text { text: "ALT: 32,500"; color: "#44ff00"; font.pixelSize: 18; font.family: "Courier New" }
            Text { text: "HDG: 270 M"; color: "#44ff00"; font.pixelSize: 18; font.family: "Courier New" }
        }

        Column {
            anchors.top: parent.top
            anchors.left: parent.left
            anchors.margins: 20
            spacing: 5
            
            Text {
                text: root.title
                color: "#44ff00"
                font.pixelSize: 22
                font.bold: true
                font.family: "Courier New"
            }
            Text {
                text: root.status
                color: "#22aa00"
                font.pixelSize: 14
                font.family: "Courier New"
            }
        }
    }
}
