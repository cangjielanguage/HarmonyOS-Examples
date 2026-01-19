package ohos_app_cangjie_entry


import ohos.window.Window
import kit.ArkUI.WindowStage
import kit.AbilityKit.Want
import kit.AbilityKit.UIAbility
import kit.AbilityKit.LaunchParam
import kit.AbilityKit.LaunchReason
import kit.AbilityKit.{UIAbilityContext, Want}
import kit.PerformanceAnalysisKit.Hilog

class MainAbility <: UIAbility {
    static var abilityContext: Option<UIAbilityContext> = None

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
        abilityContext = this.context

        let isLayoutFullScreen = true
        let windowClass: Window = windowStage.getMainWindow()
        let promise = windowClass.setWindowLayoutFullScreen(isLayoutFullScreen)

        Hilog.info(1, "Cangjie", "MainAbility onWindowStageCreate.")
        windowStage.loadContent("EntryView")
    }
}
