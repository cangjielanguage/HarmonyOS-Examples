# 股票分时图示例

本项目是 HarmonyOS 官方 [股票行情走势 ArkTS 示例](https://developer.huawei.com/consumer/cn/doc/architecture-guides/stock_chart_x-0000002264336070) 的仓颉语言重写版本。旨在演示如何利用仓颉语言的特性，结合 `Canvas` 组件，构建一个动态、高性能的数据可视化图表场景。

## 场景介绍

分时图是金融、股票、理财类应用中的核心功能，它直观地展示了股票在单个交易日内的价格波动、成交量变化以及均价趋势。用户通过分时图可以快速了解市场的实时动态和短期走势。本示例完整实现了分时价格线、成交量柱状图的绘制和动态刷新。

## 效果预览

![示例](example.gif)

## 实现思路

本示例遵循 MVVM 架构思想，将 UI、状态和业务逻辑清晰分离。界面的核心图表由 `Canvas` 组件绘制，以实现高性能的动态渲染。所有业务逻辑和状态由 `TimeLineViewModel` 统一管理。

1.  **核心状态管理 (`TimeLineViewModel.cj`)**
    -   使用 `@Observed` 定义 `TimeLineViewModel` 类作为 ViewModel，使其成为可观察的数据源。所有图表数据、边界计算和更新逻辑都封装在此类中。通过 `@Publish` 装饰器，当 `displayNumberData` 状态发生变化时，所有依赖其状态的 UI 组件都会自动刷新。
    -   **模拟实时数据**：在 `startUpdating` 方法中，一次性从 `rawfile` 目录下的 JSON 文件加载全天数据。然后启动一个 `Timer`，每隔2秒钟向 `displayData` 数组中添加一个新的数据点，以此模拟实时数据流。
    -   **动态计算**：每当数据更新时，会重新计算价格坐标轴的最大/最小值 (`yAxisMax`, `yAxisMin`) 和成交量最大值 (`yAxisMaxVolume`)，以确保图表能根据数据动态调整范围。
    -   **回调函数更新**：每当数据更新时，通过回调函数重绘图表。

    ```cangjie
    // entry/src/main/cangjie/viewmodels/TimeLineViewModel.cj
    @Observed
    public class TimeLineViewModel {
        @Publish public var displayNumberData: DisplayNumberData = DisplayNumberData()
        public var displayData: ArrayList<TimeLineDataPoint> = ArrayList<TimeLineDataPoint>()
        public var yAxisMax: Float64 = 0.0
        public var yAxisMin: Float64 = 0.0
        // ...

        // 启动定时器，模拟数据更新
        private func startTimer() {
            this.updateTimer = Option.Some(Timer.repeat(Duration.second * 2, Duration.second * 2, { =>
                launch {
                    this.updateChartData() // 逐步添加新数据点
                }
            }))
        }

        // 更新图表数据并触发UI重绘
        private func updateChartData() {
            if (this.currentIndex < this.fullData.size - 1) {
                // ... 添加新数据点到 displayData
                this.displayData.append(nextPoint)

                // ... 重新计算坐标边界和更新显示的数字
                this.calculateBoundaries()
                this.calculateVolumeMax()
                this.updateDisplayNumbers(nextPoint)

                // 调用回调函数，通知 Canvas 重绘
                for (callback in this.onChartDataChange) {
                    callback()
                }
            } else {
                this.stopUpdating()
            }
        }
    }
    ```

2.  **Canvas 动态绘制 (`TimeLineChart.cj` & `TimeVolumeChart.cj`)**
    -   价格走势和成交量分别由 `TimeLineChart` 和 `TimeVolumeChart` 两个独立的 `Canvas` 组件承载，实现了视图的解耦。
    -   **注册重绘回调**：在 `Canvas` 的 `onReady` 回调中，每个图表组件都调用 `viewModel.addRedrawCallback` 方法，将自身的 `drawChart` 函数注册到 ViewModel。当 ViewModel 数据更新时，会遍历并执行所有注册的回调，从而驱动 `Canvas` 进行重绘。
    -   **封装绘制逻辑**：复杂的绘制操作被封装在 `StyleExtensions.cj` 中，例如 `drawGrid` (绘制网格)、`drawSmoothArea` (绘制平滑的面积图) 和 `drawLine` (绘制虚线/实线)，这让主绘图逻辑更清晰、更易于维护。
    -   **数据到坐标的映射**：在 `drawChart` 方法中，根据 ViewModel 提供的动态坐标边界，将数据点 (`TimeLineDataPoint`) 的价格和成交量映射为 `Canvas` 上的具体坐标，实现图表的正确渲染。

    ```cangjie
    // entry/src/main/cangjie/views/TimeLineChart.cj
    @Component
    public class TimeLineChart {
        @LocalStorageLink['timeLineViewModel']
        var viewModel: TimeLineViewModel = TimeLineViewModel()
        private let context = CanvasRenderingContext2D(...)

        func build() {
            Canvas(this.context)
                .onReady {
                    // 将重绘函数注册到 ViewModel
                    this.viewModel.addRedrawCallback { =>
                        this.drawChart()
                    }
                    this.drawChart() // 首次绘制
                }
        }

        private func drawChart() {
            // 清空画布
            this.context.clearRect(0, 0, Int64(canvasWidth), Int64(canvasHeight))
            if (this.viewModel.displayData.size == 0) { return }

            // 绘制网格、坐标轴和数据线
            let dims = ChartDimensions(canvasWidth, canvasHeight)
            this.context.drawGrid(dims, 5, 5) // 使用扩展方法
            this.drawLines(dims)
            this.drawAxes(dims)
        }
        // ...
    }
    ```

3.  **UI 组件化与状态共享**
    -   整个页面由多个独立的仓颉组件构成，如 `Title` (标题)、`Numbers` (指标数据)、`Quotes` (图表区域容器) 等，实现了良好的代码组织和复用。
    -   使用 `@LocalStorageLink['timeLineViewModel']` 装饰器在各个组件间共享同一个 `viewModel` 实例。这保证了全应用数据源的唯一性，当 ViewModel 状态更新时，所有依赖该状态的组件都会自动刷新，实现了高效的响应式 UI。

## 工程目录

```
├── entry/src/main/cangjie              // 仓颉源代码
│   ├── main_ability.cj                 // 主 Ability，负责窗口创建和加载首页
│   ├── ability_stage.cj                // AbilityStage
│   ├── index.cj                        // 应用主页入口 (@Entry)
│   ├── constants                       // 常量
│   │   ├── DataConstants.cj            // 数据常量（如标题）
│   │   └── StyleConstants.cj           // 样式常量（颜色、尺寸等）
│   ├── models                          // 数据模型
│   │   ├── ChartData.cj                // 图表数据点结构体 (TimeLineDataPoint)
│   │   ├── ChartDimensions.cj          // Canvas 尺寸与边距计算辅助类
│   │   └── DisplayNumberData.cj        // 用于UI显示的格式化数据模型
│   ├── viewmodels                      // 视图模型
│   │   └── TimeLineViewModel.cj        // 核心状态管理和业务逻辑
│   └── views                           // UI组件
│       ├── Content.cj                  // 主内容区域，包含指标和图表
│       ├── Numbers.cj                  // 顶部关键指标（价格、涨跌幅等）组件
│       ├── Quotes.cj                   // 图表容器，包含分时/日K切换逻辑
│       ├── StyleExtensions.cj          // UI组件及Canvas的样式扩展方法
│       ├── TimeLineChart.cj            // 核心组件，使用Canvas绘制分时价格图
│       ├── TimeVolumeChart.cj          // 核心组件，使用Canvas绘制成交量图
│       └── Title.cj                    // 顶部标题栏组件
└── entry/src/main/resources            // 应用资源目录（包含模拟数据JSON文件）
```