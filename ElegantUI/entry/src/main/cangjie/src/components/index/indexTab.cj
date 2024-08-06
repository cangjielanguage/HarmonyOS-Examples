/**
 * Created on 2024/7/30
 */
package ohos_app_cangjie_entry.components.index

import ohos.base.*
import ohos.component.*
import ohos.state_macro_manage.*
import ohos.state_manage.*
import ohos.resource_manager.*
import ohos_app_cangjie_entry.utils.MyDataSource
import std.collection.ArrayList

@Component
public class IndexTab {
    let dataSource = MyDataSource<(String, String)>(
        ArrayList<(String, String)>([
            ("仓颉",
                "仓颉编程语言是一款面向全场景智能的新一代编程语言，主打原生智能化、天生全场景、高性能、强安全。融入鸿蒙生态，为开发者提供良好的编程体验。"),
            ("ArkUI",
                "ArkUI是一套构建分布式应用界面的声明式UI开发框架。它使用简洁的UI信息语法、丰富的UI组件、以及实时界面预览工具，帮助您提升HarmonyOS应用界面开发效率30%。您只需使用一套ArkTS API，就能在多个HarmonyOS设备上提供生动而流畅的用户界面体验。"),
            ("DevEco Studio",
                "面向HarmonyOS应用及元服务开发者提供的集成开发环境(IDE)， 助力高效开发。")
        ])
    )

    func build() {
        Column() {
            Text("Tabs").outerTitle()

            Column() {
                Tabs(BarPosition.Start) {
                    LazyForEach(
                        this.dataSource,
                        itemGeneratorFunc: {
                            element: (String, String), index: Int64 =>
                                TabContent() {
                                    Row() {
                                        Text(element[1])
                                    }.height(120)
                                }.tabBar(element[0])
                        }
                    )
                }.scrollable(true)  // 设置可以通过左右滑动来切换
                .width(100.percent)
                .height(280)
                .padding(10)
                .barMode(BarMode.Scrollable)  // 设置布局模式为可滑动
                .animationDuration(400)  // 滑动动画时长
            }.borderWidth(1).borderColor(0xe0e0e0)
        }.card().width(100.percent).padding(10)
    }
}

