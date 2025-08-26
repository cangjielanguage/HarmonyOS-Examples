/**
 * Created on 2025/8/26
 */
package ohos_app_cangjie_entry.interop.modules.calendar_manager

import ohos.ark_interop.*

import ohos_app_cangjie_entry.interop.*
import ohos_app_cangjie_entry.interop.framework.*

public class Location <: ArkTSClass & JSConvertible<Location> {
    public let location: ArkTSOptionalReadWriteProperty<String>
    public let longitude: ArkTSOptionalReadWriteProperty<Number>
    public let latitude: ArkTSOptionalReadWriteProperty<Number>

    public init(jsObj: JSObject) {
        super(jsObj)
        this.location = ArkTSOptionalReadWriteProperty<String>(this.jsObj, ctx, "location")
        this.longitude = ArkTSOptionalReadWriteProperty<Number>(this.jsObj, ctx, "longitude")
        this.latitude = ArkTSOptionalReadWriteProperty<Number>(this.jsObj, ctx, "latitude")
    }

    public init(location!: ?String = None, longitude!: ?Number = None, latitude!: ?Number = None) {
        this(createJSObject(("location", location), ("longitude", longitude), ("latitude", latitude)))
    }

    public func toJSV(ctx: JSContext): JSValue {
        jsObj.toJSValue()
    }

    public static func fromJSV(value: ?JSValue): ?Location {
        let obj: JSObject = value?.asObject() ?? return None
        Location(obj)
    }
}