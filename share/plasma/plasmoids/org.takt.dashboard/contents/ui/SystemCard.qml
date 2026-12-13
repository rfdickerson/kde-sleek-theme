import QtQuick
import org.kde.ksysguard.sensors as Sensors

Card {
    id: system
    candyAccent: "#236e9a"
    title: "System monitor"; icon: "monitor"; tall: true
    contextText: "Last 60 s    ·    0–100%"
    property var sample
    Sensors.Sensor { id: used; sensorId: system.sample ? "" : "memory/physical/used" }
    Sensors.Sensor { id: total; sensorId: system.sample ? "" : "memory/physical/total" }
    Sensors.Sensor { id: frequency; sensorId: system.sample ? "" : "cpu/all/averageFrequency" }
    Sensors.Sensor { id: gpuMemory; sensorId: system.sample ? "" : "gpu/all/usedVram" }
    Sensors.Sensor { id: gpuTotal; sensorId: system.sample ? "" : "gpu/all/totalVram" }
    Repeater {
        model: ["CPU","Memory","GPU"]
        Item {
            id: metric
            required property string modelData
            required property int index
            x: system.margin; y: 56 + index*height; width: system.span; height: 82
            readonly property var demo: system.sample?.[index]
            readonly property real percent: demo ? demo.value : sensor.status === Sensors.Sensor.Ready && sensor.value != null ? Number(sensor.value) : -1
            Sensors.Sensor {
                id: sensor
                sensorId: system.sample ? "" : ["cpu/all/usage","memory/physical/usedPercent","gpu/all/usage"][metric.index]
            }
            Label {
                x: 0; y: detail.text ? 16 : 28; height: 28
                text: metric.modelData; strong: true; size: 16
            }
            Label {
                id: detail
                x: 0; y: 46; width: 184; height: 22; size: 12; numeric: true
                color: system.secondary; fontSizeMode: Text.HorizontalFit; minimumPixelSize: 11
                text: metric.demo ? metric.demo.detail : metric.percent < 0 ? "Unavailable" :
                      metric.index === 0 ? (frequency.value > 0 ? frequency.formattedValue : "") :
                      metric.index === 1 ? (total.value > 0 && used.value != null ? used.formattedValue + " / " + total.formattedValue : "") :
                      gpuMemory.status === Sensors.Sensor.Ready && gpuTotal.value > 0 ? gpuMemory.formattedValue + " / " + gpuTotal.formattedValue : ""
            }
            Plot {
                x: 188; anchors.verticalCenter: parent.verticalCenter; width: 252; height: 54
                continuous: system.motion
                intervalMs: 2000; windowMs: 60000; reading: metric.percent
                example: metric.demo?.history ?? null
                visible: metric.percent >= 0 || points.length > 0
            }
            Label {
                anchors.right: parent.right; anchors.verticalCenter: parent.verticalCenter
                text: metric.percent >= 0 ? Math.round(metric.percent) + "%" : "—"
                strong: true; size: 32
            }
            Rule { y: parent.height-1; width: parent.width; visible: metric.index !== 2 }
        }
    }
}
