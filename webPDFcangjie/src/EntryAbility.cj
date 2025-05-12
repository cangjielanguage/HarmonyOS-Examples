// 仓颉语言版本
import { UIAbility, WindowStage, Window } from '@ohos.ability'
import { Logger } from '../utils/Logger'

ability EntryAbility : UIAbility {
    // 状态变量声明
    var window: Window? = nil
    var isFullScreen: Bool = true
    
    // 生命周期方法
    oncreate() {
        Logger.info("Ability onCreate")
    }
    
    onWindowStageCreate(stage: WindowStage) {
        stage.getMainWindow { err, win in
            guard let window = win else {
                Logger.error("获取窗口失败：\(err)")
                return
            }
            
            this.window = window
            
            // 全屏设置
            window.setLayoutFullScreen(isFullScreen)
                .then { Logger.info("全屏设置成功") }
                .catch { err in Logger.error("全屏失败：\(err)") }
            
            // 隐藏系统状态栏
            if system.capability("Window.SessionManager") {
                window.setSystemBarEnabled(.statusBar, false)
            }
            
            // 加载主页面
            stage.loadContent("pages/Index") { err in
                err ? Logger.error("加载失败：\(err)") 
                    : Logger.info("加载成功")
            }
        }
    }
}