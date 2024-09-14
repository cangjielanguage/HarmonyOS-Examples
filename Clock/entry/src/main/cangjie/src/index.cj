package ohos_app_cangjie_entry

import cj_res_entry.app
import ohos.base.*
import ohos.component.*
import ohos.state_manage.*
import ohos.state_macro_manage.*
import ohos_app_cangjie_entry.utils.*
import std.time.*
import std.sync.*
import ohos.display.*
import ohos.concurrency.*

@Entry
@Component
class MyView {
    @State
    var canvasWidth: Float64 = 360.0
    var settings: RenderingContextSettings = RenderingContextSettings(antialias: true)
    var context: CanvasRenderingContext2D = CanvasRenderingContext2D(this.settings)
    private var radius: Float64 = 180.0
    private var timer: Timer = Timer.once(
        Duration.second,
        {
            => AppLog.info("initial timer")
        }
    )
    private var drawClock: DrawClock = DrawClock()
    let HEIGHT_ADD: Float64 = 140.0;

    func updateTime() {
        this.context.clearRect(0.0, 0.0, this.canvasWidth, this.canvasWidth + HEIGHT_ADD)
        let nowTime: DateTime = DateTime.now()
        let hour = nowTime.hour
        let minute = nowTime.minute
        let second = nowTime.second
        let time = "${this.timeFormat(hour)}:${this.timeFormat(minute)}:${this.timeFormat(second)}"
        this.drawClock.drawClock(this.context, Float64(this.radius), Float64(this.canvasWidth), Float64(hour),
            Float64(minute), Float64(second), time)
    }

    func timeFormat(time: Int64) {
        if (time < 10) {
            return "0${time}"
        } else {
            return "${time}"
        }
    }

    protected override func onPageShow() {
        this.updateTime()
        this.timer = Timer.repeat(
            Duration.Zero,
            Duration.second,
            {
                => launch {
                    AppLog.info("width: ${this.canvasWidth.toString()}")
                    this.updateTime()
                }
            },
            style: CatchupStyle.Skip
        )
    }

    protected override func onPageHide() {
        this.timer.cancel()
    }
    //TODO 发现一段时间getDefalutDisplaySync获取height会报错，待排查
    protected override func aboutToAppear() {
        try {
            let displayClass: Display = getDefaultDisplaySync()
            if (displayClass.width > displayClass.height) {
                this.canvasWidth = Float64(displayClass.height) * 0.25
                AppLog.info("width: ${this.canvasWidth.toString()}")
            } else {
                this.canvasWidth = Float64(displayClass.width) * 0.25
                AppLog.info("width2: ${this.canvasWidth.toString()}")
            }
            this.radius = this.canvasWidth / 2.0
        } catch (exception: Exception) {
            AppLog.error(exception.toString())
        }
    }

    func build() {
        Stack(Alignment.Center) {
            Canvas(this.context).padding(top: 76).width(this.canvasWidth).height(this.canvasWidth + HEIGHT_ADD).onReady(
                {
                    =>
                    this.updateTime()
                    this.timer = Timer.repeat(
                        Duration.Zero,
                        Duration.second,
                        {
                            => launch {
                                AppLog.info("width: ${this.canvasWidth.toString()}")
                                this.updateTime()
                            }
                        }
                    )
                }
            )
        }.width(100.percent).height(100.percent)
    }
}
