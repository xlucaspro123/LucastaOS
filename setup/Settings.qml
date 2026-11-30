import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtQuick.Dialogs
import Quickshell
import Quickshell.Io

FloatingWindow {
    id: win
    implicitWidth: 860
    implicitHeight: 580
    title: "Configuración de LucastaOS"
    color: "#15121f"
    property string family: "System"
    property string accent: "#a855f7"
    property string appearance: "dark"
    property string status: ""
    property bool busy: false
    property var families: ["System"].concat(Qt.fontFamilies().filter(f => f !== "System"))
    property var colors: ["#a855f7","#0a84ff","#30d158","#ff453a","#ff9f0a","#ff375f","#8e8e93"]
    Process {
        id: reader
        command: ["/usr/bin/python3", "/usr/libexec/lucasta/settings-state.py"]
        stdout: StdioCollector { id: stateOutput }
        onExited: (code, exitStatus) => {
            if (code !== 0) { win.status = "No se pudieron leer los ajustes."; return }
            try {
                const s = JSON.parse(stateOutput.text)
                win.family = s.fontFamily
                if (win.families.indexOf(win.family) < 0) win.families = win.families.concat([win.family])
                fontPicker.currentIndex = win.families.indexOf(win.family)
                win.accent = s.accent
                win.appearance = s.appearance
                modePicker.currentIndex = ["dark","light","auto"].indexOf(win.appearance)
            } catch(e) { win.status = "Configuración inválida."; }
        }
    }
    Component.onCompleted: reader.running = true
    FileDialog {
        id: dialog
        title: "Importar una fuente"
        nameFilters: ["Fuentes (*.ttf *.otf *.TTF *.OTF)"]
        onAccepted: {
            win.busy = true
            importer.command = ["/usr/bin/python3", "/usr/libexec/lucasta/import-font.py", decodeURIComponent(selectedFile.toString().replace(/^file:\/\//, ""))]
            importer.running = true
        }
    }
    Process {
        id: importer
        stdout: StdioCollector { id: output }
        onExited: (code, exitStatus) => {
            win.busy = false
            if (code !== 0) { win.status = "Error al importar la fuente."; return }
            const name = output.text.trim()
            if (win.families.indexOf(name) < 0) win.families = win.families.concat([name])
            win.family = name
            fontPicker.currentIndex = win.families.indexOf(name)
            win.status = "Fuente importada. Puedes seleccionarla y guardar."
        }
    }
    Process {
        id: writer
        onExited: (code, exitStatus) => {
            win.busy = false
            win.status = code === 0 ? "Preferencias guardadas. Cierra sesión para aplicarlas." : "No se pudieron guardar los ajustes."
        }
    }
    RowLayout {
        anchors.fill: parent
        anchors.margins: 24
        spacing: 22
        Rectangle {
            Layout.preferredWidth: 190
            Layout.fillHeight: true
            radius: 20
            color: "#292336"
            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 16
                Label { text: "LucastaOS"; font.pixelSize: 22; font.bold: true; color: "white" }
                Label { text: "Personalización"; color: "#d4c5e9"; font.bold: true }
                Label { text: "Fuentes y apariencia"; color: win.accent }
                Item { Layout.fillHeight: true }
                Label { text: "Genesis · Experimental"; color: "#ccc3df" }
            }
        }
        ColumnLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 14
            Label { text: "Apariencia"; color: "white"; font.pixelSize: 34; font.bold: true }
            Label { text: "Tipografía"; color: "white"; font.bold: true }
            RowLayout {
                ComboBox { id: fontPicker; Layout.fillWidth: true; model: win.families; onActivated: win.family = currentText }
                Button { text: "Importar…"; enabled: !win.busy; onClicked: dialog.open() }
            }
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 94
                radius: 15
                color: win.appearance === "light" ? "#eae5f5" : "#292336"
                Text {
                    anchors.centerIn: parent
                    text: "Aa Bb 123 — LucastaOS"
                    font.family: win.family === "System" ? Qt.application.font.family : win.family
                    font.pixelSize: 25
                    color: win.appearance === "light" ? "#242031" : "white"
                }
            }
            Label { text: "Color de acento"; color: "white"; font.bold: true }
            RowLayout {
                Repeater {
                    model: win.colors
                    Button {
                        required property string modelData
                        implicitWidth: 38
                        implicitHeight: 38
                        text: win.accent === modelData ? "✓" : ""
                        Accessible.name: "Color " + modelData
                        background: Rectangle { radius: 19; color: modelData; border.width: win.accent === modelData ? 3 : 0; border.color: "white" }
                        onClicked: win.accent = modelData
                    }
                }
            }
            ComboBox { id: modePicker; model: ["dark","light","auto"]; onActivated: win.appearance = currentText }
            Item { Layout.fillHeight: true }
            Label { Layout.fillWidth: true; text: win.status; color: "#e2d6fa"; wrapMode: Text.WordWrap }
            Button {
                text: "Guardar cambios"
                enabled: !win.busy && !reader.running
                onClicked: {
                    win.busy = true
                    writer.command = ["/usr/bin/python3","/usr/libexec/lucasta/settings-state.py",win.family,win.accent,win.appearance]
                    writer.running = true
                }
            }
        }
    }
}
