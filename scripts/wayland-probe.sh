#!/usr/bin/env bash
# Official Fedora Weston compositor, no community packages.
set -euo pipefail
out=$(realpath "$1")
test -d "$out"
export XDG_RUNTIME_DIR=$(mktemp -d)
chmod 700 "$XDG_RUNTIME_DIR"
pid=""
cleanup() {
  if [[ -n "$pid" ]]; then kill "$pid" 2>/dev/null || true; wait "$pid" 2>/dev/null || true; fi
  rm -rf -- "$XDG_RUNTIME_DIR"
}
trap cleanup EXIT
export WAYLAND_DISPLAY=genesis-test
weston --backend=headless --renderer=pixman --socket="$WAYLAND_DISPLAY" --idle-time=0 --no-config --width=1024 --height=768 > "$out/weston.log" 2>&1 &
pid=$!
for i in $(seq 1 40); do
  [[ -S "$XDG_RUNTIME_DIR/$WAYLAND_DISPLAY" ]] && break
  kill -0 "$pid"
  sleep .25
done
test -S "$XDG_RUNTIME_DIR/$WAYLAND_DISPLAY"
wayland-info > "$out/wayland-info.txt"
grep -q wl_compositor "$out/wayland-info.txt"
export QT_QPA_PLATFORM=wayland QT_QUICK_BACKEND=software
timeout 25s python3 - "$out" <<'PY'
import sys
from pathlib import Path
from PySide6.QtGui import QGuiApplication
from PySide6.QtQuick import QQuickView
from PySide6.QtCore import QUrl, QTimer
app = QGuiApplication([])
assert app.platformName().startswith("wayland")
view = QQuickView()
view.setSource(QUrl.fromLocalFile(str(Path("tests/graphics-probe.qml").resolve())))
if view.status() == QQuickView.Status.Error:
    sys.exit(1)
view.show()
def capture():
    image = view.grabWindow()
    if image.isNull() or not image.save(str(Path(sys.argv[1]) / "wayland-client.png")):
        app.exit(1)
        return
    print("LUCASTA_WAYLAND_CLIENT_OK", flush=True)
    app.quit()
QTimer.singleShot(2500, capture)
QTimer.singleShot(15000, lambda: app.exit(2))
sys.exit(app.exec())
PY
kill -0 "$pid"
test -s "$out/wayland-client.png"
