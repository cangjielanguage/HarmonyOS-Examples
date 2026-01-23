package ohos_app_cangjie_entry

import kit.ArkUI.WindowStage
import kit.PerformanceAnalysisKit.Hilog
import kit.AbilityKit.*
import ohos.window.AvoidAreaType
import ohos.base.*
import ohos.resource_manager.ResourceManager
import ohos.arkui.state_management.AppStorage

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

        var avoidAreaType = AvoidAreaType.TypeSystem
        var avoidArea = windowClass.getWindowAvoidArea(avoidAreaType)

        let topRectHeight = avoidArea.topRect.height
        Hilog.info(0, "onWindowStageCreate", "topRectHeight: ${topRectHeight}")
        AppStorage.setOrCreate<Length>('topRectHeight', LengthMetrics(Float64(topRectHeight), unit: LengthUnit.Px))

        avoidAreaType = AvoidAreaType.TypeNavigationIndicator
        avoidArea = windowClass.getWindowAvoidArea(avoidAreaType)

        let bottomRectHeight = avoidArea.bottomRect.height
        Hilog.info(0, "onWindowStageCreate", "bottomRectHeight: ${bottomRectHeight}")
        AppStorage.setOrCreate<Length>('bottomRectHeight', LengthMetrics(Float64(bottomRectHeight), unit: LengthUnit.Px))

        let resourceManager: Option<ResourceManager> = Some(this.context.resourceManager)
        AppStorage.setOrCreate<Option<ResourceManager>>('resMgr', resourceManager)

        windowStage.loadContent("EntryView")
    }
}
