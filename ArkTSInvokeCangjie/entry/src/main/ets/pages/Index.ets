import router from '@ohos.router';

@Entry
@Component
struct Index {
  build() {
    Row() {
      Column() {
        Button('加载仓颉模块')
          .onClick( () => {
            router.pushUrl({ url: 'pages/LoadCJ', params: { title: "字符串排序" } })
          })
      }
      .width('100%')
    }
    .height('100%')
  }
}
