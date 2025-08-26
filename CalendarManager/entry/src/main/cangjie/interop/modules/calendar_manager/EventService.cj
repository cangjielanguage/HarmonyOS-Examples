/**
 * Created on 2025/8/26
 */
package ohos_app_cangjie_entry.interop.modules.calendar_manager

import ohos.ark_interop.*

import ohos_app_cangjie_entry.interop.*
import ohos_app_cangjie_entry.interop.framework.*

public class EventService <: ArkTSClass & JSConvertible<EventService> {
    public let `type`: ArkTSRequiredReadWriteProperty<ServiceType>
    public let uri: ArkTSRequiredReadWriteProperty<String>
    public let description: ArkTSOptionalReadWriteProperty<String>

    public init(jsObj: JSObject) {
        super(jsObj)
        this.`type` = ArkTSRequiredReadWriteProperty<ServiceType>(this.jsObj, ctx, "type")
        this.uri = ArkTSRequiredReadWriteProperty<String>(this.jsObj, ctx, "uri")
        this.description = ArkTSOptionalReadWriteProperty<String>(this.jsObj, ctx, "description")
    }

    public init(`type`: ServiceType, uri: String, description!: ?String = None) {
        this(createJSObject(("type", `type`), ("uri", uri), ("description", description)))
    }

    public func toJSV(ctx: JSContext): JSValue {
        jsObj.toJSValue()
    }

    public static func fromJSV(value: ?JSValue): ?EventService {
        let obj: JSObject = value?.asObject() ?? return None
        EventService(obj)
    }
}