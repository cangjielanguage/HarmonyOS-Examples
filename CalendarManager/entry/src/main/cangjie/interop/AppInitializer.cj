/**
 * Created on 2025/8/25
 */
package ohos_app_cangjie_entry.interop

import std.collection.ArrayList

import ohos.ability.AbilityContext

import ohos_app_cangjie_entry.applog.appLog

public interface IAppModule <: ToString {
    func onInitialize(): Unit
}

public class AppInitializer {
    private static let modules: ArrayList<IAppModule> = ArrayList<IAppModule>()

    public static func registerModule(module: IAppModule): Unit {
        appLog.info("Registering module: ${module}")
        modules.append(module)
    }

    public static func initialize(context: AbilityContext): Unit {
        ArkInteropHelper.initialize(context)
        for (m in modules) {
            m.onInitialize()
        }

        appLog.info("${modules.size} modules initialized.")
    }
}