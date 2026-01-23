package ohos_app_cangjie_entry

import kit.ArkUI.*
import kit.AbilityKit.*
import kit.PerformanceAnalysisKit.Hilog

class MainAbility <: UIAbility {
    public init() {
        super()
        registerSelf()
    }

    public override func onCreate(want: Want, launchParam: LaunchParam): Unit {
        Hilog.info(1, "Cangjie", "MainAbility OnCreated.${want.abilityName}")
        match (launchParam.launchReason) {
            case LaunchReason.StartAbility => Hilog.info(1, "Cangjie", "START_ABILITY")
            case _ => ()
        }
    }

    public override func onWindowStageCreate(windowStage: WindowStage): Unit {
        Hilog.info(1, "Cangjie", "MainAbility onWindowStageCreate.")

        let windowClass = windowStage.getMainWindow()
        windowClass.setWindowLayoutFullScreen(true)

        let avoidAreaType = AvoidAreaType.TypeSystem
        let avoidArea = windowClass.getWindowAvoidArea(avoidAreaType)

        let topRectHeight = avoidArea.topRect.height
        Hilog.info(0, "onWindowStageCreate", "topRectHeight: ${topRectHeight}")

        // 先设置 AppStorage，再加载页面
        AppStorage.setOrCreate<Length>("topRectHeight", Float64(topRectHeight).px)

        windowStage.loadContent("EntryView")
    }
}
