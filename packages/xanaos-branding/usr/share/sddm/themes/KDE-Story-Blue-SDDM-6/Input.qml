import QtQuick 2.2
import QtQuick.Layouts 1.2
import QtQuick.Controls 2.4

TextField {
    placeholderTextColor: config.color
    palette.text: config.color
    font.pointSize: Number(config.fontSize) || 10
    font.family: config.font || "Noto Sans"
    width: parent.width
    background: Rectangle {
        color: parent.focus ? "#146c94" : "#1a92c5"
        radius: 100
        opacity: 0.70
    }
}
