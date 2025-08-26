/**
 * Created on 2025/8/26
 */
package ohos_app_cangjie_entry.interop.framework

import std.collection.ArrayList

import ohos.ability.AbilityContext

import ohos_app_cangjie_entry.applog.appLog
import ohos_app_cangjie_entry.interop.ArkInteropHelper

public class ArkTSFramework {
    private static let modules: ArrayList<ArkTSModule> = ArrayList<ArkTSModule>()

    public static func registerModule(module: ArkTSModule): Unit {
        appLog.info("Registering ArkTS module: ${module.moduleName}")
        modules.append(module)
    }

    public static func initialize(context: AbilityContext): Unit {
        ArkInteropHelper.initialize(context)

        let allPermissions: ArrayList<String> = ArrayList<String>()
        for (m in modules) {
            for (p in m.permissions) {
                if (!allPermissions.contains(p)) {
                    allPermissions.append(p)
                }
            }
        }

        ArkInteropHelper.registerPermissions(allPermissions.toArray())
        appLog.info("${modules.size} modules registered, with ${allPermissions.size} unique permissions.")
    }
}