import QtQuick 2.14
import QtQuick.Controls 2.14
import "../components"

Item {
    id: root
    width: 600
    height: 400
    
    BackButton {}

    property string title: "AWACS AIR TRAFFIC CONTROL"
    property string status: "MONITORING SECTOR BRAVO..."

    Rectangle {
        anchors.fill: parent
        color: "#050a10"

        // Flight Paths
        Repeater {
            model: 15
            Item {
                id: flightItem
                property real pX: Math.random() * root.width
                property real pY: Math.random() * root.height
                x: pX; y: pY
                
                Canvas {
                    anchors.fill: parent
                    width: 200; height: 200
                    x: -100; y: -100
                    onPaint: {
                        var ctx = getContext("2d");
                        ctx.strokeStyle = "#44ffaa";
                        ctx.lineWidth = 1;
                        ctx.beginPath();
                        ctx.moveTo(100, 100);
                        ctx.lineTo(80, 120); // Trailing line
                        ctx.stroke();
                    }
                }
                
                Rectangle {
                    width: 6; height: 6; radius: 3; color: "#00ffcc"
                    anchors.centerIn: parent
                }
                
                Text {
                    anchors.left: parent.right; anchors.leftMargin: 5
                    text: "FLT" + (100+index) + "\nALT300"
                    color: "#00ffcc"; font.pixelSize: 8; font.family: "Consolas"
                }
                
                NumberAnimation on pX {
                    from: pX; to: pX + (Math.random() * 200 - 100); duration: 10000; loops: Animation.Infinite
                }
                NumberAnimation on pY {
                    from: pY; to: pY + (Math.random() * 200 - 100); duration: 10000; loops: Animation.Infinite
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
                color: "#00ffcc"
                font.pixelSize: 22
                font.bold: true
                font.family: "Tahoma"
            }
            Text {
                text: root.status
                color: "#008877"
                font.pixelSize: 14
                font.family: "Consolas"
            }
        }
    }
}
