import QtQuick 2.14
import QtQuick.Controls 2.14
import "../components"

Item {
    id: root
    width: 600
    height: 400
    
    BackButton {}

    property string title: "TACTICAL TARGETING"
    property string status: "ACQUIRING FIRE CONTROL SOLUTION..."

    Rectangle {
        anchors.fill: parent
        color: "#1a0808" // Deep red/black

        // Rotating Outer Reticle
        Item {
            anchors.centerIn: parent
            width: 250
            height: 250

            RotationAnimation on rotation {
                from: 0; to: -360; duration: 8000; loops: Animation.Infinite
            }

            Canvas {
                anchors.fill: parent
                onPaint: {
                    var ctx = getContext("2d");
                    ctx.clearRect(0, 0, width, height);
                    ctx.strokeStyle = "#ff3333";
                    ctx.lineWidth = 4;
                    var cx = width/2; var cy = height/2; var r = cx - 10;
                    
                    for(var i=0; i<4; i++) {
                        ctx.beginPath();
                        ctx.arc(cx, cy, r, i*Math.PI/2 + 0.1, (i+1)*Math.PI/2 - 0.1);
                        ctx.stroke();
                    }
                }
            }
        }

        // Inner Locking Reticle
        Item {
            anchors.centerIn: parent
            width: 150
            height: 150

            SequentialAnimation on scale {
                loops: Animation.Infinite
                NumberAnimation { from: 1.5; to: 1.0; duration: 500; easing.type: Easing.OutBounce }
                PauseAnimation { duration: 1500 }
                NumberAnimation { from: 1.0; to: 1.5; duration: 200 }
            }
            
            RotationAnimation on rotation {
                from: 0; to: 360; duration: 3000; loops: Animation.Infinite
            }

            Canvas {
                anchors.fill: parent
                onPaint: {
                    var ctx = getContext("2d");
                    ctx.clearRect(0, 0, width, height);
                    ctx.strokeStyle = "#ff0000";
                    ctx.lineWidth = 2;
                    var cx = width/2; var cy = height/2; var r = cx - 5;
                    
                    for(var i=0; i<8; i++) {
                        ctx.beginPath();
                        var startAngle = i * Math.PI/4;
                        ctx.moveTo(cx + Math.cos(startAngle)*(r-20), cy + Math.sin(startAngle)*(r-20));
                        ctx.lineTo(cx + Math.cos(startAngle)*r, cy + Math.sin(startAngle)*r);
                        ctx.stroke();
                    }
                }
            }
        }

        // Tracking data
        Column {
            anchors.bottom: parent.bottom
            anchors.left: parent.left
            anchors.margins: 20
            
            Text { text: "RNG: 12.4 KM \nAZI: 045.2 \nELV: +12.4"; color: "#ff3333"; font.pixelSize: 18; font.family: "Courier New"; lineHeight: 1.2 }
        }
        
        // Locking text indicator
        Text {
            anchors.centerIn: parent
            text: "LOCK"
            color: "#ff0000"
            font.pixelSize: 24
            font.bold: true
            font.family: "Courier New"
            opacity: 0
            SequentialAnimation on opacity {
                loops: Animation.Infinite
                NumberAnimation { from:0; to: 1; duration: 100 }
                PauseAnimation { duration: 1900 }
                NumberAnimation { from:1; to: 0; duration: 100 }
                PauseAnimation { duration: 500 }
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
                color: "#ff3333"
                font.pixelSize: 22
                font.bold: true
                font.family: "Courier New"
            }
            Text {
                text: root.status
                color: "#aa2222"
                font.pixelSize: 14
                font.family: "Courier New"
            }
        }
    }
}
