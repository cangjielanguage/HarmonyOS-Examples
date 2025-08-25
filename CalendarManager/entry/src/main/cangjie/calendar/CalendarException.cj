/**
 * Created on 2025/8/15
 */
package ohos_app_cangjie_entry.calendar

public class InvalidCalendarTypeException <: Exception {
    public init(v: String) {
        super('''
            Invalid CalendarType value.\n
            Expected: 'local' | 'email' | 'birthday' | 'caldav' | 'subscribed'\n
            Found: ${v}''')
    }
}

public class InvalidEventTypeException <: Exception {
    public init(v: Number) {
        super('''
            Invalid EventType value.\n
            Expected: 0.0 | 1.0\n
            Found: ${v}''')
    }
}

public class InvalidAttendeeRoleException <: Exception {
    public init(v: String) {
        super('''
            Invalid AttendeeRole value.\n
            Expected: 'organizer' | 'participant'\n
            Found: ${v}''')
    }
}

public class InvalidRecurrenceFrequencyException <: Exception {
    public init(v: Number) {
        super('''
            Invalid RecurrenceFrequency value.\n
            Expected: 0.0 | 1.0 | 2.0 | 3.0\n
            Found: ${v}''')
    }
}

public class InvalidServiceTypeException <: Exception {
    public init(v: String) {
        super('''
            Invalid ServiceType value.\n
            Expected: 'Meeting' | 'Watching' | 'Repayment' | 'Live' | 'Shopping' | 'Trip' | 'Class' | 'SportsEvents' | 'SportsExercise'\n
            Found: ${v}''')
    }
}

public class UnInitializedException <: Exception {
    public init(mess: String) {
        super(mess + if (mess.isEmpty()) { "" } else { "\n" } + '''
            Did you initialize the ArkInteropHelper?\n
            Note: call ArkInteropHelper.initialize(AbilityContext) in onCreate@MainAbility.''')
    }
}

public class ParamRequiredException <: Exception {
    public init(mess: String) {
        super("Required parameter ${mess} is missing.")
    }
}