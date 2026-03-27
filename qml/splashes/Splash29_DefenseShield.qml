import QtQuick 2.14
import QtQuick.Controls 2.14
import "../components"

Item {
    id: root
    width: 600
    height: 400
    
    BackButton {}

    property string title: "AEGIS SHIELD SYSTEM"
    property string status: "DEFLECTING KINETIC IMPACTS..."

    Rectangle {
        anchors.fill: parent
        color: "#0a0a1a"

        // Energy Dome
        Item {
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: parent.bottom
            anchors.bottomMargin: -20
            width: 500; height: 300
            
            Canvas {
                anchors.fill: parent
                property real ripple: 0
                NumberAnimation on ripple { from:0; to:1; duration:1000; loops: Animation.Infinite }
                onRippleChanged: requestPaint()

                onPaint: {
                    var ctx = getContext("2d");
                    ctx.clearRect(0,0,width,height);
                    var grd = ctx.createRadialGradient(width/2, height, 50, width/2, height, 300);
                    grd.addColorStop(0, "transparent");
                    grd.addColorStop(0.8, "#4400ccff");
                    grd.addColorStop(1, "#8800ccff");
                    
                    ctx.fillStyle = grd;
                    ctx.beginPath();
                    ctx.arc(width/2, height, 300, Math.PI, 2*Math.PI);
                    ctx.fill();
                    
                    // Hex wireframe on dome
                    ctx.strokeStyle = "#bb00ccff";
                    ctx.lineWidth = 1;
                    ctx.beginPath();
                    ctx.arc(width/2, height, 290, Math.PI, 2*Math.PI);
                    ctx.stroke();
                }
            }
        }

        // Incoming Projectiles
        Repeater {
            model: 4
            Rectangle {
                width: 10; height: 2; color: "#ff3333"
                property real startX: Math.random() * root.width
                x: startX; y: -50
                rotation: 90
                
                SequentialAnimation on y {
                    loops: Animation.Infinite
                    NumberAnimation { from: -50; to: root.height - 100; duration: 1500; easing.type: Easing.InQuad }
                    PropertyAction { target: parent; property: "y"; value: -50 }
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
                color: "#00ccff"
                font.pixelSize: 22
                font.bold: true
                font.family: "Verdana"
            }
            Text {
                text: root.status
                color: "#0088aa"
                font.pixelSize: 14
                font.family: "Consolas"
            }
        }
    }
}
