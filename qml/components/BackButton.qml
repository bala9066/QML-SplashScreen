import QtQuick 2.14

Rectangle {
    id: backBtn
    anchors.top: parent.top
    anchors.left: parent.left
    anchors.margins: 16
    width: 80
    height: 32
    radius: 6
    color: backMa.containsMouse ? "#30363d" : "#21262d"
    border.color: backMa.containsMouse ? "#58a6ff" : "#30363d"
    z: 1000
    visible: typeof stackView !== "undefined" // Only show if we can go back

    Row {
        anchors.centerIn: parent
        spacing: 6
        Text { text: "←"; color: "#8b949e"; font.pixelSize: 16 }
        Text { text: "Back"; color: "#e6edf3"; font.pixelSize: 13; font.bold: true }
    }

    MouseArea {
        id: backMa
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: {
            if (typeof stackView !== "undefined") {
                stackView.pop()
            }
        }
    }

    Behavior on color { ColorAnimation { duration: 150 } }
}
