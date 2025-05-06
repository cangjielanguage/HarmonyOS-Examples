// 仓颉语言版本
import { WebView, ProgressBar } from '@ohos.ui'
import { constants } from '../constants/CommonConstants'

component Index : Component {
    // 状态声明
    @state localProgress: Float = constants.INIT_NUM
    @state showLocalProgress: Bool = true
    @state remoteProgress: Float = constants.INIT_NUM
    @state showRemoteProgress: Bool = true
    @state tabIndex: Int = 0
    
    // 控制器
    let webController = WebController()
    let tabsController = TabsController()
    
    view {
        Column {
            Tabs(controller: tabsController) {
                // 本地PDF标签页
                Tab("本地PDF") {
                    VStack {
                        if showLocalProgress {
                            ProgressBar {
                                value: localProgress
                                maxValue: constants.TOTAL_VALUE
                                style: .linear
                                color: .green
                            }
                            .height(40)
                        }
                        
                        WebView(controller: webController) {
                            url: constants.RESOURCE_URL
                            onProgressChanged: { progress in
                                self.localProgress = progress
                                if progress >= 100 {
                                    self.showLocalProgress = false
                                }
                            }
                        }
                        .enableScrollbars(true)
                    }
                }
                
                // 网络PDF标签页
                Tab("网络PDF") {
                    VStack {
                        if showRemoteProgress {
                            ProgressBar { /* 类似本地PDF配置 */ }
                        }
                        
                        WebView {
                            url: constants.REMOTE_URL
                            onProgressChanged: { /* 类似处理逻辑 */ }
                        }
                    }
                }
            }
            .onTabChange { index in
                self.tabIndex = index
            }
        }
        .margin(top: 20)
    }
}