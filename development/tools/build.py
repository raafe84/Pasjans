"""Generate the shared ES5 engine used by QML; no deployment."""
from pathlib import Path
root = Path(__file__).resolve().parents[1]
src = (root / "src/engine.js").read_text(encoding="utf-8")
(root / "qml/Engine.js").write_text(".pragma library\n" + src.split('if(typeof module!==')[0], encoding="utf-8")
print("Built qml/Engine.js")
