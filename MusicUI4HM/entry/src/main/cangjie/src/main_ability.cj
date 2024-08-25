package ohos_app_cangjie_entry

internal import ohos.base.AppLog
internal import ohos.ability.AbilityStage
internal import ohos.ability.LaunchReason
internal import cj_res_entry.app
internal import ohos_app_cangjie_entry.utils.*

class MainAbility <: Ability {
    public init() {
        super()
        registerSelf()
    }

    public override func onCreate(want: Want, launchParam: LaunchParam): Unit {
        AppLog.info("MainAbility OnCreated.${want.abilityName}")
        match (launchParam.launchReason) {
            case LaunchReason.START_ABILITY => AppLog.info("START_ABILITY")
            case _ => ()
        }
    }

    public override func onWindowStageCreate(windowStage: WindowStage): Unit {
        AppLog.info("MainAbility onWindowStageCreate.")
        let width: UInt32 = getDeviceWidth(windowStage) // 用于获取当前设备的宽度，单位非vp
        let deviceType: String = updateBreakPoint(width) // 用于判断设备属于什么类型，“xs”｜“sm”｜“md”｜“lg”
        AppStorage.setOrCreate<String>("deviceType", deviceType) // 设置全局变量，将获取到的设备类型存放进去
        windowStage.loadContent("MyView")
    }
}
