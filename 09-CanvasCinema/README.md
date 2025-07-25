# 电影选座示例

本项目是 HarmonyOS 官方 [电影选座 ArkTS 示例](https://developer.huawei.com/consumer/cn/doc/architecture-guides/canvas_cinema-0000002272398929) 的仓颉语言重写版本。旨在演示如何使用仓颉语言和 Canvas 构建一个功能完整的电影选座应用场景。

## 场景介绍

电影选座是票务和生活类应用中的典型交互场景。用户可以直观地看到影厅的座位布局，根据座位的不同类型（如黄金区、特惠区）进行选择。用户可以点击座位进行选择、再次点击取消选择，并在底部信息卡片中看到已选座位的列表，最后进行确认。

## 效果预览

![示例](example.gif)

## 实现思路

本示例采用 MVVM（Model-View-ViewModel）架构思想，通过组件化方式构建 UI，核心业务逻辑和状态管理由 ViewModel (`SeatSelection`) 统一负责。界面的核心座位图通过 `Canvas` 组件动态绘制，实现了高性能的渲染和灵活的交互。

1.  **核心状态管理 (`SeatSelection.cj`)**
    -   使用 `@Observed` 定义 `SeatSelection` 类作为 ViewModel，使其成为可观察对象。所有与选座相关的状态和业务逻辑都封装在此类中。
    -   `seatsState`: 一个二维 `ObservedArrayList`，存储了整个影厅所有座位的实时状态（如：可选、已售、已选）。UI 的渲染源于此数据。
    -   `selectedSeats`: 一个 `ObservedArrayList`，用于存放用户当前选择的所有座位信息 (`SeatInfo` 结构体)。
    -   通过 `handleSeatClick`、`deleteSelected` 和 `soldSelected` 等方法，封装了所有对座位状态的操作逻辑。UI 组件只需调用这些方法来表达用户意图，而无需关心状态如何变化的具体实现。

    ```cangjie
    // entry/src/main/cangjie/view_model/SeatSelection.cj
    @Observed
    public class SeatSelection {
        @Publish
        public var seatsState: ObservedArrayList<ObservedArray<SEAT_TYPE>> = ...

        @Publish
        public var selectedSeats: ObservedArrayList<SeatInfo> = ...

        public func handleSeatClick(seatInfo: SeatInfo) {
            match (seatsState[seatInfo.row][seatInfo.col]) {
                case SOLD => // 已售，提示用户
                case SELECTED => // 已选，则取消选择
                case _ => // 其他情况，执行选择
            }
        }
        // ... 其他业务逻辑
    }
    ```

2.  **Canvas 动态绘制 (`SeatCanvas.cj`)**
    -   界面的核心座位图由 `Canvas` 组件承载，通过其 `CanvasRenderingContext2D` 上下文进行绘制，以获得高性能和高自定义度。
    -   **首次绘制**：`onReady` 回调中调用 `drawAllSeats` 方法，该方法遍历 `viewModel.seatsState` 状态矩阵，根据每个座位的类型（`SEAT_TYPE`），从 `StyleConstants` 中获取对应的填充色和边框色，调用 `drawSeat` 绘制每个座位。
    -   **交互与更新**：为 `Canvas` 绑定了 `onClick` 事件。`handleCanvasClick` 方法会根据点击的屏幕坐标 (`evt.x`, `evt.y`) 和预设的座位尺寸及间距，精确计算出用户点击的座位在矩阵中的行和列。随后，调用 `viewModel.handleSeatClick` 方法将操作分发给 ViewModel。
    -   **增量刷新**：ViewModel 中维护一个回调 `onStateChangeCallback`。当座位状态改变后，ViewModel 会调用此回调，`SeatCanvas` 仅需重绘发生变化的单个座位（`drawSeat`），而非刷新整个画布。

    ```cangjie
    // entry/src/main/cangjie/components/SeatCanvas.cj
    private func handleCanvasClick(evt: ClickEvent) {
        // 根据点击坐标计算座位行列
        let gridCol = Int64(floor((evt.x - ...) / ...))
        let gridRow = Int64(floor((evt.y - ...) / ...))
        
        // 验证点击有效性后，将事件交由 viewModel 处理
        if(isValidClick) {
            this.viewModel.handleSeatClick(SeatInfo(gridRow, gridCol))
        }
    }

    private func drawSeat(row: Int64, col: Int64, seatType: SEAT_TYPE) {
        // ... 设置颜色和线宽
        this.context.fillStyle(StyleConstants.FILL_COLOR[seatType])
        this.context.strokeStyle(StyleConstants.STROKE_COLOR[seatType])

        // ... 使用 moveTo, lineTo, quadraticCurveTo 绘制带圆角的矩形
        this.context.beginPath()
        // ... 绘制路径
        this.context.closePath()
        
        this.context.fill()
        this.context.stroke()
    }
    ```

3.  **UI 组件化与状态共享**
    -   整个页面由多个独立的仓颉组件构成，如 `Title`（标题与图例）、`SeatMap`（座位图容器）、`Card`（底部信息卡）和 `SelectedSeat`（已选座位标签），实现了良好的代码组织和复用。
    -   使用 `@LocalStorageLink['viewModel']` 装饰器在各个需要感知状态的组件间共享同一个 `viewModel` 实例。这保证了全应用数据源的唯一性，当 ViewModel 状态更新时，所有依赖该状态的组件都会自动刷新，实现了响应式UI。

## 工程目录

```
├── entry/src/main/cangjie              // 仓颉源代码
│   ├── MainAbility.cj                  // 主 Ability，负责窗口创建和加载首页
│   ├── AbilityStage.cj                 // AbilityStage
│   ├── Index.cj                        // 应用主页入口 (@Entry)
│   ├── components                      // UI组件
│   │   ├── Card.cj                     // 底部信息卡片，显示已选座位和确认按钮
│   │   ├── MovieInfo.cj                // 电影信息组件
│   │   ├── MyDialog.cj                 // 自定义确认支付对话框
│   │   ├── SeatCanvas.cj               // 核心组件，使用Canvas绘制座位图并处理点击
│   │   ├── SeatMap.cj                  // 座位图容器，组合了Canvas和行号
│   │   ├── SeatSelectionBar.cj         // 已选座位或推荐座位的滚动条
│   │   ├── SelectedSeat.cj             // 单个已选座位标签组件
│   │   ├── Tag.cj                      // 图例标签组件
│   │   └── Title.cj                    // 顶部标题和图例信息组件
│   ├── constants                       // 常量和数据模型
│   │   ├── AreaInfo.cj                 // 图例信息类
│   │   ├── DataConstants.cj            // 静态数据（电影名、座位布局等）
│   │   ├── SeatInfo.cj                 // 座位信息结构体 (SeatInfo)
│   │   ├── SeatType.cj                 // 座位类型枚举 (SEAT_TYPE)
│   │   └── StyleConstants.cj           // 样式常量（颜色、尺寸等）
│   └── view_model                      // 视图模型
│       └── SeatSelection.cj            // 核心状态管理逻辑 (SeatSelection)
└── entry/src/main/resources            // 应用资源目录
```