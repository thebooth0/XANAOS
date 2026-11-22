import QtQuick 2.15
import calamares.slideshow 1.0

Presentation {
    Slide {
        anchors.fill: parent
        Rectangle {
            anchors.fill: parent
            gradient: Gradient {
                GradientStop { position: 0.0; color: "#160a24" }
                GradientStop { position: 1.0; color: "#57206e" }
            }
            Column {
                anchors.centerIn: parent
                spacing: 18
                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: "XanaOS"
                    color: "white"
                    font.pixelSize: 52
                    font.bold: true
                }
                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: "Installation en cours…"
                    color: "#eadcff"
                    font.pixelSize: 22
                }
                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: "Basé sur Debian 13 · Personnalisé pour XanaOS"
                    color: "#d4b7e8"
                    font.pixelSize: 16
                }
            }
        }
    }
}
