import QtQuick
Rectangle {
    width: 800
    height: 450
    gradient: Gradient {
        GradientStop { position: 0; color: "#352052" }
        GradientStop { position: 1; color: "#101020" }
    }
    Column {
        anchors.centerIn: parent
        spacing: 14
        Text { anchors.horizontalCenter: parent.horizontalCenter; text: "Bienvenido a LucastaOS"; color: "#e9d5ff"; font.pixelSize: 42; font.bold: true }
        Text { anchors.horizontalCenter: parent.horizontalCenter; text: "gracias por escogernos"; color: "white"; font.pixelSize: 16; font.bold: true }
        Rectangle { anchors.horizontalCenter: parent.horizontalCenter; width: 170; height: 42; radius: 20; color: "#a855f7"
            Text { anchors.centerIn: parent; color: "white"; text: "Qt render probe" }
        }
    }
}
