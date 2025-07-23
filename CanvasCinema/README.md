# 电影选座示例

本项目是 HarmonyOS 官方 [电影选座 ArkTS 示例](https://developer.huawei.com/consumer/cn/doc/architecture-guides/canvas_cinema-0000002272398929) 的仓颉语言重写版本。旨在演示如何使用仓颉语言构建一个功能完整的电影选座应用场景。

## 场景介绍

电影选座是票务和生活类应用中的典型交互场景。用户可以直观地看到影厅的座位布局，根据座位的不同类型（如黄金区、特惠区）进行选择。用户可以点击座位进行选择、再次点击取消选择，并在底部信息卡片中看到已选座位的列表，最后进行确认。

## 效果预览

![示例](example.gif)

## 实现思路

本示例采用 MVVM（Model-View-ViewModel）架构思想，通过组件化方式构建 UI，核心业务逻辑和状态管理由 ViewModel (`SeatSelection`) 统一负责。

1.  **核心状态管理 (`SeatSelection.cj`)**
    -   使用 `@Observed` 定义 `SeatSelection` 类作为 ViewModel，使其成为可观察对象。
    -   `seatsState`: 一个二维 `ObservedArrayList`，存储了整个影厅所有座位的实时状态（如：可选、已售、已选）。
    -   `selectedSeats`: 一个 `ObservedArrayList`，用于存放用户当前选择的所有座位信息 `SeatInfo`。
    -   通过 `handleSeatClick`、`deleteSelected` 和 `soldSelected` 等方法，封装了所有对座位状态的操作逻辑，UI 组件只需调用这些方法即可，无需关心具体实现。

2.  **Canvas 动态绘制 (`SeatCanvas.cj`)**
    -   界面的核心是 `Canvas` 组件，通过其 `CanvasRenderingContext2D` 上下文进行绘制。
    -   `drawAllSeats` 方法会遍历 `viewModel.seatsState` 状态矩阵。根据每个座位的类型（`SEAT_TYPE`），从 `StyleConstants` 中获取对应的填充色和边框色。
    -   通过 `moveTo`、`lineTo` 和 `quadraticCurveTo` 等 API 绘制出带圆角的座位形状，并通过 `fill()` 和 `stroke()` 完成上色。
    -   当座位状态发生变化时（通过 `@Watch` 监听或回调触发），`drawAllSeats` 会被重新调用，实现画布的刷新。

3.  **用户交互与事件处理**
    -   为 `Canvas` 组件绑定 `onClick` 点击事件。
    -   事件回调函数会根据点击的屏幕坐标 (`evt.x`, `evt.y`) 和预设的座位尺寸及间距，精确计算出用户点击的是座位矩阵中的哪一行、哪一列。
    -   计算出座位信息后，调用 `viewModel.handleSeatClick()` 方法，将用户操作传递给 ViewModel。ViewModel 更新状态后，所有依赖该状态的 UI（如 Canvas 画布、底部已选列表）都会自动重新渲染。

4.  **UI 组件化构建**
    -   整个页面由多个独立的仓颉组件构成，如 `Title`（标题与图例）、`SeatMap`（座位图）、`Card`（底部信息卡）和 `SelectedSeat`（已选座位标签）。
    -   `Card` 组件通过 `ForEach` 循环，动态渲染 `viewModel.selectedSeats` 列表，实时展示用户的选择。
    -   使用 `@LocalStorageLink` 在各组件间共享同一个 `viewModel` 实例，保证了数据源的唯一性和状态同步的便捷性。

## 工程目录

```
├── entry/src/main/cangjie              // 仓颉源代码
│   ├── ability_stage.cj                // AbilityStage
│   ├── main_ability.cj                 // 主 Ability，负责窗口创建和加载首页
│   ├── index.cj                        // 应用主页入口 (@Entry)
│   ├── components                      // UI组件
│   │   ├── Card.cj                     // 底部信息卡片，显示已选座位和确认按钮
│   │   ├── MyDialog.cj                 // 自定义确认支付对话框
│   │   ├── SeatCanvas.cj               // 核心组件，使用Canvas绘制座位图并处理点击
│   │   ├── SeatMap.cj                  // 座位图容器，组合了Canvas和行号
│   │   ├── SelectedSeat.cj             // 单个已选座位标签组件
│   │   ├── Tag.cj                      // 图例标签组件
│   │   └── Title.cj                    // 顶部标题和图例信息组件
│   ├── constants                       // 常量和数据模型
│   │   ├── data_constants.cj           // 静态数据（电影名、座位布局等）
│   │   ├── seat_info.cj                // 座位信息结构体 (SeatInfo)
│   │   ├── seat_type.cj                // 座位类型枚举 (SEAT_TYPE)
│   │   └── style_constants.cj          // 样式常量（颜色、尺寸等）
│   └── view_model                      // 视图模型
│       └── seat_selection.cj           // 核心状态管理逻辑 (SeatSelection)
└── entry/src/main/resources            // 应用资源目录
```