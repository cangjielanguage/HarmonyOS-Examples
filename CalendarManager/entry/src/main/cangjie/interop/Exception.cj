/**
 * Created on 2025/8/25
 */
package ohos_app_cangjie_entry.interop

public open class InteropException <: Exception {
    public init(mess: String) {
        super(mess)
    }
}

public class UnInitializedException <: InteropException {
    public init(mess: String) {
        super(mess + if (mess.isEmpty()) { "" } else { "\n" } + '''
            Did you initialize the ArkInteropHelper?\n
            Note: call ArkInteropHelper.initialize(AbilityContext) in onCreate@MainAbility.''')
    }
}