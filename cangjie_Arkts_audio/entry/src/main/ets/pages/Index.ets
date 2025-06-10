import { CJHybridComponentV2 } from 'cjhybridview';

@Entry
@Component
struct Index {
  build() {
    Column() {
          CJHybridComponentV2({
            library: 'ohos_app_cangjie_entry',
            component: 'AudioTransform'
          })
      }
      .justifyContent(FlexAlign.Center)
      .width('100%')
      .height('100%')

    }
}

