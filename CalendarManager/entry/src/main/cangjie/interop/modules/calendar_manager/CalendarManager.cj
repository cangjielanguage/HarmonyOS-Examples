/**
 * Created on 2025/8/25
 */
package ohos_app_cangjie_entry.interop.modules.calendar_manager

import ohos.base.*
import ohos.ark_interop.*
import ohos.ability.AbilityContext

import ohos_app_cangjie_entry.interop.*
import ohos_app_cangjie_entry.interop.framework.*

public class CalendarManager <: ArkTSClass & JSConvertible<CalendarManager> {
    public let getCalendar: ArkTSAsyncMethod<Calendar>
    public let createCalendar: ArkTSAsyncMethod<Calendar>

    public init(jsObj: JSObject) {
        super(jsObj)
        this.getCalendar = ArkTSAsyncMethod<Calendar>(this.jsObj, ctx, "getCalendar")
        this.createCalendar = ArkTSAsyncMethod<Calendar>(this.jsObj, ctx, "createCalendar")
    }

    public func toJSV(ctx: JSContext): JSValue {
        this.jsObj.toJSValue()
    }

    public static func fromJSV(value: ?JSValue): ?CalendarManager {
        let obj: JSObject = value?.asObject() ?? return None
        CalendarManager(obj)
    }
}