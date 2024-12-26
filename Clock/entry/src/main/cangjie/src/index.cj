package ohos_app_cangjie_entry

import cj_res_entry.app
import ohos.base.*
import ohos.component.*
import ohos.state_manage.*
import ohos.state_macro_manage.*
import ohos_app_cangjie_entry.utils.*
import std.time.*
import std.sync.*
import std.format.*
import ohos.display.*
import ohos.concurrency.*

@Entry
@Component
class EntryView {
  var settings: RenderingContextSettings = RenderingContextSettings(antialias: true)
  var context: CanvasRenderingContext2D = CanvasRenderingContext2D(this.settings)
  @State var width: Float64 = 360.0
  var radius: Float64 = 180.0
  var timer: Timer = Timer.once(Duration.second, { =>
    AppLog.info("initial timer")
  })
  private var drawClock: DrawClock = DrawClock()
  let dH: Float64 = 140.0

  func updateTime() {
    this.context.clearRect(0.0, 0.0, width, width + dH)
    let time = DateTime.now()
    this.drawClock.drawClock(this.context, radius, width,
            Float64(time.hour), Float64(time.minute), Float64(time.second), time.toString('HH:mm:ss'))
  }

  protected override func onPageShow() {
    this.updateTime()
    this.timer = Timer.repeat(Duration.Zero, Duration.second, { =>
        launch { this.updateTime() }
      },
      style: CatchupStyle.Skip
    )
  }

  protected override func onPageHide() {
    this.timer.cancel()
  }

  protected override func aboutToAppear() {
    let display: Display = getDefaultDisplaySync()
    if (display.width > display.height) {
      width = Float64(display.height) * 0.25
    } else {
      width = Float64(display.width) * 0.25
    }
    this.radius = width / 2.0
  }

  func build() {
    Stack(Alignment.Center) {
      Canvas(this.context).padding(top: 76).width(width).height(width + dH)
    }.width(100.percent).height(100.percent)
  }
}
