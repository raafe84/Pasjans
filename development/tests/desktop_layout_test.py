"""Desktop Qt smoke test; not a vehicle runtime or parking-service test."""
import os, tempfile, sys
from pathlib import Path
os.environ.setdefault("QT_QPA_PLATFORM","offscreen")
os.environ.setdefault("QT_QUICK_BACKEND","software")
from PySide6.QtCore import QUrl, QPoint, Qt
from PySide6.QtGui import QGuiApplication
from PySide6.QtQuick import QQuickView
from PySide6.QtTest import QTest
ROOT=Path(__file__).resolve().parents[1]
with tempfile.TemporaryDirectory() as d:
    os.environ["XDG_DATA_HOME"]=d
    app=QGuiApplication([])
    view=QQuickView()
    view.setResizeMode(QQuickView.ResizeMode.SizeRootObjectToView)
    view.setSource(QUrl.fromLocalFile(str(ROOT/"qml/Desktop.qml")))
    assert view.status()==QQuickView.Status.Ready, [e.toString() for e in view.errors()]
    view.resize(748,840); view.show(); QTest.qWait(150)
    root=view.rootObject()
    def frame():return root.property("frame").toVariant()
    def click(x,y):QTest.mouseClick(view,Qt.MouseButton.LeftButton,Qt.KeyboardModifier.NoModifier,QPoint(x,y)); QTest.qWait(35)
    assert len(frame()["stock"])==24
    click(65,150); assert len(frame()["stock"])==23 and len(frame()["waste"])==1
    click(280,798); assert len(frame()["stock"])==24 and len(frame()["waste"])==0
    click(680,35); assert frame()["paused"]
    click(65,150); assert len(frame()["stock"])==24
    click(680,35); assert not frame()["paused"]
    click(466,798); assert root.property("suggestion").toVariant() is not None
    click(90,798); assert root.property("confirmNew")
    # Cancel via actual button geometry, if still showing.
    if root.property("confirmNew"):
        from PySide6.QtQuick import QQuickItem
        from PySide6.QtCore import QPointF
        cancel=root.findChild(QQuickItem,"cancelNew"); pt=cancel.mapToScene(QPointF(cancel.width()/2,cancel.height()/2));click(round(pt.x()),round(pt.y()))
    assert not root.property("confirmNew")
    # Use hint for actual drag-and-drop, drawing stock until a legal card move appears.
    for _ in range(52):
        click(466,798); hint=root.property("suggestion").toVariant()
        if hint and not hint.get("draw"):break
        click(65,150)
    assert hint and not hint.get("draw")
    source,target=hint["from"],hint["to"]
    if source["kind"]=="table":
        col=source["pile"]; row=source["index"]; f=frame()
        n=len(f["table"][col]); h=f["hidden"][col]; up=max(0,n-h-1)
        gap=min(36,max(14,(682-42-183-126-h*17)/up)) if up else 36
        y=183+min(row,h)*17+max(0,row-h)*gap
        src=QPoint(10+8+col*103+47,72+round(y)+10)
    else:
        col=1 if source["kind"]=="waste" else 3+source["pile"]
        src=QPoint(10+8+col*103+47,72+75)
    dst=QPoint(10+8+(target["pile"]+(3 if target["kind"]=="found" else 0))*103+47,72+(80 if target["kind"]=="found" else 220))
    before=frame()["moves"]
    QTest.mousePress(view,Qt.MouseButton.LeftButton,Qt.KeyboardModifier.NoModifier,src)
    QTest.mouseMove(view,dst,50);QTest.mouseRelease(view,Qt.MouseButton.LeftButton,Qt.KeyboardModifier.NoModifier,dst)
    QTest.qWait(50);assert frame()["moves"]==before+1
    view.resize(374,420);QTest.qWait(30)
    assert root.width()==374 and root.height()==420
    print("PASS desktop QML: draw, undo, pause, hint, cancel new, drag, responsive scaling.")
