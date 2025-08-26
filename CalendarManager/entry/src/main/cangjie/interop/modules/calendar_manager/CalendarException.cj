/**
 * Created on 2025/8/15
 */
package ohos_app_cangjie_entry.interop.modules.calendar_manager

import ohos_app_cangjie_entry.interop.*

public class InvalidCalendarTypeException <: InteropException {
    public init(v: String) {
        super('''
            Invalid CalendarType value.\n
            Expected: 'local' | 'email' | 'birthday' | 'caldav' | 'subscribed'\n
            Found: ${v}''')
    }
}

public class InvalidEventTypeException <: InteropException {
    public init(v: Number) {
        super('''
            Invalid EventType value.\n
            Expected: 0.0 | 1.0\n
            Found: ${v}''')
    }
}

public class InvalidAttendeeRoleException <: InteropException {
    public init(v: String) {
        super('''
            Invalid AttendeeRole value.\n
            Expected: 'organizer' | 'participant'\n
            Found: ${v}''')
    }
}

public class InvalidRecurrenceFrequencyException <: InteropException {
    public init(v: Number) {
        super('''
            Invalid RecurrenceFrequency value.\n
            Expected: 0.0 | 1.0 | 2.0 | 3.0\n
            Found: ${v}''')
    }
}

public class InvalidServiceTypeException <: InteropException {
    public init(v: String) {
        super('''
            Invalid ServiceType value.\n
            Expected: 'Meeting' | 'Watching' | 'Repayment' | 'Live' | 'Shopping' | 'Trip' | 'Class' | 'SportsEvents' | 'SportsExercise'\n
            Found: ${v}''')
    }
}

public class ParamRequiredException <: InteropException {
    public init(mess: String) {
        super("Required parameter ${mess} is missing.")
    }
}