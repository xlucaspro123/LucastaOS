import QtQuick
import QtQuick.Controls
import QtQuick.Dialogs
import QtQuick.Layouts
import QtQuick.Effects
import Quickshell
import Quickshell.Io

FloatingWindow {
    id: win
    implicitWidth: 850
    implicitHeight: 560
    title: "Lucasta First Setup"
    color: "#111122"
    property string accent: "#a855f7"
    property string family: "System"
    property string appearance: "dark"
    property int page: 0
    property string status: ""
    property bool saving: false
    property bool importing: false
    property var fontOptions: ["System"].concat(Qt.fontFamilies().filter(f => f !== "System"))
    FileDialog {
        id: fontDialog
        title: "Importar fuente"
        nameFilters: ["Fuentes (*.ttf *.otf *.TTF *.OTF)"]
        onAccepted: {
            win.importing = true
            win.status = ""
            importer.command = ["/usr/bin/python3", "/usr/libexec/lucasta/import-font.py", decodeURIComponent(selectedFile.toString().replace(/^file:\/\//, ""))]
            importer.running = true
        }
    }
    Process {
        id: importer
        stdout: StdioCollector { id: importOutput }
        onExited: (code, exitStatus) => {
            win.importing = false
            if (code !== 0) { win.status = "No se pudo importar la fuente."; return }
            const name = importOutput.text.trim()
            if (win.fontOptions.indexOf(name) < 0) win.fontOptions = win.fontOptions.concat([name])
            win.family = name
            fontChoice.currentIndex = win.fontOptions.indexOf(name)
            win.status = ""
        }
    }
    Process {
        id: save
        onExited: (code, exitStatus) => {
            win.saving = false
            if (code === 0) win.page = 3
            else win.status = "No se pudieron guardar los ajustes. Inténtalo de nuevo."
        }
    }
    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            GradientStop { position: 0; color: Qt.darker(win.accent, 2.5) }
            GradientStop { position: 1; color: "#101020" }
        }
        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 38
            spacing: 18
            Item { Layout.fillHeight: true }
            Item {
                Layout.fillWidth: true
                Layout.preferredHeight: 76
                // Original MacShell glass shader sampled against a local gradient.
                Rectangle {
                    id: backdrop
                    anchors.fill: parent
                    gradient: Gradient {
                        GradientStop { position: 0; color: "#e3eaff" }
                        GradientStop { position: 0.42; color: win.accent }
                        GradientStop { position: 1; color: "#7688d8" }
                    }
                    visible: false
                }
                ShaderEffectSource {
                    id: texture
                    sourceItem: backdrop
                    hideSource: true
                    mipmap: true
                    visible: false
                }
                Text {
                    id: glyphMask
                    anchors.fill: parent
                    text: win.page === 0 ? "Bienvenido a LucastaOS" : ["", "Tu tipografía", "Tu estilo", "Todo listo"][win.page]
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                    font.pixelSize: Math.min(54, width / 13)
                    font.weight: Font.Bold
                    color: "white"
                    visible: false
                    layer.enabled: true
                }
                ShaderEffect {
                    id: glass
                    anchors.fill: parent
                    property variant src: texture
                    property vector2d itemSize: Qt.vector2d(width,height)
                    property vector2d glassSize: itemSize
                    property vector2d srcSize: itemSize
                    property vector2d srcOffset: Qt.vector2d(0,0)
                    property real pad: 0
                    property real radius: 15
                    property real bezel: 10
                    property real thickness: 18
                    property real dispersion: 0.2
                    property real blurPx: 2
                    property real tintMix: 0.18
                    property real saturation: 1.2
                    property real dark: 0
                    property real debug: 0
                    property real rim: 1
                    property real grain: 0
                    property real magnify: 0.1
                    property real shadowAmt: 0
                    property real rimTint: 0
                    property real ringW: 0
                    property real flatInner: 0
                    fragmentShader: Qt.resolvedUrl("../MacShell/liquidglass.frag.qsb")
                    layer.enabled: true
                    layer.effect: MultiEffect {
                        maskEnabled: true
                        maskSource: glyphMask
                    }
                }
            }
            Label {
                Layout.alignment: Qt.AlignHCenter
                visible: win.page === 0
                text: "gracias por escogernos"
                color: "#e8e5f3"
                font.bold: true
                font.pixelSize: 15
            }
            Label {
                Layout.alignment: Qt.AlignHCenter
                text: ["Haz que este escritorio sea tuyo.", "Elige una fuente instalada y autorizada para tu sistema.", "Escoge el color de acento y la apariencia.", "Tus preferencias se guardaron."][win.page]
                color: "#f0eef8"
                wrapMode: Text.WordWrap
            }
            ComboBox {
                Layout.alignment: Qt.AlignHCenter
                Layout.preferredWidth: 300
                visible: win.page === 1
                id: fontChoice
                model: win.fontOptions
                onActivated: win.family = currentText
            }
            Button {
                visible: win.page === 1
                Layout.alignment: Qt.AlignHCenter
                text: win.importing ? "Importando…" : "Importar fuente (.ttf / .otf)"
                enabled: !win.importing
                onClicked: fontDialog.open()
            }
            Label {
                visible: win.page === 1
                Layout.alignment: Qt.AlignHCenter
                text: "Aa Bb 123 — LucastaOS"
                font.family: win.family === "System" ? Qt.application.font.family : win.family
                font.pixelSize: 28
                color: "white"
            }
            RowLayout {
                visible: win.page === 2
                Layout.alignment: Qt.AlignHCenter
                Repeater {
                    model: ["#a855f7","#0a84ff","#30d158","#ff453a","#ff9f0a","#ff375f","#8e8e93"]
                    delegate: Button {
                        required property string modelData
                        text: win.accent === modelData ? "✓" : ""
                        implicitWidth: 44
                        implicitHeight: 44
                        Accessible.name: "Color " + modelData
                        background: Rectangle { radius: 22; color: modelData; border.color: "white"; border.width: win.accent === modelData ? 3 : 0 }
                        onClicked: win.accent = modelData
                    }
                }
            }
            ComboBox {
                visible: win.page === 2
                Layout.alignment: Qt.AlignHCenter
                model: ["dark","light","auto"]
                onActivated: win.appearance = currentText
            }
            Item { Layout.fillHeight: true }
            Label { Layout.alignment: Qt.AlignHCenter; text: win.status; color: "#ffb3b3"; visible: text.length > 0 }
            RowLayout {
                Layout.alignment: Qt.AlignHCenter
                Button { text: "Atrás"; enabled: win.page > 0 && win.page < 3 && !win.saving; onClicked: win.page-- }
                Button {
                    text: win.page === 3 ? "Finalizar" : win.page === 2 ? "Aplicar" : "Continuar"
                    enabled: !win.saving && !win.importing
                    onClicked: {
                        if (win.page < 2) win.page++
                        else if (win.page === 3) Qt.quit()
                        else {
                            win.saving = true
                            win.status = ""
                            save.command = ["/usr/bin/python3", "/usr/libexec/lucasta/apply-setup.py", win.family, win.accent, win.appearance]
                            save.running = true
                        }
                    }
                }
            }
        }
    }
}
