/**
 * Created on 2025/8/26
 */
package ohos_app_cangjie_entry.interop.modules.calendar_manager

import std.collection.ArrayList

import ohos.ark_interop.*

import ohos_app_cangjie_entry.interop.*
import ohos_app_cangjie_entry.interop.framework.*

public class Event <: ArkTSClass & JSConvertible<Event> {
    public let `type`: ArkTSRequiredReadableProperty<EventType>
    public let startTime: ArkTSRequiredReadableProperty<Number>
    public let endTime: ArkTSRequiredReadableProperty<Number>
    public let id: ArkTSOptionalReadWriteProperty<Number>
    public let title: ArkTSOptionalReadWriteProperty<String>
    public let location: ArkTSOptionalReadWriteProperty<Location>
    public let isAllDay: ArkTSOptionalReadWriteProperty<Bool>
    public let attendee: ArkTSOptionalReadWriteProperty<ArrayList<Attendee>>
    public let timeZone: ArkTSOptionalReadWriteProperty<String>
    public let reminderTime: ArkTSOptionalReadWriteProperty<ArrayList<Number>>
    public let recurrenceRule: ArkTSOptionalReadWriteProperty<RecurrenceRule>
    public let description: ArkTSOptionalReadWriteProperty<String>
    public let service: ArkTSOptionalReadWriteProperty<EventService>
    public let identifier: ArkTSOptionalReadWriteProperty<String>
    public let isLunar: ArkTSOptionalReadWriteProperty<Bool>

    public init(jsObj: JSObject) {
        super(jsObj)
        this.`type` = ArkTSRequiredReadableProperty<EventType>(this.jsObj, ctx, "type")
        this.startTime = ArkTSRequiredReadableProperty<Number>(this.jsObj, ctx, "startTime")
        this.endTime = ArkTSRequiredReadableProperty<Number>(this.jsObj, ctx, "endTime")
        this.id = ArkTSOptionalReadWriteProperty<Number>(this.jsObj, ctx, "id")
        this.title = ArkTSOptionalReadWriteProperty<String>(this.jsObj, ctx, "title")
        this.location = ArkTSOptionalReadWriteProperty<Location>(this.jsObj, ctx, "location")
        this.isAllDay = ArkTSOptionalReadWriteProperty<Bool>(this.jsObj, ctx, "isAllDay")
        this.attendee = ArkTSOptionalReadWriteProperty<ArrayList<Attendee>>(this.jsObj, ctx, "attendee")
        this.timeZone = ArkTSOptionalReadWriteProperty<String>(this.jsObj, ctx, "timeZone")
        this.reminderTime = ArkTSOptionalReadWriteProperty<ArrayList<Number>>(this.jsObj, ctx, "reminderTime")
        this.recurrenceRule = ArkTSOptionalReadWriteProperty<RecurrenceRule>(this.jsObj, ctx, "recurrenceRule")
        this.description = ArkTSOptionalReadWriteProperty<String>(this.jsObj, ctx, "description")
        this.service = ArkTSOptionalReadWriteProperty<EventService>(this.jsObj, ctx, "service")
        this.identifier = ArkTSOptionalReadWriteProperty<String>(this.jsObj, ctx, "identifier")
        this.isLunar = ArkTSOptionalReadWriteProperty<Bool>(this.jsObj, ctx, "isLunar")
    }

    public init(`type`: EventType, startTime: Number, endTime: Number,
        id!: ?Number = None, title!: ?String = None, location!: ?Location = None,
        isAllDay!: ?Bool = None, attendee!: ?ArrayList<Attendee> = None,
        timeZone!: ?String = None, reminderTime!: ?ArrayList<Number> = None,
        recurrenceRule!: ?RecurrenceRule = None, description!: ?String = None,
        service!: ?EventService = None, identifier!: ?String = None, isLunar!: ?Bool = None) {
        this(createJSObject(("type", `type`), ("startTime", startTime), ("endTime", endTime),
            ("id", id), ("title", title), ("location", location), ("isAllDay", isAllDay),
            ("attendee", attendee), ("timeZone", timeZone), ("reminderTime", reminderTime),
            ("recurrenceRule", recurrenceRule), ("description", description),
            ("service", service), ("identifier", identifier), ("isLunar", isLunar)))
    }

    public func toJSV(ctx: JSContext): JSValue {
        jsObj.toJSValue()
    }

    public static func fromJSV(value: ?JSValue): ?Event {
        let obj: JSObject = value?.asObject() ?? return None
        Event(obj)
    }
}