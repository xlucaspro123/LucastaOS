import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import Quickshell.Io

FloatingWindow {
    id: win
    implicitWidth: 900
    implicitHeight: 720
    title: "Instalar Lucasta OS — simulador"
    color: "#16131e"
    property int step: 0
    property int available: 240
    property int allocated: 100
    property int minimum: 40
    property int reserve: 20
    property bool reviewed: false
    property var steps: ["Bienvenida", "Discos", "Tipo", "Espacio", "Revisión"]
    property string installMode: "alongside"
    property string firmware: "uefi"
    property var volumePlan: null
    property string planStatus: ""
    function requestPlan() {
        reviewed = false
        volumePlan = null
        planStatus = "Calculando…"
        console.log("GENESIS_INSTALLER_PLAN_REQUEST", available, allocated, firmware)
        planner.command = ["/usr/bin/python3", "/usr/libexec/lucasta/storage-plan.py", String(available), String(allocated), firmware]
        planner.running = true
    }
    Process {
        id: planner
        stderr: SplitParser { onRead: data => console.warn("Storage planner:", data) }
        stdout: StdioCollector {
            id: planOutput
            onStreamFinished: win.acceptPlan(text)
        }
        onExited: (code, status) => {
            if (code !== 0) { win.volumePlan = null; win.reviewed = false; win.planStatus = "No se pudo validar el reparto."; console.warn("Storage planner exit:", code, status) }
        }
    }
    function acceptPlan(raw) {
            try {
                const p = JSON.parse(raw)
                if (p.mode !== "simulation" || p.installationEnabled !== false || p.allocationGB !== win.allocated || p.capacityGB !== win.available || p.firmware !== win.firmware || p.operations.length !== 0) throw Error("Plan inválido")
                win.volumePlan = p
                win.planStatus = "Plan de ejemplo validado."
                if (Quickshell.env("GENESIS_INSTALLER_SMOKE") === "1") console.log("GENESIS_INSTALLER_PLAN_READY")
            } catch(e) { win.volumePlan = null; win.reviewed = false; win.planStatus = "Respuesta de planificación inválida."; console.warn("Storage plan validation:", String(e)) }
    }
    // Dedicated smoke mode is restricted to the disposable CI guest by its launcher.
    Timer {
        interval: 1500
        running: Quickshell.env("GENESIS_INSTALLER_SMOKE") === "1"
        repeat: false
        onTriggered: {
            console.log("GENESIS_INSTALLER_SMOKE_STARTED")
            win.setSize(120)
            win.step = 4
            win.requestPlan()
        }
    }
    property var disks: []
    property string scanStatus: "Sin consultar"
    Process {
        id: scanner
        command: ["/usr/bin/python3", "/usr/libexec/lucasta/storage-inventory.py"]
        stdout: StdioCollector { id: storageOutput }
        onExited: (code, status) => {
            if (code !== 0) { win.disks = []; win.scanStatus = "No se pudieron consultar los discos."; return }
            try {
                const data = JSON.parse(storageOutput.text)
                win.disks = data.disks
                win.scanStatus = win.disks.length ? "Discos detectados (solo lectura)" : "No se detectaron discos físicos."
            } catch(e) { win.disks = []; win.scanStatus = "Respuesta inválida." }
        }
    }
    function setSize(n) {
        if (!isFinite(n)) return
        allocated = Math.max(minimum, Math.min(available - reserve, Math.round(n)))
        reviewed = false
    }
    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 32
        spacing: 18
        Label { text: "LUCASTA OS / GENESIS"; color: "#c5a4ff"; font.bold: true; font.pixelSize: 15 }
        Label { text: "Instalador · Vista previa"; color: "white"; font.pixelSize: 32; font.bold: true }
        Label { Layout.fillWidth: true; text: "Modo simulación: la consulta de discos es de solo lectura; el reparto es ficticio."; color: "#f5cc82"; wrapMode: Text.WordWrap }
        RowLayout {
            Repeater {
                model: win.steps
                Label {
                    required property string modelData
                    required property int index
                    Layout.fillWidth: true
                    text: (index + 1) + ". " + modelData
                    color: win.step === index ? "#c5a4ff" : "#aaa5b4"
                    font.bold: win.step === index
                }
            }
        }
        StackLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            currentIndex: win.step
            ColumnLayout {
                Label { text: "Bienvenido a Lucasta OS"; font.pixelSize: 28; color: "white"; font.bold: true }
                Label { Layout.fillWidth: true; text: "Aprende a repartir el espacio antes de instalar. Este ejemplo utiliza un espacio ficticio de 240 GB. No afecta a Windows ni a tus archivos."; color: "#d5cfe0"; wrapMode: Text.WordWrap }
                Item { Layout.fillHeight: true }
            }
            ColumnLayout {
                Label { text: "Almacenamiento detectado"; color: "white"; font.pixelSize: 26; font.bold: true }
                Label { Layout.fillWidth: true; text: "Consultar no modifica los discos. El reparto de la siguiente pantalla sigue siendo ficticio."; color: "#d5cfe0"; wrapMode: Text.WordWrap }
                Button { text: scanner.running ? "Consultando…" : "Consultar discos"; enabled: !scanner.running; onClicked: { win.scanStatus = "Consultando…"; scanner.running = true } }
                Label { text: win.scanStatus; color: "#c5a4ff" }
                ScrollView {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    ColumnLayout {
                        width: parent.width
                        Repeater {
                            model: win.disks
                            delegate: ColumnLayout {
                                required property var modelData
                                Label { text: (modelData.model || modelData.name) + " · " + (modelData.sizeBytes / 1000000000).toFixed(1) + " GB"; color: "white"; font.bold: true }
                                Label { text: modelData.path + (modelData.readOnly ? " · solo lectura" : "") + (modelData.removable ? " · extraíble" : ""); color: "#bfb7ce" }
                                Repeater {
                                    model: modelData.children
                                    delegate: Label {
                                        required property var modelData
                                        text: "    " + modelData.name + " · " + (modelData.sizeBytes / 1000000000).toFixed(1) + " GB · " + (modelData.filesystem || "formato no identificado")
                                        color: "#d5cfe0"
                                    }
                                }
                            }
                        }
                    }
                }
                Label { Layout.fillWidth: true; text: "El tamaño del disco no indica cuánto puede reducirse una partición. No se ofrecen operaciones de escritura."; color: "#f5cc82"; wrapMode: Text.WordWrap }
            }
            ColumnLayout {
                Label { text: "¿Cómo quieres instalar?"; color: "white"; font.pixelSize: 26; font.bold: true }
                Label { Layout.fillWidth: true; text: "Elige un escenario de práctica. Ninguna opción modifica los discos detectados."; color: "#d5cfe0"; wrapMode: Text.WordWrap }
                ButtonGroup { id: modes }
                RadioButton { text: "Junto a Windows (conservar sistema existente)"; ButtonGroup.group: modes; checked: win.installMode === "alongside"; onClicked: win.installMode = "alongside" }
                RadioButton { text: "Disco vacío (sin archivos existentes)"; ButtonGroup.group: modes; checked: win.installMode === "empty"; onClicked: win.installMode = "empty" }
                RadioButton { text: "Avanzado (vista de volúmenes)"; ButtonGroup.group: modes; checked: win.installMode === "advanced"; onClicked: win.installMode = "advanced" }
                Label { text: "Modo de arranque del ejemplo"; color: "white" }
                ComboBox { model: ["UEFI", "BIOS Legacy"]; currentIndex: win.firmware === "uefi" ? 0 : 1; onActivated: win.firmware = currentIndex === 0 ? "uefi" : "bios" }
                Item { Layout.fillHeight: true }
            }
            ColumnLayout {
                spacing: 14
                Label { text: "¿Cuánto espacio quieres para Lucasta OS?"; color: "white"; font.pixelSize: 23; font.bold: true }
                Label { Layout.fillWidth: true; text: "Arrastra la división de la barra, utiliza el deslizador o escribe los GB. Los tres controles se sincronizan."; color: "#d5cfe0"; wrapMode: Text.WordWrap }
                Rectangle {
                    id: allocationBar
                    Layout.fillWidth: true
                    Layout.preferredHeight: 86
                    radius: 14
                    clip: true
                    color: "#454050"
                    Rectangle {
                        width: parent.width * win.allocated / win.available
                        height: parent.height
                        color: "#8752d6"
                    }
                    Rectangle {
                        id: dividerHandle
                        x: allocationBar.width * win.allocated / win.available - width / 2
                        anchors.verticalCenter: parent.verticalCenter
                        width: 28
                        height: 58
                        radius: 10
                        color: dividerMouse.pressed ? "#e2ccff" : "#c5a4ff"
                        border.color: "#f0e3ff"
                        Label { anchors.centerIn: parent; text: "⋮"; font.pixelSize: 26; color: "#332247" }
                        MouseArea {
                            id: dividerMouse
                            anchors.fill: parent
                            anchors.margins: -8
                            cursorShape: Qt.SizeHorCursor
                            preventStealing: true
                            property real pointerOffset: 0
                            onPressed: (mouse) => {
                                pointerOffset = mapToItem(allocationBar, mouse.x, mouse.y).x - allocationBar.width * win.allocated / win.available
                            }
                            onPositionChanged: (mouse) => {
                                if (pressed && allocationBar.width > 0)
                                    win.setSize((mapToItem(allocationBar, mouse.x, mouse.y).x - pointerOffset) / allocationBar.width * win.available)
                            }
                        }
                    }
                }
                RowLayout {
                    Label { text: "● Lucasta OS · " + win.allocated + " GB"; color: "#c5a4ff"; font.bold: true }
                    Item { Layout.fillWidth: true }
                    Label { text: "● Restante · " + (win.available - win.allocated) + " GB"; color: "#d5cfe0" }
                }
                Slider {
                    Layout.fillWidth: true
                    from: win.minimum
                    to: win.available - win.reserve
                    stepSize: 1
                    value: win.allocated
                    Accessible.name: "Espacio para Lucasta OS en GB"
                    onMoved: win.setSize(value)
                }
                RowLayout {
                    Label { text: "Escribir espacio:"; color: "white" }
                    SpinBox {
                        from: win.minimum
                        to: win.available - win.reserve
                        value: win.allocated
                        editable: true
                        Accessible.name: "Cantidad de gigabytes"
                        onValueModified: win.setSize(value)
                    }
                    Label { text: "GB"; color: "white" }
                    Item { Layout.fillWidth: true }
                    Button { text: "Restablecer"; onClicked: win.setSize(100) }
                }
                Label { Layout.fillWidth: true; text: "En este ejemplo: mínimo 40 GB para Lucasta OS y 20 GB sin asignar. Los requisitos reales se calcularán en una versión posterior."; color: "#bfb7ce"; wrapMode: Text.WordWrap }
                Item { Layout.fillHeight: true }
            }
            ColumnLayout {
                Label { text: "Revisa tu distribución"; color: "white"; font.pixelSize: 26; font.bold: true }
                Label { text: "Lucasta OS: " + win.allocated + " GB"; color: "white"; font.pixelSize: 20 }
                Label { text: "Espacio restante: " + (win.available - win.allocated) + " GB"; color: "#d5cfe0"; font.pixelSize: 20 }
                Label { Layout.fillWidth: true; text: "No se formateará ni reducirá ninguna partición. Esta pantalla solo muestra un plan ficticio."; color: "#f5cc82"; wrapMode: Text.WordWrap }
                Label { text: win.planStatus; color: "#c5a4ff" }
                Repeater {
                    model: win.volumePlan ? win.volumePlan.volumes : []
                    delegate: Label {
                        required property var modelData
                        text: modelData.name + " · " + (modelData.bytes >= 1000000000 ? (modelData.bytes / 1000000000).toFixed(3) + " GB" : (modelData.bytes / 1000000).toFixed(0) + " MB")
                        color: "#d5cfe0"
                    }
                }
                Button { text: "Revalidar plan"; enabled: !planner.running; onClicked: win.requestPlan() }
                CheckBox { text: "Entiendo que esto es una simulación"; enabled: win.volumePlan !== null && !planner.running; checked: win.reviewed; onToggled: win.reviewed = checked }
                Item { Layout.fillHeight: true }
            }
        }
        RowLayout {
            Button { text: "Atrás"; enabled: win.step > 0 && !planner.running; onClicked: win.step-- }
            Item { Layout.fillWidth: true }
            Button { text: win.step === 4 ? "Finalizar simulación" : "Continuar"; enabled: !planner.running && (win.step < 4 || (win.reviewed && win.volumePlan !== null)); onClicked: { if (win.step < 4) { win.step++; if (win.step === 4) win.requestPlan() } else done.open() } }
        }
    }
    Dialog {
        id: done
        title: "Plan de ejemplo completado"
        modal: true
        anchors.centerIn: parent
        standardButtons: Dialog.Ok
        Label { text: "No se ha escrito nada en ningún disco."; color: "white" }
    }
}
