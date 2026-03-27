import QtQuick 2.14
import QtQuick.Controls 2.14
import "../components"

Item {
    id: root
    width: 600
    height: 400
    
    BackButton {}

    property string title: "CYBER DEFENSE BREACH"
    property string status: "ANOMALY DETECTED IN SECTOR 4..."

    Rectangle {
        anchors.fill: parent
        color: "#1a0000"

        // Rotating Circles (Firewalls)
        Repeater {
            model: 4
            Rectangle {
                anchors.centerIn: parent
                width: 100 + index * 80
                height: width
                radius: width/2
                color: "transparent"
                border.color: index === 3 ? "#ff3333" : "#300000"
                border.width: index === 3 ? 3 : 1
                
                RotationAnimation on rotation {
                    from: 0; to: index % 2 === 0 ? 360 : -360
                    duration: 5000 + index * 2000
                    loops: Animation.Infinite
                }
                
                // Breaking gap
                Canvas {
                    anchors.fill: parent
                    onPaint: {
                        var ctx = getContext("2d");
                        ctx.strokeStyle = "#ff3333";
                        ctx.lineWidth = 4;
                        ctx.beginPath();
                        ctx.arc(width/2, height/2, width/2 - 2, 0, 0.5);
                        ctx.stroke();
                    }
                }
            }
        }

        // Glitch text
        Text {
            anchors.centerIn: parent
            text: "CRITICAL ALERT"
            color: "#ff3333"
            font.pixelSize: 32
            font.bold: true
            font.family: "Impact"
            
            SequentialAnimation on opacity {
                loops: Animation.Infinite
                NumberAnimation { from: 1; to: 0.2; duration: 50 }
                NumberAnimation { from: 0.2; to: 1; duration: 50 }
                PauseAnimation { duration: 400 }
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
                font.family: "Impact"
            }
            Text {
                text: root.status
                color: "#aa0000"
                font.pixelSize: 14
                font.family: "Consolas"
            }
        }
    }
}
