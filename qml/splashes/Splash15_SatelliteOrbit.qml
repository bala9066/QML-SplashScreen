import QtQuick 2.14
import QtQuick.Controls 2.14
import "../components"

Item {
    id: root
    width: 600
    height: 400
    
    BackButton {}

    property string title: "ORBITAL TELEMETRY"
    property string status: "SAT-COMM TRACKING..."

    Rectangle {
        anchors.fill: parent
        color: "#0a0c10" // Dark space background

        // The Earth / Globe
        Item {
            anchors.centerIn: parent
            width: 200; height: 200

            Canvas {
                anchors.fill: parent
                onPaint: {
                    var ctx = getContext("2d");
                    ctx.clearRect(0, 0, width, height);
                    ctx.strokeStyle = "#224488";
                    ctx.lineWidth = 1;
                    var cx = width/2; var cy = height/2; var r = cx - 10;
                    
                    // Globe outline
                    ctx.beginPath();
                    ctx.arc(cx, cy, r, 0, 2*Math.PI);
                    ctx.stroke();

                    // Latitudes
                    for(var i=1; i<4; i++) {
                        ctx.beginPath();
                        ctx.ellipse(cx - r, cy - r + (r/2)*i, r*2, (r/2)*Math.abs(2-i)*0.5 + 5);
                        ctx.stroke();
                    }
                    // Longitudes
                    for(var j=1; j<4; j++) {
                        ctx.beginPath();
                        ctx.ellipse(cx - r + (r/2)*j, cy - r, (r/2)*Math.abs(2-j)*0.5 + 5, r*2);
                        ctx.stroke();
                    }
                }
            }
        }

        // Orbital String
        Item {
            anchors.centerIn: parent
            width: 350; height: 100
            
            RotationAnimation on rotation {
                from: -15; to: 345; duration: 10000; loops: Animation.Infinite
            }

            Canvas {
                anchors.fill: parent
                onPaint: {
                    var ctx = getContext("2d");
                    ctx.clearRect(0, 0, width, height);
                    ctx.strokeStyle = "#88bbff";
                    ctx.lineWidth = 2;
                    ctx.setLineDash([5, 5]);
                    
                    ctx.beginPath();
                    ctx.ellipse(0, 0, width, height);
                    ctx.stroke();
                    ctx.setLineDash([]);
                }
            }

            // Satellite Dot
            Rectangle {
                width: 10; height: 10; radius: 5
                color: "#ffffff"
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                
                Rectangle {
                    width: 20; height: 4
                    color: "#aaccff"
                    anchors.centerIn: parent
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
                color: "#88bbff"
                font.pixelSize: 22
                font.bold: true
                font.family: "Courier New"
            }
            Text {
                text: root.status
                color: "#5588cc"
                font.pixelSize: 14
                font.family: "Courier New"
            }
        }

        // Data logs
        Column {
            anchors.bottom: parent.bottom
            anchors.right: parent.right
            anchors.margins: 20
            
            Text { text: "APOGEE: 408 KM"; color: "#88bbff"; font.pixelSize: 14; font.family: "Courier New" }
            Text { text: "PERIGEE: 403 KM"; color: "#88bbff"; font.pixelSize: 14; font.family: "Courier New" }
            Text { text: "VELOCITY: 7.66 KM/S"; color: "#88bbff"; font.pixelSize: 14; font.family: "Courier New" }
        }
    }
}
