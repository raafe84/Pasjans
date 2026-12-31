import QtQuick 2.0
import QtQuick.LocalStorage 2.0 as SQL
Item {
    function db(){ return SQL.LocalStorage.openDatabaseSync("PasjansProgress","1.0","Pasjans zapis rozgrywki",24000) }
    function load(){var result=null;db().transaction(function(tx){tx.executeSql("CREATE TABLE IF NOT EXISTS game (id INTEGER PRIMARY KEY, state TEXT)");var r=tx.executeSql("SELECT state FROM game WHERE id=1").rows;if(r.length)result=JSON.parse(r.item(0).state)});return result}
    function save(state){db().transaction(function(tx){tx.executeSql("CREATE TABLE IF NOT EXISTS game (id INTEGER PRIMARY KEY, state TEXT)");tx.executeSql("INSERT OR REPLACE INTO game (id,state) VALUES (1,?)",[JSON.stringify(state)])})}
}
