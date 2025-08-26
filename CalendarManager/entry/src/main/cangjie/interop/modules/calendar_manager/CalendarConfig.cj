/**
 * Created on 2025/8/26
 */
package ohos_app_cangjie_entry.interop.modules.calendar_manager

import ohos.ark_interop.*

import ohos_app_cangjie_entry.interop.*
import ohos_app_cangjie_entry.interop.framework.*

public class CalendarConfig <: ArkTSClass & JSConvertible<CalendarConfig> {
    public let enableReminder: ArkTSOptionalReadWriteProperty<Bool>
    public let color: ArkTSOptionalReadWriteProperty<String>

    public init(jsObj: JSObject) {
        super(jsObj)
        this.enableReminder = ArkTSOptionalReadWriteProperty<Bool>(this.jsObj, ctx, "enableReminder")
        this.color = ArkTSOptionalReadWriteProperty<String>(this.jsObj, ctx, "color")
    }

    public init(enableReminder!: ?Bool = None, color!: ?String = None) {
        this(createJSObject(("enableReminder", enableReminder), ("color", color)))
    }

    public func toJSV(ctx: JSContext): JSValue {
        jsObj.toJSValue()
    }

    public static func fromJSV(value: ?JSValue): ?CalendarConfig {
        let obj: JSObject = value?.asObject() ?? return None
        CalendarConfig(obj)
    }
}