/**
 * Created on 2025/8/23
 */
package ohos_app_cangjie_entry.interop.modules.calendar_manager

import std.collection.ArrayList

import ohos.base.*
import ohos.ark_interop.*

import ohos_app_cangjie_entry.interop.*
import ohos_app_cangjie_entry.interop.framework.*

public class Calendar <: ArkTSClass & JSConvertible<Calendar>{
    public let id: ArkTSOptionalReadableProperty<Number>

    public let addEvent: ArkTSAsyncMethod<Number>
    public let deleteEvent: ArkTSAsyncMethod<Unit>
    public let getEvents: ArkTSAsyncMethod<ArrayList<Event>>

    public init(jsObj: JSObject) {
        super(jsObj)
        this.id = ArkTSOptionalReadableProperty<Number>(this.jsObj, ctx, "id")
        this.addEvent = ArkTSAsyncMethod<Number>(this.jsObj, ctx, "addEvent")
        this.deleteEvent = ArkTSAsyncMethod<Unit>(this.jsObj, ctx, "deleteEvent")
        this.getEvents = ArkTSAsyncMethod<ArrayList<Event>>(this.jsObj, ctx, "getEvents")
    }

    public func toJSV(ctx: JSContext): JSValue {
        this.jsObj.toJSValue()
    }

    public static func fromJSV(value: ?JSValue): ?Calendar {
        let obj: JSObject = value?.asObject() ?? return None
        Calendar(obj)
    }
}