import QtQuick 2.14
import QtQuick.Controls 2.14
import "../components"

Item {
    id: root
    width: 600
    height: 400
    
    BackButton {}

    property string title: "LIDAR TOPOGRAPHY"
    property string status: "GENERATING POINT CLOUD MAP..."

    Rectangle {
        anchors.fill: parent
        color: "#050510"

        // Lidar particles (fake points)
        Repeater {
            model: 150
            Rectangle {
                width: 2; height: 2; radius: 1
                color: "#00ccff"
                x: Math.random() * root.width
                y: Math.random() * root.height
                opacity: 0
                
                SequentialAnimation on opacity {
                    loops: Animation.Infinite
                    PauseAnimation { duration: Math.random() * 2000 }
                    NumberAnimation { from: 1; to: 0; duration: 1000 }
                }

                // Scanning motion
                NumberAnimation on y {
                    from: 0; to: root.height; duration: 3000; loops: Animation.Infinite; easing.type: Easing.Linear
                }
            }
        }

        // Horizontal Scanning Line
        Rectangle {
            width: parent.width; height: 2
            color: "#00ccff"
            opacity: 0.5
            
            NumberAnimation on y {
                from: 0; to: root.height; duration: 3000; loops: Animation.Infinite; easing.type: Easing.Linear
            }
            
            Rectangle {
                width: parent.width; height: 20
                anchors.top: parent.bottom
                gradient: Gradient {
                    GradientStop { position: 0.0; color: "#4400ccff" }
                    GradientStop { position: 1.0; color: "transparent" }
                }
            }
        }

        // Perspective grid lines
        Canvas {
            anchors.fill: parent
            opacity: 0.2
            onPaint: {
                var ctx = getContext("2d");
                ctx.strokeStyle = "#00ccff";
                ctx.lineWidth = 1;
                for (var i = 0; i < 20; i++) {
                    ctx.beginPath();
                    ctx.moveTo(width/2, height/2);
                    ctx.lineTo(i * (width/19), height);
                    ctx.stroke();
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
                font.family: "Segoe UI"
            }
            Text {
                text: root.status
                color: "#0088cc"
                font.pixelSize: 14
                font.family: "Consolas"
            }
        }
    }
}
