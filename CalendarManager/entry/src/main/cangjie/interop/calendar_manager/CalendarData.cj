/**
 * Created on 2025/8/15
 */
package ohos_app_cangjie_entry.interop.calendar_manager

import std.collection.ArrayList

import ohos.ark_interop.*

import ohos_app_cangjie_entry.interop.*

/**
 * In ArkTS:
 * | 名称       | 值           | 说明                 |
 * | :--------- | :----------- | :------------------- |
 * | LOCAL      | 'local'      | 本地账户。           |
 * | EMAIL      | 'email'      | 邮箱账户。           |
 * | BIRTHDAY   | 'birthday'   | 生日账户。           |
 * | CALDAV     | 'caldav'     | 支持CalDAV协议账户。 |
 * | SUBSCRIBED | 'subscribed' | 订阅账户。           |
 */
public enum CalendarType <: JSConvertible<CalendarType> {
    LOCAL | EMAIL | BIRTHDAY | CALDAV | SUBSCRIBED

    public func toJSV(ctx: JSContext): JSValue {
        let m: String = match (this) {
            case LOCAL => "local"
            case EMAIL => "email"
            case BIRTHDAY => "birthday"
            case CALDAV => "caldav"
            case SUBSCRIBED => "subscribed"
        }
        m.toJSV(ctx)
    }

    public static func fromJSV(value: ?JSValue): ?CalendarType {
        let m: String = String.fromJSV(value) ?? return None
        match (m) {
            case "local" => LOCAL
            case "email" => EMAIL
            case "birthday" => BIRTHDAY
            case "caldav" => CALDAV
            case "subscribed" => SUBSCRIBED
            case _ => throw InvalidCalendarTypeException(m)
        }
    }
}

/**
 * In ArkTS:
 * | 名称      | 值   | 说明                                                                                                                         |
 * | :-------- | :--- | :--------------------------------------------------------------------------------------------------------------------------- |
 * | NORMAL    | 0    | 普通日程，例如会议，闹钟等日常提醒的日程。                                                                                   |
 * | IMPORTANT | 1    | 重要日程，例如结婚纪念日等具有重要意义的日期，不推荐三方开发者使用，重要日程类型不支持一键服务跳转功能及无法自定义提醒时间。 |
 */
public enum EventType <: JSConvertible<EventType> {
    NORMAL | IMPORTANT

    public func toJSV(ctx: JSContext): JSValue {
        let m: Number = match (this) {
            case NORMAL => 0.0
            case IMPORTANT => 1.0
        }
        m.toJSV(ctx)
    }

    public static func fromJSV(value: ?JSValue): ?EventType {
        let m: Number = Number.fromJSV(value) ?? return None
        match (m) {
            case 0.0 => NORMAL
            case 1.0 => IMPORTANT
            case _ => throw InvalidEventTypeException(m)
        }
    }
}

/**
 * In ArkTS:
 * | 名称        | 值            | 说明         |
 * | :---------- | :------------ | :----------- |
 * | ORGANIZER   | 'organizer'   | 会议组织者。 |
 * | PARTICIPANT | 'participant' | 会议参与者。 |
 */
public enum AttendeeRole <: JSConvertible<AttendeeRole> {
    ORGANIZER | PARTICIPANT

    public func toJSV(ctx: JSContext): JSValue {
        let m: String = match (this) {
            case ORGANIZER => 'organizer'
            case PARTICIPANT => 'participant'
        }
        m.toJSV(ctx)
    }

    public static func fromJSV(value: ?JSValue): ?AttendeeRole {
        let m: String = String.fromJSV(value) ?? return None
        match (m) {
            case 'organizer' => ORGANIZER
            case 'participant' => PARTICIPANT
            case _ => throw InvalidAttendeeRoleException(m)
        }
    }
}

/**
 * In ArkTS:
 * | 名称    | 值   | 说明       |
 * | :------ | :--- | :--------- |
 * | YEARLY  | 0    | 每年重复。 |
 * | MONTHLY | 1    | 每月重复。 |
 * | WEEKLY  | 2    | 每周重复。 |
 * | DAILY   | 3    | 每天重复。 |
 */
public enum RecurrenceFrequency <: JSConvertible<RecurrenceFrequency> {
    YEARLY | MONTHLY | WEEKLY | DAILY

    public func toJSV(ctx: JSContext): JSValue {
        let m: Number = match (this) {
            case YEARLY => 0.0
            case MONTHLY => 1.0
            case WEEKLY => 2.0
            case DAILY => 3.0
        }
        m.toJSV(ctx)
    }

    public static func fromJSV(value: ?JSValue): ?RecurrenceFrequency {
        let m: Number = Number.fromJSV(value) ?? return None
        match (m) {
            case 0.0 => YEARLY
            case 1.0 => MONTHLY
            case 2.0 => WEEKLY
            case 3.0 => DAILY
            case _ => throw InvalidRecurrenceFrequencyException(m)
        }
    }
}

/**
 * In ArkTS:
 * | 名称            | 值               | 说明         |
 * | :-------------- | :--------------- | :----------- |
 * | MEETING         | 'Meeting'        | 一键入会。   |
 * | WATCHING        | 'Watching'       | 一键追剧。   |
 * | REPAYMENT       | 'Repayment'      | 一键还款。   |
 * | LIVE            | 'Live'           | 一键直播。   |
 * | SHOPPING        | 'Shopping'       | 一键购物。   |
 * | TRIP            | 'Trip'           | 一键查看。   |
 * | CLASS           | 'Class'          | 一键上课。   |
 * | SPORTS_EVENTS   | 'SportsEvents'   | 一键看赛事。 |
 * | SPORTS_EXERCISE | 'SportsExercise' | 一键运动。   |
 */
public enum ServiceType <: JSConvertible<ServiceType> {
    MEETING | WATCHING | REPAYMENT | LIVE | SHOPPING | TRIP | CLASS | SPORTS_EVENTS | SPORTS_EXERCISE

    public func toJSV(ctx: JSContext): JSValue {
        let m: String = match (this) {
            case MEETING => 'Meeting'
            case WATCHING => 'Watching'
            case REPAYMENT => 'Repayment'
            case LIVE => 'Live'
            case SHOPPING => 'Shopping'
            case TRIP => 'Trip'
            case CLASS => 'Class'
            case SPORTS_EVENTS => 'SportsEvents'
            case SPORTS_EXERCISE => 'SportsExercise'
        }
        m.toJSV(ctx)
    }

    public static func fromJSV(value: ?JSValue): ?ServiceType {
        let m: String = String.fromJSV(value) ?? return None
        match (m) {
            case 'Meeting' => MEETING
            case 'Watching' => WATCHING
            case 'Repayment' => REPAYMENT
            case 'Live' => LIVE
            case 'Shopping' => SHOPPING
            case 'Trip' => TRIP
            case 'Class' => CLASS
            case 'SportsEvents' => SPORTS_EVENTS
            case 'SportsExercise' => SPORTS_EXERCISE
            case _ => throw InvalidServiceTypeException(m)
        }
    }
}

// ------------------------------

/**
 * In ArkTS:
 * | 名称        | 类型         | 只读 | 可选 | 说明                                                                                 |
 * | :---------- | :----------- | :--- | :--- | :----------------------------------------------------------------------------------- |
 * | name        | string       | 是   | 否   | 账户名称（面向开发者），长度限制为0~5000字符。                                       |
 * | type        | CalendarType | 否   | 否   | 账户类型。                                                                           |
 * | displayName | string       | 否   | 是   | 账户显示在日历应用上的名称（面向用户）。不填时，默认为空字符串，长度限制为0~64字符。 |
 */
public struct CalendarAccount <: JSConvertible<CalendarAccount> {
    public CalendarAccount(
        public let name: String,
        public var `type`: CalendarType,
        public var displayName!: ?String = None
    ) {}

    public func toJSV(ctx: JSContext): JSValue {
        let obj: JSObject = ctx.object()
        obj.setProperty("name", name.toJSV(ctx))
        obj.setProperty("type", `type`.toJSV(ctx))
        displayName.ifLet { v => obj.setProperty("displayName", v.toJSV(ctx)) }
        obj.toJSValue()
    }

    public static func fromJSV(value: ?JSValue): ?CalendarAccount {
        let obj: JSObject = value?.asObject() ?? return None
        let name: String = String.fromJSV(obj.tryGetProperty("name")) ?? throw ParamRequiredException("name")
        let `type`: CalendarType = CalendarType.fromJSV(obj.tryGetProperty("type")) ?? throw ParamRequiredException("type")
        var account: CalendarAccount = CalendarAccount(name, `type`)
        account.displayName = String.fromJSV(obj.tryGetProperty("displayName"))
        account
    }
}

/**
 * In ArkTS:
 * | 名称           | 类型             | 只读 | 可选 | 说明                                                                                                                                                                               |
 * | :------------- | :--------------- | :--- | :--- | :--------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
 * | enableReminder | boolean          | 否   | 是   | 是否打开Calendar下所有Event提醒能力。当取值为true时，该Calendar下所有Event具备提醒能力；当取值为false时，不具备提醒能力，默认具备提醒能力。                                        |
 * | color          | string           | 否   | 是   | 设置Calendar颜色。值为number时取值范围为0x000000至0xFFFFFF或0x00000000至0xFFFFFFFF，值为string时长度为7或9，如'#FFFFFF'，'#FFFFFFFFF'。不填时或输入错误数据时，默认值为'#0A59F7'。 |
 */
public struct CalendarConfig <: JSConvertible<CalendarConfig> {
    public CalendarConfig(
        public var enableReminder!: ?Bool = None,
        public var color!: ?String = None
    ){}

    public func toJSV(ctx: JSContext): JSValue {
        let obj: JSObject = ctx.object()
        enableReminder.ifLet { v => obj.setProperty("enableReminder", v.toJSV(ctx)) }
        color.ifLet { v => obj.setProperty("color", v.toJSV(ctx)) }
        obj.toJSValue()
    }

    public static func fromJSV(value: ?JSValue): ?CalendarConfig {
        let obj: JSObject = value?.asObject() ?? return None
        var config: CalendarConfig = CalendarConfig()
        config.enableReminder = Bool.fromJSV(obj.tryGetProperty("enableReminder"))
        config.color = String.fromJSV(obj.tryGetProperty("color"))
        config
    }
}

/**
 * In ArkTS:
 * | 名称      | 类型   | 只读 | 可选 | 说明                                                     |
 * | :-------- | :----- | :--- | :--- | :------------------------------------------------------- |
 * | location  | string | 否   | 是   | 地点位置。长度限制为0~5000字符，不填时，默认为空字符串。 |
 * | longitude | number | 否   | 是   | 地点经度。取值范围[-180, 180]，默认为0。                 |
 * | latitude  | number | 否   | 是   | 地点纬度。取值范围[-90, 90]，默认为0。                   |
 */
public struct Location <: JSConvertible<Location> {
    public Location(
        public var location!: ?String = None,
        public var longitude!: ?Number = None,
        public var latitude!: ?Number = None
    ) {}

    public func toJSV(ctx: JSContext): JSValue {
        let obj: JSObject = ctx.object()
        location.ifLet { v => obj.setProperty("location", v.toJSV(ctx)) }
        longitude.ifLet { v => obj.setProperty("longitude", v.toJSV(ctx)) }
        latitude.ifLet { v => obj.setProperty("latitude", v.toJSV(ctx)) }
        obj.toJSValue()
    }

    public static func fromJSV(value: ?JSValue): ?Location {
        let obj: JSObject = value?.asObject() ?? return None
        var loc: Location = Location()
        loc.location = String.fromJSV(obj.tryGetProperty("location"))
        loc.longitude = Number.fromJSV(obj.tryGetProperty("longitude"))
        loc.latitude = Number.fromJSV(obj.tryGetProperty("latitude"))
        loc
    }
}

/**
 * In ArkTS:
 * | 名称               | 类型         | 只读 | 可选 | 说明                                         |
 * | :----------------- | :----------- | :--- | :--- | :------------------------------------------- |
 * | name               | string       | 否   | 否   | 会议日程参与者的姓名。长度限制为0~5000字符。 |
 * | email              | string       | 否   | 否   | 会议日程参与者的邮箱。长度限制为0~5000字符。 |
 * | role<sup>12+</sup> | AttendeeRole | 否   | 是   | 会议日程参与者的角色。                       |
 */
public struct Attendee <: JSConvertible<Attendee> {
    public Attendee(
        public var name: String,
        public var email: String,
        public var role!: ?AttendeeRole = None
    ) {}

    public func toJSV(ctx: JSContext): JSValue {
        let obj: JSObject = ctx.object()
        obj.setProperty("name", name.toJSV(ctx))
        obj.setProperty("email", email.toJSV(ctx))
        role.ifLet { v => obj.setProperty("role", v.toJSV(ctx)) }
        obj.toJSValue()
    }

    public static func fromJSV(value: ?JSValue): ?Attendee {
        let obj: JSObject = value?.asObject() ?? return None
        let name: String = String.fromJSV(obj.tryGetProperty("name")) ?? throw ParamRequiredException("name")
        let email: String = String.fromJSV(obj.tryGetProperty("email")) ?? throw ParamRequiredException("email")
        var attendee: Attendee = Attendee(name, email)
        attendee.role = AttendeeRole.fromJSV(obj.tryGetProperty("role"))
        attendee
    }
}

/**
 * In ArkTS:
 * | 名称                        | 类型                | 只读 | 可选 | 说明                                                                                                                                                                                                                                                                                                                                                                                                                                                                 |
 * | :-------------------------- | :------------------ | :--- | :--- | :------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
 * | recurrenceFrequency         | RecurrenceFrequency | 否   | 否   | 日程重复规则类型。                                                                                                                                                                                                                                                                                                                                                                                                                                                   |
 * | expire                      | number              | 否   | 是   | 重复周期截止日。格式为13位时间戳，不填时则日程无截止日期。                                                                                                                                                                                                                                                                                                                                                                                                           |
 * | count<sup>12+</sup>         | number              | 否   | 是   | 重复日程的重复次数，取值为非负整数，不填时默认为0，表示不会限定重复次数，会一直重复，取值为负时，效果等同于取值为0。当count与expire同时存在时以count为准。                                                                                                                                                                                                                                                                                                           |
 * | interval<sup>12+</sup>      | number              | 否   | 是   | 重复日程的重复间隔，取值为非负整数，不填时默认为0，表示日程按照重复规则一直重复，没有间隔。取值为负时，效果等同于取值为0。当interval与expire同时存在时以expire为准。<br>此属性与recurrenceFrequency重复规则相关，不同的重复规则下，表示的重复间隔不同，以interval取2为例，分为以下几种情况：<br>每天重复时：表示日程每隔两天重复一次。<br>每周重复时：表示日程每隔两周重复一次。<br>每月重复时：表示日程每隔两月重复一次。<br>每年重复时：表示日程每隔两年重复一次。 |
 * | excludedDates<sup>12+</sup> | number[]            | 否   | 是   | 重复日程的排除日期，参数取值为时间戳格式，不填时，默认为空，表示没有排除的日期，0或负数为无效值，与空值效果相同。                                                                                                                                                                                                                                                                                                                                                    |
 * | daysOfWeek<sup>12+</sup>    | number[]            | 否   | 是   | 按照一周第几天重复。不填时，默认为空，表示没有一周第几天重复的规则。范围为1到7，对应周一到周日，其他值为无效值，与空值效果相同。                                                                                                                                                                                                                                                                                                                                     |
 * | daysOfMonth<sup>12+</sup>   | number[]            | 否   | 是   | 按照一个月第几天重复。不填时，默认为空，表示没有一个月第几天重复的规则。范围为1到31，1到31对应1到31号，其他值为无效值，与空值效果相同。若当月没有29号、30号或31号，则29、30、31也为无效值。                                                                                                                                                                                                                                                                          |
 * | daysOfYear<sup>12+</sup>    | number[]            | 否   | 是   | 按照一年第几天重复。不填时，默认为空，表示没有一年第几天重复的规则。范围为1到366，1到366表示一年的1到366天，其他值为无效值，与空值效果相同。若当年没有366天，366也为无效值。                                                                                                                                                                                                                                                                                         |
 * | weeksOfMonth<sup>12+</sup>  | number[]            | 否   | 是   | 按照一个月第几周重复。不填时，默认为空，表示没有一个月第几周重复的规则。范围为1到5，1到5为每月的第1到第5周，其他值为无效值，与空值效果相同。若当月没有第五周，5也为无效值。                                                                                                                                                                                                                                                                                          |
 * | weeksOfYear<sup>12+</sup>   | number[]            | 否   | 是   | 按照一年中第几周重复。不填时，默认为空，表示没有一年第几周重复的规则。范围为1到53，1到53为每年的第1到第53周，其他值为无效值，与空值效果相同。                                                                                                                                                                                                                                                                                                                        |
 * | monthsOfYear<sup>12+</sup>  | number[]            | 否   | 是   | 按照一年中第几个月重复。不填时，默认为空，表示没有一年第几个月重复的规则。范围为1到12，1到12为每年的1到12月，其他值为无效值，与空值效果相同。                                                                                                                                                                                                                                                                                                                        |
 */
public struct RecurrenceRule <: JSConvertible<RecurrenceRule> {
    public RecurrenceRule(
        public var recurrenceFrequency: RecurrenceFrequency,
        public var expire!: ?Number = None,
        public var count!: ?Number = None,
        public var interval!: ?Number = None,
        public var excludedDates!: ?ArrayList<Number> = None,
        public var daysOfWeek!: ?ArrayList<Number> = None,
        public var daysOfMonth!: ?ArrayList<Number> = None,
        public var daysOfYear!: ?ArrayList<Number> = None,
        public var weeksOfMonth!: ?ArrayList<Number> = None,
        public var weeksOfYear!: ?ArrayList<Number> = None,
        public var monthsOfYear!: ?ArrayList<Number> = None
    ) {}

    public func toJSV(ctx: JSContext): JSValue {
        let obj: JSObject = ctx.object()
        obj.setProperty("recurrenceFrequency", recurrenceFrequency.toJSV(ctx))
        expire.ifLet { v => obj.setProperty("expire", v.toJSV(ctx)) }
        count.ifLet { v => obj.setProperty("count", v.toJSV(ctx)) }
        interval.ifLet { v => obj.setProperty("interval", v.toJSV(ctx)) }
        excludedDates.ifLet { v => obj.setProperty("excludedDates", v.toJSV(ctx)) }
        daysOfWeek.ifLet { v => obj.setProperty("daysOfWeek", v.toJSV(ctx)) }
        daysOfMonth.ifLet { v => obj.setProperty("daysOfMonth", v.toJSV(ctx)) }
        daysOfYear.ifLet { v => obj.setProperty("daysOfYear", v.toJSV(ctx)) }
        weeksOfMonth.ifLet { v => obj.setProperty("weeksOfMonth", v.toJSV(ctx)) }
        weeksOfYear.ifLet { v => obj.setProperty("weeksOfYear", v.toJSV(ctx)) }
        monthsOfYear.ifLet { v => obj.setProperty("monthsOfYear", v.toJSV(ctx)) }
        obj.toJSValue()
    }

    public static func fromJSV(value: ?JSValue): ?RecurrenceRule {
        let obj: JSObject = value?.asObject() ?? return None
        let rf: RecurrenceFrequency = RecurrenceFrequency.fromJSV(obj.tryGetProperty("recurrenceFrequency")) ?? throw ParamRequiredException("recurrenceFrequency")
        var rule: RecurrenceRule = RecurrenceRule(rf)
        rule.expire = Number.fromJSV(obj.tryGetProperty("expire"))
        rule.count = Number.fromJSV(obj.tryGetProperty("count"))
        rule.interval = Number.fromJSV(obj.tryGetProperty("interval"))
        rule.excludedDates = ArrayList<Number>.fromJSV(obj.tryGetProperty("excludedDates"))
        rule.daysOfWeek = ArrayList<Number>.fromJSV(obj.tryGetProperty("daysOfWeek"))
        rule.daysOfMonth = ArrayList<Number>.fromJSV(obj.tryGetProperty("daysOfMonth"))
        rule.daysOfYear = ArrayList<Number>.fromJSV(obj.tryGetProperty("daysOfYear"))
        rule.weeksOfMonth = ArrayList<Number>.fromJSV(obj.tryGetProperty("weeksOfMonth"))
        rule.weeksOfYear = ArrayList<Number>.fromJSV(obj.tryGetProperty("weeksOfYear"))
        rule.monthsOfYear = ArrayList<Number>.fromJSV(obj.tryGetProperty("monthsOfYear"))
        rule
    }
}

/**
 * In ArkTS:
 * | 名称        | 类型        | 只读 | 可选 | 说明                                                                              |
 * | :---------- | :---------- | :--- | :--- | :-------------------------------------------------------------------------------- |
 * | type        | ServiceType | 否   | 否   | 服务类型。                                                                        |
 * | uri         | string      | 否   | 否   | 服务的uri，格式为DeepLink类型。可以跳转到三方应用相应界面。长度限制为0~5000字符。 |
 * | description | string      | 否   | 是   | 服务辅助描述。长度限制为0~5000字符，不填时，默认为空字符串。                      |
 */
public struct EventService <: JSConvertible<EventService> {
    public EventService(
        public var `type`: ServiceType,
        public var uri: String,
        public var description!: ?String = None
    ) {}

    public func toJSV(ctx: JSContext): JSValue {
        let obj: JSObject = ctx.object()
        obj.setProperty("type", `type`.toJSV(ctx))
        obj.setProperty("uri", uri.toJSV(ctx))
        description.ifLet { v => obj.setProperty("description", v.toJSV(ctx)) }
        obj.toJSValue()
    }

    public static func fromJSV(value: ?JSValue): ?EventService {
        let obj: JSObject = value?.asObject() ?? return None
        let `type`: ServiceType = ServiceType.fromJSV(obj.tryGetProperty("type")) ?? throw ParamRequiredException("type")
        let uri: String = String.fromJSV(obj.tryGetProperty("uri")) ?? throw ParamRequiredException("uri")
        var es: EventService = EventService(`type`, uri)
        es.description = String.fromJSV(obj.tryGetProperty("description"))
        es
    }
}

/**
 * In ArkTS:
 * | 名称                     | 类型           | 只读 | 可选 | 说明                                                                                                                                                                         |
 * | :----------------------- | :------------- | :--- | :--- | :--------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
 * | id                       | number         | 否   | 是   | 日程id。当调用`addEvent()`、`addEvents()`创建日程时，不填写此参数；当调用`deleteEvent()`、`deleteEvents()`删除日程时，日程id数组，日程id需为正整数，传入其他非法入参会报错。 |
 * | type                     | EventType      | 否   | 否   | 日程类型。                                                                                                                                                                   |
 * | title                    | string         | 否   | 是   | 日程标题。长度限制为0~5000字符，不填时，默认为空字符串。                                                                                                                     |
 * | location                 | Location       | 否   | 是   | 日程地点。不填时，默认为null。                                                                                                                                               |
 * | startTime                | number         | 否   | 否   | 日程开始时间，需要13位时间戳。                                                                                                                                               |
 * | endTime                  | number         | 否   | 否   | 日程结束时间，需要13位时间戳。                                                                                                                                               |
 * | isAllDay                 | boolean        | 否   | 是   | 是否为全天日程。当取值为true时，说明为全天日程；当取值为false时，说明不是全天日程，默认为非全天日程。                                                                        |
 * | attendee                 | Attendee[]     | 否   | 是   | 会议日程参与者。不填时，默认为null。                                                                                                                                         |
 * | timeZone                 | string         | 否   | 是   | 日程时区。长度限制为0~5000字符，不填或异常值时，默认为当前所在时区，当需要创建与当前不一样的时区时，可填入对应的时区。可通过`systemDateTime.getTimezone()`获取当前系统时区。 |
 * | reminderTime             | number[]       | 否   | 是   | 日程提醒时间，单位为分钟。填写x分钟，即距开始时间提前x分钟提醒，不填时，默认为不提醒。为负值时表示延期多长时间提醒。                                                         |
 * | recurrenceRule           | RecurrenceRule | 否   | 是   | 日程重复规则。不填时，默认为不重复。                                                                                                                                         |
 * | description              | string         | 否   | 是   | 日程描述。长度限制为0~5000字符，不填时，默认为空字符串。                                                                                                                     |
 * | service                  | EventService   | 否   | 是   | 日程服务。不填时，默认没有一键服务。                                                                                                                                         |
 * | identifier<sup>12+</sup> | string         | 否   | 是   | 写入方可指定日程唯一标识。长度限制为0~5000字符，不填时，默认为null。                                                                                                         |
 * | isLunar<sup>12+</sup>    | boolean        | 否   | 是   | 是否为农历日程。当取值为true时，说明为农历日程；当取值为false时，说明不是农历日程，默认为非农历日程。                                                                        |
 */
public struct Event <: JSConvertible<Event> {
    public Event(
        public var `type`: EventType,
        public var startTime: Number,
        public var endTime: Number,
        public var id!: ?Number = None,
        public var title!: ?String = None,
        public var location!: ?Location = None,
        public var isAllDay!: ?Bool = None,
        public var attendee!: ?ArrayList<Attendee> = None,
        public var timeZone!: ?String = None,
        public var reminderTime!: ?ArrayList<Number> = None,
        public var recurrenceRule!: ?RecurrenceRule = None,
        public var description!: ?String = None,
        public var service!: ?EventService = None,
        public var identifier!: ?String = None,
        public var isLunar!: ?Bool = None
    ) {}

    public func toJSV(ctx: JSContext): JSValue {
        let obj: JSObject = ctx.object()
        obj.setProperty("type", `type`.toJSV(ctx))
        obj.setProperty("startTime", startTime.toJSV(ctx))
        obj.setProperty("endTime", endTime.toJSV(ctx))
        id.ifLet { v => obj.setProperty("id", v.toJSV(ctx)) }
        title.ifLet { v => obj.setProperty("title", v.toJSV(ctx)) }
        location.ifLet { v => obj.setProperty("location", v.toJSV(ctx)) }
        isAllDay.ifLet { v => obj.setProperty("isAllDay", v.toJSV(ctx)) }
        attendee.ifLet { v => obj.setProperty("attendee", v.toJSV(ctx)) }
        timeZone.ifLet { v => obj.setProperty("timeZone", v.toJSV(ctx)) }
        reminderTime.ifLet { v => obj.setProperty("reminderTime", v.toJSV(ctx)) }
        recurrenceRule.ifLet { v => obj.setProperty("recurrenceRule", v.toJSV(ctx)) }
        description.ifLet { v => obj.setProperty("description", v.toJSV(ctx)) }
        service.ifLet { v => obj.setProperty("service", v.toJSV(ctx)) }
        identifier.ifLet { v => obj.setProperty("identifier", v.toJSV(ctx)) }
        isLunar.ifLet { v => obj.setProperty("isLunar", v.toJSV(ctx)) }
        obj.toJSValue()
    }
    
    public static func fromJSV(value: ?JSValue): ?Event {
        let obj: JSObject = value?.asObject() ?? return None
        let `type`: EventType = EventType.fromJSV(obj.tryGetProperty("type")) ?? throw ParamRequiredException("type")
        let startTime: Number = Number.fromJSV(obj.tryGetProperty("startTime")) ?? throw ParamRequiredException("startTime")
        let endTime: Number = Number.fromJSV(obj.tryGetProperty("endTime")) ?? throw ParamRequiredException("endTime")
        var event: Event = Event(`type`, startTime, endTime)
        event.id = Number.fromJSV(obj.tryGetProperty("id"))
        event.title = String.fromJSV(obj.tryGetProperty("title"))
        event.location = Location.fromJSV(obj.tryGetProperty("location"))
        event.isAllDay = Bool.fromJSV(obj.tryGetProperty("isAllDay"))
        event.attendee = ArrayList<Attendee>.fromJSV(obj.tryGetProperty("attendee"))
        event.timeZone = String.fromJSV(obj.tryGetProperty("timeZone"))
        event.reminderTime = ArrayList<Number>.fromJSV(obj.tryGetProperty("reminderTime"))
        event.recurrenceRule = RecurrenceRule.fromJSV(obj.tryGetProperty("recurrenceRule"))
        event.description = String.fromJSV(obj.tryGetProperty("description"))
        event.service = EventService.fromJSV(obj.tryGetProperty("service"))
        event.identifier = String.fromJSV(obj.tryGetProperty("identifier"))
        event.isLunar = Bool.fromJSV(obj.tryGetProperty("isLunar"))
        event
    }
}
