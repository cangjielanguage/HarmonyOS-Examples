/**
 * Created on 2025/8/26
 */
package ohos_app_cangjie_entry.interop.modules.calendar_manager

import ohos.ark_interop.*

import ohos_app_cangjie_entry.interop.*
import ohos_app_cangjie_entry.interop.framework.*

public class CalendarAccount <: ArkTSClass & JSConvertible<CalendarAccount> {
    public let name: ArkTSRequiredReadableProperty<String>
    public let `type`: ArkTSRequiredReadWriteProperty<CalendarType>
    public let displayName: ArkTSOptionalReadWriteProperty<String>

    public init(jsObj: JSObject) {
        super(jsObj)
        this.name = ArkTSRequiredReadableProperty<String>(this.jsObj, ctx, "name")
        this.`type` = ArkTSRequiredReadWriteProperty<CalendarType>(this.jsObj, ctx, "type")
        this.displayName = ArkTSOptionalReadWriteProperty<String>(this.jsObj, ctx, "displayName")
    }

    public init(name: String, `type`: CalendarType, displayName!: ?String = None) {
        this(createJSObject(("name", name), ("type", `type`), ("displayName", displayName)))
    }

    public func toJSV(ctx: JSContext): JSValue {
        jsObj.toJSValue()
    }

    public static func fromJSV(value: ?JSValue): ?CalendarAccount {
        let obj: JSObject = value?.asObject() ?? return None
        CalendarAccount(obj)
    }
}