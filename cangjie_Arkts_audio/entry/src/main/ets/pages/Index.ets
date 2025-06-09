import { CJHybridComponentV2 } from 'cjhybridview';

@Entry
@Component
struct Index {
  build() {
    Column() {
      Scroll() {
        Column() {
          CJHybridComponentV2({
            library: 'ohos_app_cangjie_entry',
            component: 'AudioTransform'
          })
            .height('20%')
            .width('100%')
        }
        .layoutWeight(1)
      }
      .width('100%')
      .height('100%')

    }
  }

}
