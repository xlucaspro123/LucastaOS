#!/usr/bin/env bash
# Test Qt rendering using only official Fedora packages and an isolated display.
set -euo pipefail
[[ $# == 1 ]] || exit 2
out=$(realpath "$1")
test -d "$out"
export QT_QPA_PLATFORM=offscreen QT_QUICK_BACKEND=software
export XDG_RUNTIME_DIR=$(mktemp -d)
trap 'rm -rf -- "$XDG_RUNTIME_DIR"' EXIT
python3 - "$out" <<'PY'
import sys
from pathlib import Path
from PySide6.QtGui import QGuiApplication
from PySide6.QtQuick import QQuickView
from PySide6.QtCore import QUrl, QTimer
app = QGuiApplication([])
out = Path(sys.argv[1])
view = QQuickView()
view.setSource(QUrl.fromLocalFile(str(Path("tests/graphics-probe.qml").resolve())))
if view.status() == QQuickView.Status.Error:
    sys.exit(1)
view.show()
def capture():
    image = view.grabWindow()
    if image.isNull() or image.width() < 100 or image.height() < 100:
        app.exit(1)
        return
    if not image.save(str(out / "qt-preview.png")):
        app.exit(1)
        return
    print("LUCasta_GENESIS_QT_RENDER_OK", flush=True)
    app.quit()
QTimer.singleShot(1500, capture)
QTimer.singleShot(10000, lambda: app.exit(2))
sys.exit(app.exec())
PY
test -s "$out/qt-preview.png"
