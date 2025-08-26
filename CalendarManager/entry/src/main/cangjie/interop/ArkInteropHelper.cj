/**
 * Created on 2025/8/15
 */
package ohos_app_cangjie_entry.interop

import std.collection.ArrayList

import ohos.base.*
import ohos.ark_interop.*
import ohos.ark_interop_helper.*
import ohos.ability_access_ctrl.*
import ohos.ability.AbilityContext
import ohos.ability.getStageContext

import ohos_app_cangjie_entry.applog.appLog

public class ArkInteropHelper {
    private static var runtime: ?JSRuntime = None
    private static var abilityContext: ?AbilityContext = None
    private static var requiredPermissions: ArrayList<String> = ArrayList<String>()

    /**
     * This method must be called in onCreate@MainAbility
     */
    public static func initialize(ctx: AbilityContext): Unit {
        abilityContext = ctx
    }

    public static func getRuntime(): JSRuntime {
        runtime ?? { =>
            let v: JSRuntime = JSRuntime()
            runtime = v
            v
        }()
    }

    /**
     * 获取JSRuntime的ArkTS互操作上下文。
     */
    public static func getMainContext(): JSContext {
        getRuntime().mainContext
    }

    /**
     * 获取仓颉Ability对应的上下文。
     */
    public static func getAbilityContext(): AbilityContext {
        abilityContext ?? throw UnInitializedException("Get abilityContext failed.")
    }

    /**
     * 根据JSRuntime和仓颉上下文信息获取ArkTS互操作上下文。
     */
    public static func getJSContext(): JSValue {
        getJSContext(getRuntime(), getAbilityContext())
    }

    public static func registerPermissions(per: Array<String>): Unit {
        for (p in per) {
            if (!requiredPermissions.contains(p)) {
                requiredPermissions.append(p)
            }
        }
    }

    /**
     * This method must be called in onWindowStageCreate@MainAbility
     * It requests ALL PERMISSIONS that have been registered by various modules.
     * e.g. The following setting must be added to "module"@module.json5
    "requestPermissions": [
        {
            "name": "ohos.permission.READ_CALENDAR",
            "reason": "$string:app_name",
            "usedScene": {
                "when": "always"
            }
        },
        {
            "name": "ohos.permission.WRITE_CALENDAR",
            "reason": "$string:app_name",
            "usedScene": {
                "when": "always"
            }
        }
    ]
     */
    public static func requireAllRegisteredPermissions(): Unit {
        if (requiredPermissions.isEmpty()) {
            appLog.info("No permissions registered to request.")
            return
        }

        let resultCallback: AsyncCallback<PermissionRequestResult> = {
            err: ?AsyncError, data: ?PermissionRequestResult =>
            if (err.isSome() || data.isNone()) {
                appLog.error("failed to require permissions.")
                return
            }
            let result: PermissionRequestResult = data.getOrThrow()
            for (i in 0..result.permissions.size) {
                appLog.debug("permissionResultCallback: ${result.permissions[i]} is ${result.authResults[i]}")
            }
        }

        let atManager: AtManager = AbilityAccessCtrl.createAtManager()
        let stageContext: StageContext = getStageContext(getAbilityContext())

        atManager.requestPermissionsFromUser(stageContext, requiredPermissions.toArray(), resultCallback)
    }
}