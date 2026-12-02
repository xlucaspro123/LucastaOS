import QtQuick
import Quickshell
import Quickshell.Wayland

ShellRoot {
    PanelWindow {
        id: win
        anchors { top: true; bottom: true; left: true; right: true }
        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
        color: "black"

        Item {
            anchors.fill: parent
            focus: true
            Component.onCompleted: forceActiveFocus()
            Keys.onPressed: (event) => {
                event.accepted = true
                Qt.quit()
            }

            AnimatedImage {
                id: art
                anchors.fill: parent
                source: "file:///usr/share/lucasta/boot/genesis.gif"
                fillMode: Image.PreserveAspectFit
                playing: true
                cache: false
                onStatusChanged: if (status === Image.Error) Qt.quit()
            }

            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.bottom: parent.bottom
                anchors.bottomMargin: 30
                text: "Pulsa cualquier tecla para omitir"
                color: "#b0b0b0"
                font.pixelSize: 15
            }
            Timer {
                interval: 15000
                running: true
                repeat: false
                onTriggered: Qt.quit()
            }
        }
    }
}
