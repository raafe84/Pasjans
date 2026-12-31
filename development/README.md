# Development

- src/engine.js: original ES5 game logic; tools/build.py generates qml/Engine.js.
- qml/GameView.qml, CardFace.qml, GameButton.qml: scalable full-area interface.
- qml/SensusPanel.qml: fail-closed vehicle gate; main.qml: host-safe HMI bounds.
- native/: WinCE/ARM host using OpenIHU, HMI fullscreen maximization.
- tools/build_package.py: tests, native build, ZIP and preview store index.
- tools/preview.py: PC-only preview.
- tests/: engine, desktop QML, native layout; no dedicated unit test of vehicle gate.
- docs/: candidate IDs, test results.
