### 项目介绍
### 项目概述
- 使用CangJie编程语言对接OpenAI或者其他兼容OpenAI的接口，完成聊天相关服务。
- 仅支持鸿蒙Next(API 12及以上)。
- 聊天界面UI参考了[QQ UI项目](https://gitcode.com/Cangjie/HarmonyOS-Examples/tree/main/QQUI)，设置界面也同样由[QQ UI项目](https://gitcode.com/Cangjie/HarmonyOS-Examples/tree/main/QQUI)的作者进行优化。
- 主要测试了[One-API](https://github.com/songquanpeng/one-api)服务提供的接口，以及清华智谱的`glm-4-flash`免费模型，阿里云灵积服务的qwen-max，其他openai兼容格式的模型应该问题不大。
- 下面是一个智谱的模型配置文件参考：
```json
{
    "model": "glm-4-flash",
    "api_key": "315xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx",
    "base_url": "https://open.bigmodel.cn/api/paas/v4/chat/completions",
    "system_prompt": "You are a helpful assistant."
}
```
- 下面是一个普通的[One-API](https://github.com/songquanpeng/one-api)服务的模型配置文件参考
```bash
{
    "model": "qwen1.5-32b",
    "api_key": "sk-xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx",
    "base_url": "http://192.168.x.x:3000/v1/chat/completions",
    "system_prompt": "You are a helpful assistant."
}
```
- 下面是一个阿里云灵积服务的模型配置参考，更多模型配置可以参考其[官方文档](https://help.aliyun.com/zh/dashscope/developer-reference/compatibility-of-openai-with-dashscope)
```json
{
    "model": "qwen-max",
    "api_key": "sk-xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx",
    "base_url": "https://dashscope.aliyuncs.com/compatible-mode/v1/chat/completions",
    "system_prompt": "You are a helpful assistant."
}
```

### 成果展示

- 主页

![主页](./images/main.png)

- 聊天页
![聊天](./images/chat.png)

- 设置页

![设置页](./images/settings.png)

- 对话演示

![对话演示](./images/aichat.gif)


### 更新日志（2024-12-18）
- 增加一个主页面，用于管理多次对话，支持点击会话框跳转聊天页面，支持会话时间和会话条数统计。
- 支持主页面和对话页面数据持久化储存
- 聊天界面支持会话总结功能，总结后自动添加到顶部标题页。
- 注：代码在Dev Studio 5.0.5.306和Cangjie Support Plugin 5.0.5.300 完成编译。