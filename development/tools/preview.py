"""Local desktop preview only. pip install PySide6-Essentials."""
import sys
from pathlib import Path
from PySide6.QtCore import QUrl
from PySide6.QtGui import QGuiApplication
from PySide6.QtQuick import QQuickView
app=QGuiApplication(sys.argv)
view=QQuickView()
view.setResizeMode(QQuickView.ResizeMode.SizeRootObjectToView)
view.setSource(QUrl.fromLocalFile(str(Path(__file__).resolve().parents[1]/"qml/Desktop.qml")))
if view.status()!=QQuickView.Status.Ready:raise SystemExit("\n".join(e.toString() for e in view.errors()))
view.resize(748,840)
view.show()
sys.exit(app.exec())
