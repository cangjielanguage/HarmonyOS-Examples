import { CJHybridComponentV2 } from 'cjhybridview';
import { register_hsp_api } from 'cjhyapiregister';

register_hsp_api()

@Entry
@Component
struct Main_view {
  @State message: string = 'Hello World';
  @State imageUri: string | undefined = undefined;

  build() {
    Column() {
      CJHybridComponentV2({
        library: 'ohos_app_cangjie_entry',
        component: 'Main_views'
      })
      Image(this.imageUri)
    }
    .height('100%')
    .width('100%')
  }
}
