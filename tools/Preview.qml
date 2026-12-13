import QtQuick
import "../share/plasma/plasmoids/org.takt.dashboard/contents/ui" as Takt

Rectangle {
    width: 1288; height: 992
    color: "#e4e4e1"
    Takt.Dashboard {
        anchors.fill: parent; anchors.margins: 20
        agenda: "2025-01-28 11:00-11:30 Standup\n2025-01-28 14:00-15:00 Design review\n2025-01-28 16:30-17:00 Release planning"
        sample: ({
            now: new Date(2025,0,28,10,24),
            system: [
                {value:42,detail:"3.4 GHz",history:[20,24,19,22,30,23,39,62,48,29,34,27,28,31,39,32,40,47,63,72,57,48,52,46,33,28,36,27,34,47,42]},
                {value:68,detail:"10.9 GB / 16.0 GB",history:[56,56,56,57,57,58,60,61,61,61,61,61,60,60,62,62,62,63,66,67,67,68,68,68,68,67,67,67,68,68,68]},
                {value:37,detail:"1.5 GB / 4.0 GB",history:[9,9,9,12,10,11,28,60,66,30,15,15,19,14,15,16,24,38,36,48,53,60,52,31,17,11,10,10,13,28,37]}
            ],
            weather: {place:"Kiel, DE",updated:"10:15",temp:12,code:2,days:[
                {high:16,low:7},{name:"Wed",high:15,low:8,code:0},{name:"Thu",high:14,low:7,code:2},
                {name:"Fri",high:12,low:6,code:61},{name:"Sat",high:11,low:5,code:3},{name:"Sun",high:13,low:6,code:0}
            ]},
            media: {identity:"Elisa",track:"Signal in the Static",artist:"The Archive",album:"Geometry",position:157000000,length:259000000,
                    canRaise:true,canGoPrevious:true,canGoNext:true,canPause:true,shuffle:1,loopStatus:1},
            power: {source:"On battery",percent:78,status:"5 h 42 min remaining",history:[
                96,96,96,95,95,95,95,94,94,94,93,93,93,93,92,92,92,91,91,91,
                91,90,90,90,89,89,89,88,88,88,87,87,87,86,86,85,85,85,85,84,
                84,84,83,83,83,82,82,82,82,81,81,81,80,80,80,79,79,79,79,78,78
            ]},
            network: {label:"HomeNet",strength:94,security:"WPA3",vpn:true,down:"312.6 Mb/s",up:"47.8 Mb/s"}
        })
    }
}
