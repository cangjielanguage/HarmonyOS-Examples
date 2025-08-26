/**
 * Created on 2025/8/26
 */
package ohos_app_cangjie_entry.interop.modules.calendar_manager

import std.collection.ArrayList

import ohos.ark_interop.*

import ohos_app_cangjie_entry.interop.*
import ohos_app_cangjie_entry.interop.framework.*

public class RecurrenceRule <: ArkTSClass & JSConvertible<RecurrenceRule> {
    public let recurrenceFrequency: ArkTSRequiredReadWriteProperty<RecurrenceFrequency>
    public let expire: ArkTSOptionalReadWriteProperty<Number>
    public let count: ArkTSOptionalReadWriteProperty<Number>
    public let interval: ArkTSOptionalReadWriteProperty<Number>
    public let excludedDates: ArkTSOptionalReadWriteProperty<ArrayList<Number>>
    public let daysOfWeek: ArkTSOptionalReadWriteProperty<ArrayList<Number>>
    public let daysOfMonth: ArkTSOptionalReadWriteProperty<ArrayList<Number>>
    public let daysOfYear: ArkTSOptionalReadWriteProperty<ArrayList<Number>>
    public let weeksOfMonth: ArkTSOptionalReadWriteProperty<ArrayList<Number>>
    public let weeksOfYear: ArkTSOptionalReadWriteProperty<ArrayList<Number>>
    public let monthsOfYear: ArkTSOptionalReadWriteProperty<ArrayList<Number>>

    public init(jsObj: JSObject) {
        super(jsObj)
        this.recurrenceFrequency = ArkTSRequiredReadWriteProperty<RecurrenceFrequency>(this.jsObj, ctx, "recurrenceFrequency")
        this.expire = ArkTSOptionalReadWriteProperty<Number>(this.jsObj, ctx, "expire")
        this.count = ArkTSOptionalReadWriteProperty<Number>(this.jsObj, ctx, "count")
        this.interval = ArkTSOptionalReadWriteProperty<Number>(this.jsObj, ctx, "interval")
        this.excludedDates = ArkTSOptionalReadWriteProperty<ArrayList<Number>>(this.jsObj, ctx, "excludedDates")
        this.daysOfWeek = ArkTSOptionalReadWriteProperty<ArrayList<Number>>(this.jsObj, ctx, "daysOfWeek")
        this.daysOfMonth = ArkTSOptionalReadWriteProperty<ArrayList<Number>>(this.jsObj, ctx, "daysOfMonth")
        this.daysOfYear = ArkTSOptionalReadWriteProperty<ArrayList<Number>>(this.jsObj, ctx, "daysOfYear")
        this.weeksOfMonth = ArkTSOptionalReadWriteProperty<ArrayList<Number>>(this.jsObj, ctx, "weeksOfMonth")
        this.weeksOfYear = ArkTSOptionalReadWriteProperty<ArrayList<Number>>(this.jsObj, ctx, "weeksOfYear")
        this.monthsOfYear = ArkTSOptionalReadWriteProperty<ArrayList<Number>>(this.jsObj, ctx, "monthsOfYear")
    }

    public init(recurrenceFrequency: RecurrenceFrequency,
        expire!: ?Number = None, count!: ?Number = None, interval!: ?Number = None,
        excludedDates!: ?ArrayList<Number> = None, daysOfWeek!: ?ArrayList<Number> = None,
        daysOfMonth!: ?ArrayList<Number> = None, daysOfYear!: ?ArrayList<Number> = None,
        weeksOfMonth!: ?ArrayList<Number> = None, weeksOfYear!: ?ArrayList<Number> = None,
        monthsOfYear!: ?ArrayList<Number> = None) {
        this(createJSObject(("recurrenceFrequency", recurrenceFrequency), ("expire", expire),
            ("count", count), ("interval", interval), ("excludedDates", excludedDates),
            ("daysOfWeek", daysOfWeek), ("daysOfMonth", daysOfMonth), ("daysOfYear", daysOfYear),
            ("weeksOfMonth", weeksOfMonth), ("weeksOfYear", weeksOfYear), ("monthsOfYear", monthsOfYear)))
    }

    public func toJSV(ctx: JSContext): JSValue {
        jsObj.toJSValue()
    }

    public static func fromJSV(value: ?JSValue): ?RecurrenceRule {
        let obj: JSObject = value?.asObject() ?? return None
        RecurrenceRule(obj)
    }
}