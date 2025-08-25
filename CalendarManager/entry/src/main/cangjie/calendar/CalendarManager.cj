/**
 * Created on 2025/8/25
 */
package ohos_app_cangjie_entry.calendar

import ohos.base.*
import ohos.ark_interop.*
import ohos.ability.AbilityContext

public class CalendarManager { // TODO: 区分calendarManager包和CalendarManager类
    private let jsObj: JSObject
    private let ctx: JSContext = ArkInteropHelper.getMainContext()

    private init(jsObj: JSObject) {
        this.jsObj = jsObj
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
    public static func getCalendarManager(): CalendarManager {
        let calendarMgrPackage: JSObject = ArkInteropHelper.getCalendarManagerPackage()
        let jsAbilityCtx: JSValue = ArkInteropHelper.getJSContext()
        let jsCalendarMgr: JSObject = calendarMgrPackage.callMethod("getCalendarManager", jsAbilityCtx).asObject()
        CalendarManager(jsCalendarMgr)
    }

    /**
     * In ArkTS:
     * getCalendar(callback: AsyncCallback<Calendar>): void
     * 获取默认Calendar对象，默认Calendar是日历存储首次运行时创建的，若创建Event时不关注其Calendar归属，则无须通过createCalendar()创建Calendar，直接使用默认Calendar，使用callback异步回调。
     * 需要权限：ohos.permission.READ_CALENDAR
     * 参数：
     * | 参数名   | 类型                    | 必填 | 说明                                 |
     * | :------- | :---------------------- | :--- | :----------------------------------- |
     * | callback | AsyncCallback<Calendar> | 是   | 回调函数，返回查询到的Calendar对象。 |
     */
    public func getCalendar(callback: BusinessCallback<Calendar>): Unit {
        let promise: JSPromise = jsObj.callMethod("getCalendar").asPromise()

        let onFulfilled: JSFunction = ctx.function { _: JSContext, callInfo: JSCallInfo =>
            callback(None, Calendar(callInfo[0].asObject()))
            ctx.undefined().toJSValue()
        }
        let onRejected: JSFunction = ctx.function { _: JSContext, _: JSCallInfo =>
            let err: BusinessException = BusinessException(-1, "Failed to getCalendar")
            callback(err, None)
            ctx.undefined().toJSValue()
        }

        promise.then(onFulfilled, onRejected: onRejected)
    }

    /**
     * In ArkTS:
     * createCalendar(calendarAccount: CalendarAccount, callback: AsyncCallback<Calendar>): void
     * 根据日历账户信息，创建一个Calendar对象，使用callback异步回调。
     * 需要权限：ohos.permission.WRITE_CALENDAR
     * 参数：
     * | 参数名          | 类型                    | 必填 | 说明                               |
     * | :-------------- | :---------------------- | :--- | :--------------------------------- |
     * | calendarAccount | CalendarAccount         | 是   | 日历账户信息。                     |
     * | callback        | AsyncCallback<Calendar> | 是   | 回调函数，返回创建的Calendar对象。 |
     */
    public func createCalendar(account: CalendarAccount, callback: BusinessCallback<Calendar>): Unit {
        let accountJSValue: JSValue = account.toJSV(ctx)
        let promise: JSPromise = jsObj.callMethod("createCalendar", accountJSValue).asPromise()

        let onFulfilled: JSFunction = ctx.function { _: JSContext, callInfo: JSCallInfo =>
            ctx.postJSTask { callback(None, Calendar(callInfo[0].asObject())) }
            ctx.undefined().toJSValue()
        }
        let onRejected: JSFunction = ctx.function { _: JSContext, _: JSCallInfo =>
            let err: BusinessException = BusinessException(-1, "Failed to createCalendar")
            ctx.postJSTask { callback(err, None) }
            ctx.undefined().toJSValue()
        }

        promise.then(onFulfilled, onRejected: onRejected)
    }
}