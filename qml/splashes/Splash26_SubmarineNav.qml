import QtQuick 2.14
import QtQuick.Controls 2.14
import "../components"

Item {
    id: root
    width: 600
    height: 400
    
    BackButton {}

    property string title: "SUBMERSIBLE OPERATIONS"
    property string status: "MONITORING BALLAST SYSTEMS..."

    Rectangle {
        anchors.fill: parent
        color: "#01080a"

        // Center Depth Gauge
        Item {
            anchors.centerIn: parent
            width: 300; height: 300
            
            Canvas {
                anchors.fill: parent
                onPaint: {
                    var ctx = getContext("2d");
                    ctx.strokeStyle = "#00f0ff";
                    ctx.lineWidth = 2;
                    ctx.beginPath();
                    ctx.arc(150, 150, 140, 0, 2*Math.PI);
                    ctx.stroke();
                    
                    // Degree markers
                    ctx.setLineDash([2, 10]);
                    ctx.beginPath();
                    ctx.arc(150, 150, 130, 0, 2*Math.PI);
                    ctx.stroke();
                    ctx.setLineDash([]);
                }
            }

            Rectangle {
                width: 4; height: 120
                color: "#00f0ff"
                anchors.bottom: parent.verticalCenter
                anchors.horizontalCenter: parent.horizontalCenter
                transformOrigin: Item.Bottom
                
                RotationAnimation on rotation {
                    from: -45; to: 45; duration: 5000; loops: Animation.Infinite; easing.type: Easing.InOutSine
                }
            }
        }

        // Depth Data
        Column {
            anchors.bottom: parent.bottom
            anchors.left: parent.left
            anchors.margins: 40
            Text { text: "DEPTH: 1,450 FT"; color: "#00f0ff"; font.pixelSize: 20; font.family: "Consolas" }
            Text { text: "PRESSURE: 645 PSI"; color: "#00f0ff"; font.pixelSize: 14; font.family: "Consolas" }
        }

        // UI Overlay
        Column {
            anchors.top: parent.top
            anchors.left: parent.left
            anchors.margins: 20
            spacing: 5
            
            Text {
                text: root.title
                color: "#00f0ff"
                font.pixelSize: 22
                font.bold: true
                font.family: "Tahoma"
            }
            Text {
                text: root.status
                color: "#008899"
                font.pixelSize: 14
                font.family: "Consolas"
            }
        }
    }
}
