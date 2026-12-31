import QtQuick 2.0
import "Engine.js" as Engine

Rectangle {
    id: root
    width:748; height:840; color:"#102d2b"
    property var game: new Engine.Game()
    property var frame:game.frame()
    property var picked:null
    property var suggestion:null
    property var store:null
    property bool confirmNew:false
    property bool dragging:false
    property real dragX:0
    property real dragY:0
    property var dragFrom:null
    property string notice:"Dotknij karty, potem miejsca docelowego."
    property real scaleUnit:Math.min(width/748,height/840)
    function sync(){frame=game.frame()}
    function save(){if(store){try{store.save(game.exportState())}catch(e){store=null}}}
    function clearPick(){picked=null;suggestion=null;dragging=false;dragFrom=null}
    function live(){return visible&&enabled&&!frame.paused&&!frame.won&&!confirmNew}
    function pause(){clearPick();confirmNew=false;game.pause();sync();save()}
    function toggle(){if(!visible||!enabled||frame.won)return;clearPick();game.toggle();sync();save()}
    function actionDraw(){if(!live())return;clearPick();if(game.draw())notice=frame.stock.length?"Dobierz kartę lub przełóż ją na planszę.":"Stos dobierania można odnowić.";sync();save()}
    function applyMove(from,to){if(!live())return false;var ok=game.move(from,to);clearPick();sync();if(ok){notice=frame.won?"Wszystkie karty w bazach!":"Dobry ruch.";save()}else notice="Tutaj nie można położyć tej karty.";return ok}
    function tap(h){
        if(!live()||!h)return;
        suggestion=null;
        if(h.kind==="stock"){actionDraw();return}
        var dest= (h.kind==="table"||h.kind==="found")?Engine.source(h.kind,h.pile,0):null;
        if(picked&&dest&&game.canMove(picked,dest)){applyMove(picked,dest);return}
        if(picked&&Engine.same(picked,h)){clearPick();notice="Wybierz kartę.";return}
        if(game.cards(h).length){picked=h;notice="Wybierz miejsce docelowe."}
        else if(picked){notice="Ten ruch jest niedozwolony."}
        else notice="Wybierz odkrytą kartę.";
    }
    function hint(){if(!live())return;clearPick();suggestion=game.hint();if(!suggestion)notice="Brak podpowiedzi. Spróbuj cofnąć ruch.";else if(suggestion.draw)notice="Dobierz kartę ze stosu.";else{picked=suggestion.from;notice="Przenieś zaznaczoną kartę na zielone pole."}}
    function undo(){if(!visible||!enabled)return;clearPick();if(game.undo()){notice="Cofnięto ruch.";sync();save()}}
    function sendBase(){if(!live())return;var ok=picked?game.toFoundation(picked):game.autoFoundation();clearPick();sync();notice=ok?"Karta w bazie.":"Brak karty pasującej do bazy.";if(ok)save()}
    function restart(){if(!visible||!enabled)return;confirmNew=false;clearPick();game.newGame();sync();notice="Nowe rozdanie. Zacznij od odkrytych kart.";save()}
    function clockText(sec){var m=Math.floor(sec/60),s=sec%60;return m+":"+(s<10?"0":"")+s}
    Component.onCompleted:{var c=Qt.createComponent("RecordStore.qml");if(c.status===Component.Ready){try{store=c.createObject(root);var state=store.load();if(state&&game.loadState(state))sync()}catch(e){store=null}}}
    Component.onDestruction:save()
    onVisibleChanged:if(!visible)pause()
    onEnabledChanged:if(!enabled)pause()
    Timer {interval:1000;repeat:true;running:root.live();onTriggered:{root.game.tick();root.sync();if(root.frame.seconds%15===0)root.save()}}
    focus:true
    Keys.onPressed:{if(event.key===Qt.Key_Space)root.actionDraw();else if(event.key===Qt.Key_U)root.undo();else if(event.key===Qt.Key_H)root.hint();else if(event.key===Qt.Key_P)root.toggle();else return;event.accepted=true}
    Item {
        id:stage;objectName:"gameStage";width:748;height:840;anchors.centerIn:parent;scale:root.scaleUnit
        Text {x:16;y:16;text:"Pasjans";font.bold:true;font.pixelSize:29;color:"#f9f6ec"}
        Repeater {
            model:["RUCHY","CZAS","BAZY"]
            Rectangle {
                x:156+index*155;y:8;width:146;height:56;radius:8;color:"#18423c";border.color:"#315c52"
                Text {x:11;y:5;text:modelData;font.pixelSize:13;color:"#a1c9b9"}
                Text {x:11;y:23;text:[root.frame.moves,root.clockText(root.frame.seconds),root.frame.complete+"/52"][index];font.bold:true;font.pixelSize:23;color:"#f9f6ec"}
            }
        }
        GameButton {objectName:"pauseButton";x:625;y:8;width:109;height:56;label:root.frame.paused?"Wznów":"Pauza";enabled:!root.frame.won;onClicked:root.toggle()}
        Rectangle {
            id:board;objectName:"playField";x:10;y:72;width:728;height:682;radius:12;color:"#133b34";border.color:"#3b7564";clip:true
            property real cw:94
            property real ch:126
            property real dx:103
            property real x0:8
            property real topY:25
            property real tabY:183
            function cardX(col){return x0+col*dx}
            function cardY(col,row){var n=root.frame.table[col].length,h=root.frame.hidden[col],up=Math.max(0,n-h-1);var free=height-42-tabY-ch;var hideGap=17;var showGap=up?Math.min(36,Math.max(14,(free-h*hideGap)/up)):36;return tabY+Math.min(row,h)*hideGap+Math.max(0,row-h)*showGap}
            function selected(kind,col,row){if(!root.picked||root.picked.kind!==kind||root.picked.pile!==col)return false;return kind!=="table"||row>=root.picked.index}
            function hinted(kind,col){return !!root.suggestion&&((kind==="stock"&&root.suggestion.draw)||(!root.suggestion.draw&&root.suggestion.to.kind===kind&&root.suggestion.to.pile===col))}
            function hit(px,py,dest){
                var col=Math.floor((px-x0)/dx),row,n;
                if(col<0||col>6||py<topY||px<x0||px>width-5)return null;
                if(py<topY+ch+12){if(col===0)return Engine.source("stock",0,0);if(col===1)return Engine.source("waste",0,root.frame.waste.length-1);if(col>=3)return Engine.source("found",col-3,root.frame.found[col-3].length-1);return null;}
                if(py<tabY)return null;
                n=root.frame.table[col].length;
                if(dest)return Engine.source("table",col,0);
                if(!n)return Engine.source("table",col,0);
                for(row=n-1;row>=0;row--)if(py>=cardY(col,row)&&py<=cardY(col,row)+ch)return Engine.source("table",col,row);
                return null;
            }
            Text {x:board.cardX(0);y:5;text:"STOS";color:"#a1c9b9";font.pixelSize:13;font.bold:true}
            Text {x:board.cardX(1);y:5;text:"ODKRYTE";color:"#a1c9b9";font.pixelSize:13;font.bold:true}
            Text {x:board.cardX(3);y:5;text:"BAZY · AS → KRÓL";color:"#a1c9b9";font.pixelSize:13;font.bold:true}
            CardFace {id:stock;objectName:"stock";x:board.cardX(0);y:board.topY;width:board.cw;height:board.ch;cardId:root.frame.stock.length?root.frame.stock[root.frame.stock.length-1]:-1;faceUp:false;emptyLabel:root.frame.waste.length?"↻":"–";hinted:board.hinted("stock",0)}
            Text {x:board.cardX(0);width:board.cw;y:board.topY+board.ch+4;horizontalAlignment:Text.AlignHCenter;color:"#a9cdbf";font.pixelSize:14;text:root.frame.stock.length+" kart"}
            CardFace {objectName:"waste";x:board.cardX(1);y:board.topY;width:board.cw;height:board.ch;cardId:root.frame.waste.length?root.frame.waste[root.frame.waste.length-1]:-1;selected:board.selected("waste",0,0);emptyLabel:"–"}
            Repeater {
                model:4
                CardFace {
                    property int slot:index
                    objectName:"found"+index
                    x:board.cardX(index+3);y:board.topY;width:board.cw;height:board.ch
                    cardId:root.frame.found[index].length?root.frame.found[index][root.frame.found[index].length-1]:-1
                    emptyLabel:Engine.SUITS[index];selected:board.selected("found",index,0);hinted:board.hinted("found",index)
                }
            }
            Repeater {
                model:7
                Item {
                    id:col;property int pile:index;x:board.cardX(pile);y:0;width:board.cw;height:board.height
                    CardFace {y:board.tabY;width:board.cw;height:board.ch;emptyLabel:"K";hinted:board.hinted("table",col.pile);visible:root.frame.table[col.pile].length===0}
                    Repeater {
                        model:root.frame.table[col.pile].length
                        CardFace {
                            objectName:"card-"+col.pile+"-"+index
                            x:0;y:board.cardY(col.pile,index);width:board.cw;height:board.ch
                            cardId:root.frame.table[col.pile][index];faceUp:index>=root.frame.hidden[col.pile]
                            selected:board.selected("table",col.pile,index)
                            hinted:board.hinted("table",col.pile)&&index===root.frame.table[col.pile].length-1
                        }
                    }
                }
            }
            Text {x:9;y:board.height-28;width:board.width-18;height:25;horizontalAlignment:Text.AlignHCenter;color:"#c3ddce";font.pixelSize:17;text:root.notice;elide:Text.ElideRight}
            MouseArea {
                id:touch;anchors.fill:parent;enabled:root.live()
                property var pressHit:null;property real startX:0;property real startY:0
                onPressed:{startX=mouse.x;startY=mouse.y;pressHit=board.hit(mouse.x,mouse.y,false);root.dragging=false;root.dragFrom=null}
                onPositionChanged:{if(pressed&&pressHit&&root.game.cards(pressHit).length){if(!root.dragging&&(Math.abs(mouse.x-startX)>9||Math.abs(mouse.y-startY)>9)){root.dragFrom=pressHit;root.picked=pressHit;root.suggestion=null;root.dragging=true}if(root.dragging){root.dragX=mouse.x;root.dragY=mouse.y}}}
                onReleased:{if(root.dragging){var from=root.dragFrom;var target=board.hit(mouse.x,mouse.y,true);root.dragging=false;root.dragFrom=null;if(target)root.applyMove(from,target);else root.notice="Wybierz miejsce docelowe."}else root.tap(pressHit);pressHit=null}
                onCanceled:{root.dragging=false;root.dragFrom=null;pressHit=null}
            }
            Item {
                property var cards:root.dragFrom?root.game.cards(root.dragFrom):[]
                visible:root.dragging&&cards.length>0;z:8
                x:Math.max(0,Math.min(board.width-board.cw,root.dragX-board.cw*.5));y:Math.max(0,Math.min(board.height-board.ch,root.dragY-board.ch*.55))
                CardFace {width:board.cw;height:board.ch;cardId:parent.cards.length?parent.cards[0]:-1;selected:true;opacity:.92}
                Rectangle {visible:parent.cards.length>1;x:58;y:4;width:32;height:28;radius:8;color:"#174b3e";Text{anchors.centerIn:parent;color:"#fff";font.bold:true;text:"×"+parent.parent.cards.length}}
            }
            Rectangle {
                anchors.fill:parent;visible:root.frame.paused||root.frame.won||root.confirmNew;z:10;color:"#e610302b";radius:10
                MouseArea{anchors.fill:parent}
                Column {
                    anchors.centerIn:parent;width:460;spacing:16
                    Text {width:parent.width;horizontalAlignment:Text.AlignHCenter;wrapMode:Text.WordWrap;font.pixelSize:34;font.bold:true;color:"#f9f6ec";text:root.confirmNew?"Nowe rozdanie?":root.frame.won?"Pasjans ułożony!":"Pauza"}
                    Text {width:parent.width;horizontalAlignment:Text.AlignHCenter;wrapMode:Text.WordWrap;font.pixelSize:20;color:"#a9cdbf";text:root.confirmNew?"Obecne rozdanie zostanie zastąpione.":root.frame.won?root.frame.moves+" ruchów · "+root.clockText(root.frame.seconds):"Wznów, gdy możesz bezpiecznie grać."}
                    GameButton {objectName:"overlayAction";width:parent.width;height:66;primary:true;label:root.confirmNew||root.frame.won?"Nowa gra":"Wznów";onClicked:if(root.confirmNew||root.frame.won)root.restart();else root.toggle()}
                    GameButton {objectName:"cancelNew";visible:root.confirmNew;width:parent.width;height:54;label:"Anuluj";onClicked:root.confirmNew=false}
                }
            }
        }
        GameButton {objectName:"newButton";x:10;y:766;width:176;height:64;label:"Nowa gra";onClicked:{root.clearPick();root.confirmNew=true}}
        GameButton {objectName:"undoButton";x:194;y:766;width:176;height:64;label:"Cofnij";enabled:root.frame.canUndo&&!root.frame.paused&&!root.confirmNew;onClicked:root.undo()}
        GameButton {objectName:"hintButton";x:378;y:766;width:176;height:64;label:"Podpowiedź";enabled:root.live();onClicked:root.hint()}
        GameButton {objectName:"baseButton";x:562;y:766;width:176;height:64;label:"Do bazy";enabled:root.live();primary:true;onClicked:root.sendBase()}
    }
}
