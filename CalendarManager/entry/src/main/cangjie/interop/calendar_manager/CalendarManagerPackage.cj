/**
 * Created on 2025/8/25
 */
package ohos_app_cangjie_entry.interop.calendar_manager

import ohos.ark_interop.*

import ohos_app_cangjie_entry.interop.*

private let _ = AppInitializer.registerModule(CalendarManagerPackage())

public class CalendarManagerPackage <: IAppModule {
    private static let jsModule: JSObject = ArkInteropHelper.getMainContext().requireSystemNativeModule("calendarManager").asObject()

    public override func onInitialize(): Unit {
        let permissions: Array<String> = ["ohos.permission.READ_CALENDAR", "ohos.permission.WRITE_CALENDAR"]
        ArkInteropHelper.registerPermissions(permissions)
    }

    public override func toString(): String {
        "calendarManager"
    }

    /**
     * In ArkTS:
     * getCalendarManager(context: Context): CalendarManager
     * 根据上下文获取CalendarManager对象，用于管理日历。
     * 参数：
     * | 参数名  | 类型    | 必填 | 说明                                                     |
     * | :------ | :------ | :--- | :------------------------------------------------------- |
     * | context | Context | 是   | 应用上下文Context，Stage模型的应用Context定义见Context。 |
     * 返回值：
     * | 类型            | 说明                            |
     * | :-------------- | :------------------------------ |
     * | CalendarManager | 返回创建的CalendarManager对象。 |
     */
    public func getCalendarManager(): CalendarManager {
        let jsAbilityCtx: JSValue = ArkInteropHelper.getJSContext()
        let jsCalendarMgr: JSObject = jsModule.callMethod("getCalendarManager", jsAbilityCtx).asObject()
        CalendarManager(jsCalendarMgr)
    }
}
