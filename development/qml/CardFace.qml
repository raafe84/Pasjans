import QtQuick 2.0
import "Engine.js" as E
Rectangle {
    id: card
    property int cardId: -1
    property bool faceUp: true
    property bool selected: false
    property bool hinted: false
    property string emptyLabel: ""
    property bool compact: false
    radius: 8
    color: cardId<0?"#16483f":faceUp?"#f9f6ec":"#245f59"
    border.width: selected||hinted?3:1.5
    border.color: selected?"#ffd27b":hinted?"#8aead3":cardId<0?"#589889":faceUp?"#b5b4aa":"#9abdb0"
    Text { visible:card.cardId<0;anchors.centerIn:parent;text:card.emptyLabel;color:"#8dbbad";font.bold:true;font.pixelSize:Math.min(card.width*.29,28) }
    Item {
        anchors.fill:parent; visible:card.cardId>=0&&!card.faceUp
        Rectangle { anchors.fill:parent;anchors.margins:6;radius:5;color:"#18463f";border.color:"#69a597";border.width:1 }
        Rectangle { anchors.centerIn:parent;width:card.width*.39;height:width;rotation:45;radius:3;color:"#315f55";border.color:"#a1be92";border.width:2 }
        Rectangle { anchors.centerIn:parent;width:card.width*.16;height:width;rotation:45;radius:2;color:"#c9b57d" }
    }
    Item {
        anchors.fill:parent;visible:card.cardId>=0&&card.faceUp
        Text { x:7;y:3;text:card.cardId>=0?E.RANKS[E.rank(card.cardId)-1]:"";font.bold:true;font.pixelSize:21;color:card.cardId>=0&&E.red(card.cardId)?"#b62d3e":"#202f37" }
        Text { anchors.right:parent.right;anchors.rightMargin:7;y:3;text:card.cardId>=0?E.SUITS[E.suit(card.cardId)]:"";font.pixelSize:22;color:card.cardId>=0&&E.red(card.cardId)?"#b62d3e":"#202f37" }
        Text { anchors.centerIn:parent;text:card.cardId>=0?E.SUITS[E.suit(card.cardId)]:"";font.pixelSize:47;color:card.cardId>=0&&E.red(card.cardId)?"#b62d3e":"#202f37" }
        Text { anchors.right:parent.right;anchors.bottom:parent.bottom;anchors.margins:7;text:card.cardId>=0?E.RANKS[E.rank(card.cardId)-1]:"";font.bold:true;font.pixelSize:19;color:card.cardId>=0&&E.red(card.cardId)?"#b62d3e":"#202f37";rotation:180 }
        Text { anchors.left:parent.left;anchors.bottom:parent.bottom;anchors.margins:7;text:card.cardId>=0?E.SUITS[E.suit(card.cardId)]:"";font.pixelSize:19;color:card.cardId>=0&&E.red(card.cardId)?"#b62d3e":"#202f37";rotation:180 }
    }
}
