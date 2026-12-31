/* Original Klondike engine, ES5 compatible with Qt 5.1 and Node. */
var RANKS=["A","2","3","4","5","6","7","8","9","10","J","Q","K"];
var SUITS=["♣","♦","♠","♥"];
function rank(id){return id%13+1;}
function suit(id){return Math.floor(id/13);}
function red(id){return suit(id)%2===1;}
function label(id){return RANKS[rank(id)-1]+SUITS[suit(id)];}
function copy(a){return JSON.parse(JSON.stringify(a));}
function isInt(n){return typeof n==="number"&&isFinite(n)&&Math.floor(n)===n;}
function top(a){return a.length?a[a.length-1]:-1;}
function source(kind,pile,index){return {kind:kind,pile:pile,index:index};}
function same(a,b){return !!a&&!!b&&a.kind===b.kind&&a.pile===b.pile&&a.index===b.index;}
function deck(rng){var a=[],i,j,t;for(i=0;i<52;i++)a.push(i);for(i=51;i>0;i--){j=Math.floor(rng()*(i+1));t=a[i];a[i]=a[j];a[j]=t;}return a;}
function initial(rng){var d=deck(rng),table=[],hidden=[],i,j;for(i=0;i<7;i++){table.push([]);for(j=0;j<=i;j++)table[i].push(d.pop());hidden.push(i);}return {stock:d,waste:[],table:table,hidden:hidden,found:[[],[],[],[]],moves:0,seconds:0,won:false};}
function runValid(cards){for(var i=1;i<cards.length;i++)if(rank(cards[i-1])!==rank(cards[i])+1||red(cards[i-1])===red(cards[i]))return false;return true;}
function validate(s){
    if(!s||!Array.isArray(s.stock)||!Array.isArray(s.waste)||!Array.isArray(s.table)||s.table.length!==7||!Array.isArray(s.hidden)||s.hidden.length!==7||!Array.isArray(s.found)||s.found.length!==4||!isInt(s.moves)||s.moves<0||!isInt(s.seconds)||s.seconds<0||typeof s.won!=="boolean")return false;
    var seen={},count=0,i,j,card,all=[s.stock,s.waste];
    for(i=0;i<7;i++){
        if(!Array.isArray(s.table[i])||!isInt(s.hidden[i])||s.hidden[i]<0||s.hidden[i]>Math.max(0,s.table[i].length-1)||!runValid(s.table[i].slice(s.hidden[i])))return false;
        all.push(s.table[i]);
    }
    var n=0;for(i=0;i<4;i++){if(!Array.isArray(s.found[i])||s.found[i].length>13)return false;for(j=0;j<s.found[i].length;j++)if(s.found[i][j]!==i*13+j)return false;n+=s.found[i].length;all.push(s.found[i]);}
    for(i=0;i<all.length;i++)for(j=0;j<all[i].length;j++){card=all[i][j];if(!isInt(card)||card<0||card>51||seen[card])return false;seen[card]=true;count++;}
    return count===52 && s.won===(n===52);
}
function Game(rng){this.rng=rng||Math.random;this.history=[];this.state=initial(this.rng);this.paused=false;}
Game.prototype.newGame=function(){this.state=initial(this.rng);this.history=[];this.paused=false;};
Game.prototype.frame=function(){var f=copy(this.state);f.paused=this.paused;f.canUndo=this.history.length>0;f.complete=f.found.reduce(function(a,b){return a+b.length;},0);return f;};
Game.prototype.exportState=function(){return copy(this.state);};
Game.prototype.loadState=function(state){if(!validate(state))return false;this.state=copy(state);this.history=[];this.paused=true;return true;};
Game.prototype.toggle=function(){if(this.state.won)return false;this.paused=!this.paused;return true;};
Game.prototype.pause=function(){this.paused=true;};
Game.prototype.tick=function(){if(!this.paused&&!this.state.won)this.state.seconds++;};
Game.prototype.remember=function(){this.history.push(copy(this.state));if(this.history.length>120)this.history.shift();};
Game.prototype.undo=function(){if(this.paused||!this.history.length)return false;var time=this.state.seconds;this.state=this.history.pop();this.state.seconds=time;return true;};
Game.prototype.draw=function(){var s=this.state;if(this.paused||s.won||(!s.stock.length&&!s.waste.length))return false;this.remember();if(s.stock.length)s.waste.push(s.stock.pop());else {s.stock=s.waste.slice().reverse();s.waste=[];}s.moves++;return true;};
Game.prototype.cards=function(from){
    var s=this.state;if(!from||typeof from.kind!=="string")return [];
    if(from.kind==="waste"&&s.waste.length)return [top(s.waste)];
    if(from.kind==="found"&&isInt(from.pile)&&from.pile>=0&&from.pile<4&&s.found[from.pile].length)return [top(s.found[from.pile])];
    if(from.kind==="table"&&isInt(from.pile)&&from.pile>=0&&from.pile<7&&isInt(from.index)&&from.index>=s.hidden[from.pile]&&from.index<s.table[from.pile].length){var a=s.table[from.pile].slice(from.index);return runValid(a)?a:[];}
    return [];
};
Game.prototype.canMove=function(from,to){
    if(this.paused||this.state.won||!to||!from||!isInt(to.pile))return false;
    if(from.kind===to.kind&&from.pile===to.pile)return false;
    var s=this.state,c=this.cards(from),id=c[0],last;
    if(!c.length)return false;
    if(to.kind==="found"&&to.pile>=0&&to.pile<4){return c.length===1&&suit(id)===to.pile&&rank(id)===s.found[to.pile].length+1;}
    if(to.kind==="table"&&to.pile>=0&&to.pile<7){last=top(s.table[to.pile]);return last<0?rank(id)===13:rank(last)===rank(id)+1&&red(last)!==red(id);}
    return false;
};
Game.prototype.move=function(from,to){
    if(!this.canMove(from,to))return false;
    var s=this.state,c=this.cards(from),a;this.remember();
    if(from.kind==="waste")s.waste.pop();
    else if(from.kind==="found")s.found[from.pile].pop();
    else {a=s.table[from.pile];a.splice(from.index);if(a.length&&s.hidden[from.pile]===a.length)s.hidden[from.pile]--;}
    if(to.kind==="table")s.table[to.pile]=s.table[to.pile].concat(c);else s.found[to.pile].push(c[0]);
    s.moves++;s.won=s.found.every(function(a){return a.length===13;});return true;
};
Game.prototype.toFoundation=function(from){var cards=this.cards(from);return cards.length===1&&this.move(from,source("found",suit(cards[0]),0));};
Game.prototype.sources=function(){var s=this.state,a=[],i,j;if(s.waste.length)a.push(source("waste",0,s.waste.length-1));for(i=0;i<7;i++)for(j=s.hidden[i];j<s.table[i].length;j++)a.push(source("table",i,j));return a;};
Game.prototype.hint=function(){
    if(this.paused||this.state.won)return null;
    var a=this.sources(),s=this.state,i,j,from,to,c;
    for(i=0;i<a.length;i++){from=a[i];c=this.cards(from);if(c.length===1){to=source("found",suit(c[0]),0);if(this.canMove(from,to))return {from:from,to:to};}}
    for(i=0;i<a.length;i++){from=a[i];for(j=0;j<7;j++){to=source("table",j,0);if(from.kind==="table"&&from.index===0&&!s.table[j].length)continue;if(this.canMove(from,to))return {from:from,to:to};}}
    if(s.stock.length||s.waste.length)return {draw:true};
    return null;
};
Game.prototype.autoFoundation=function(){var a=this.sources(),i;for(i=0;i<a.length;i++)if(this.toFoundation(a[i]))return true;return false;};
if(typeof module!=="undefined")module.exports={Game:Game,RANKS:RANKS,SUITS:SUITS,rank:rank,suit:suit,red:red,label:label,source:source,same:same,validate:validate,runValid:runValid};
