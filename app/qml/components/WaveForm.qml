import QtQuick 2.12
import QtCharts 2.3

ChartView {
    id: waveFormProgressBar
    height: units.gu(7)
    property int currentPosition: 0
    property var waveForm: []
    visible: false
    legend.visible: false

    BarSeries {
        id: mySeries
        BarSet { label: ""; values: waveForm }
        axisX: BarCategoryAxis { visible: false }
        axisY: BarCategoryAxis { visible: false }
        onBarsetsAdded: {
            for (const i in mySeries) {
                mySeries.at(i).color = "gray"
            }
        }
    }

    Timer {
        id: progressBarTimer
        interval: 1000
        running: false
        onTriggered: {
            mySeries.at(currentPosition).color = "blue"
            currentPosition++
        }
    }
    function play() {
        waveFormProgressBar.visible = true
        progressBarTimer.start()
    }
    function pause() {
        progressBarTimer.stop()
    }
    function stop() {
        waveFormProgressBar.visible = false
        progressBarTimer.stop()
        currentPosition = 0
    }
}
