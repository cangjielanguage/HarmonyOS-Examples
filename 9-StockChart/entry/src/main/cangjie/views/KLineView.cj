/**
 * Created on 2026/1/22
 */
package ohos_app_cangjie_entry.views

import kit.ArkUI.*
import ohos.arkui.state_macro_manage.*
import ohos_app_cangjie_entry.constants.StyleConstants
import ohos_app_cangjie_entry.viewmodels.KLineViewModel

@Component
public class KLineView {
    @LocalStorageLink["kLineViewModel"]
    var viewModel: KLineViewModel = KLineViewModel()

    private let renderer = KLineRenderer()
    private let scroller = Scroller()

    private let kLineContext  = CanvasRenderingContext2D(RenderingContextSettings(antialias: true))
    private let volumeContext = CanvasRenderingContext2D(RenderingContextSettings(antialias: true))

    protected override func aboutToAppear() {
        viewModel.addRedrawCallback("dailykline_and_volume") {
            drawAllCharts()
        }
    }

    func build() {
        Scroll(scroller) {
            Column {
                Canvas(kLineContext)
                    .height(StyleConstants.MAIN_CHART_HEIGHT)
                    .width(viewModel.renderContext.totalWidth)
                    .onReady ({
                        =>
                        drawAllCharts()
                    })

                Canvas(volumeContext)
                    .height(StyleConstants.VOLUME_CHART_HEIGHT)
                    .width(viewModel.renderContext.totalWidth)
                    .onReady ({
                        =>
                        drawAllCharts()
                    })
            }
        }
        .scrollBar(BarState.Off)
        .width(StyleConstants.FULL_WIDTH)
        .scrollable(ScrollDirection.Horizontal)
        .onDidScroll ({ xOffset, _yOffset, _state =>
            viewModel.updateVisibleRange(xOffset)
        })
    }

    private func drawAllCharts() {
        if (!viewModel.renderContext.fullData.isEmpty()) {
            renderer.drawKLineChart(kLineContext, viewModel.renderContext)
            renderer.drawVolumeChart(volumeContext, viewModel.renderContext)
        }
    }
}
