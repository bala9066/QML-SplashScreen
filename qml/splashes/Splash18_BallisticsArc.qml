import QtQuick 2.14
import QtQuick.Controls 2.14
import "../components"

Item {
    id: root
    width: 600
    height: 400
    
    BackButton {}

    property string title: "BALLISTICS TRAJECTORY"
    property string status: "CALCULATING AERODYNAMIC STABILITY..."

    Rectangle {
        anchors.fill: parent
        color: "#0d1117"

        // Grid Background
        Canvas {
            anchors.fill: parent
            opacity: 0.3
            onPaint: {
                var ctx = getContext("2d");
                ctx.strokeStyle = "#30363d";
                ctx.lineWidth = 1;
                for (var x = 0; x < width; x += 40) {
                    ctx.beginPath(); ctx.moveTo(x, 0); ctx.lineTo(x, height); ctx.stroke();
                }
                for (var y = 0; y < height; y += 40) {
                    ctx.beginPath(); ctx.moveTo(0, y); ctx.lineTo(width, y); ctx.stroke();
                }
            }
        }

        // Projectile Arc
        Canvas {
            id: arcCanvas
            anchors.fill: parent
            property real progress: 0
            
            NumberAnimation on progress {
                from: 0; to: 1; duration: 4000; loops: Animation.Infinite; easing.type: Easing.Linear
            }

            onProgressChanged: requestPaint()

            onPaint: {
                var ctx = getContext("2d");
                ctx.clearRect(0, 0, width, height);
                ctx.strokeStyle = "#ff7b72";
                ctx.lineWidth = 3;
                ctx.setLineDash([5, 5]);

                var startX = 50;
                var startY = height - 50;
                var endX = width - 100;
                var controlX = (startX + endX) / 2;
                var controlY = -100; // Peak of arc

                // Draw background dash arc
                ctx.beginPath();
                ctx.moveTo(startX, startY);
                ctx.quadraticCurveTo(controlX, controlY, endX, startY);
                ctx.stroke();

                // Draw solid progress arc
                ctx.setLineDash([]);
                ctx.strokeStyle = "#f85149";
                ctx.beginPath();
                ctx.moveTo(startX, startY);
                
                // Approximate partial quadratic curve manually for "animation"
                for (var t = 0; t <= progress; t += 0.01) {
                    var x = (1-t)*(1-t)*startX + 2*(1-t)*t*controlX + t*t*endX;
                    var y = (1-t)*(1-t)*startY + 2*(1-t)*t*controlY + t*t*startY;
                    ctx.lineTo(x, y);
                }
                ctx.stroke();

                // Projectile head
                var tHead = progress;
                var hx = (1-tHead)*(1-tHead)*startX + 2*(1-tHead)*tHead*controlX + tHead*tHead*endX;
                var hy = (1-tHead)*(1-tHead)*startY + 2*(1-tHead)*tHead*controlY + tHead*tHead*startY;
                
                ctx.fillStyle = "#ffffff";
                ctx.beginPath();
                ctx.arc(hx, hy, 5, 0, Math.PI * 2);
                ctx.fill();
            }
        }

        // Metrics
        Column {
            anchors.top: parent.top
            anchors.right: parent.right
            anchors.margins: 40
            spacing: 10
            
            Text { text: "VELOCITY: 850 m/s"; color: "#ff7b72"; font.pixelSize: 14; font.family: "Consolas" }
            Text { text: "ANGLE: 42.5°"; color: "#ff7b72"; font.pixelSize: 14; font.family: "Consolas" }
            Text { text: "RANGE: 12.8 km"; color: "#ff7b72"; font.pixelSize: 14; font.family: "Consolas" }
        }

        // UI Overlay
        Column {
            anchors.top: parent.top
            anchors.left: parent.left
            anchors.margins: 20
            spacing: 5
            
            Text {
                text: root.title
                color: "#ff7b72"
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
