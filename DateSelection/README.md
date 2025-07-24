# 选择日期范围
## 介绍
选择日期范围是旅游园区类应用中高频使用场景之一，如用户在预订酒店时需要选择住宿日期。

本示例使用层叠布局和Grid组件实现选择日期范围后的颜色变化效果。

## 效果预览
<img src="Screenshots/dataselection.gif" height="400">

## 约束与限制
* 本示例支持 API Version 16 Release 及以上版本。
* 本示例支持 Harmony 5.0.4 Release SDK 及以上版本。
* 本示例需要使用 DevEco Studio 5.0.4 Release 及以上版本进行编译运行。
## 使用说明
点击入住日期会跳转到日期选择页面，选择日期范围后，点击确认按钮回到首页。
## 实现思路
1. 通过Grid组件实现日历的日期排列，调用DateUtils.isDayLaterThan函数比较所选日期的早晚，确定日期范围。
2. 通过Stack布局，为选中的GridItem添加颜色叠加效果。
```
 GridItem(){
   Stack(){
     Text(day.toString())
       .onClick(() => {
        //确定日期范围
        DateUtils.isDayLaterThan(this.startMonth, this.startDay, monthItem.num, day)          
       })
     // 叠加颜色
     Text()
       .backgroundColor()
   }
 }
```
## 工程目录
```
├──entry/src/main/ets                   // 代码区
│  ├──entryability
│  │  └──Entryability.ets  
│  ├──model
│  │  ├──DataType.ets                  // 数据类型
│  │  ├──GetDate.ets                   // 获取数据
│  │  ├──MonthDataSource.ets           // LazyForEach数据源
│  │  └──TabBarData.ets                // 导航栏数据
│  ├──pages
│  │  ├──MainPage.ets                  // 主页
│  │  └──CalendarPage.ets              // 日期选择页
│  └──util
│     └──DateUtils.ets                 // 日期大小比较
└──entry/src/main/resources            // 应用资源目录
```
## 参考文档
[创建网格(Grid/GridItem)](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/arkts-layout-development-create-grid)