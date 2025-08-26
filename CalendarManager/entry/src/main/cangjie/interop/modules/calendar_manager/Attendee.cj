/**
 * Created on 2025/8/26
 */
package ohos_app_cangjie_entry.interop.modules.calendar_manager

import ohos.ark_interop.*

import ohos_app_cangjie_entry.interop.*
import ohos_app_cangjie_entry.interop.framework.*

public class Attendee <: ArkTSClass & JSConvertible<Attendee> {
    public let name: ArkTSRequiredReadWriteProperty<String>
    public let email: ArkTSRequiredReadWriteProperty<String>
    public let role: ArkTSOptionalReadWriteProperty<AttendeeRole>

    public init(jsObj: JSObject) {
        super(jsObj)
        this.name = ArkTSRequiredReadWriteProperty<String>(this.jsObj, ctx, "name")
        this.email = ArkTSRequiredReadWriteProperty<String>(this.jsObj, ctx, "email")
        this.role = ArkTSOptionalReadWriteProperty<AttendeeRole>(this.jsObj, ctx, "role")
    }

    public init(name: String, email: String, role!: ?AttendeeRole = None) {
        this(createJSObject(("name", name), ("email", email), ("role", role)))
    }

    public func toJSV(ctx: JSContext): JSValue {
        this.jsObj.toJSValue()
    }

    public static func fromJSV(value: ?JSValue): ?Attendee {
        let obj: JSObject = value?.asObject() ?? return None
        Attendee(obj)
    }
}