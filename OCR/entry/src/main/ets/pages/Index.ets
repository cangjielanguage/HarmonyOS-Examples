import { requireCJLib } from "libark_interop_loader.so";
import { register_hsp_api } from 'cjhyapiregister';
import { CJHybridComponentV2 } from 'cjhybridview';
import { CJLib } from "./../entryability/cjlib"
import { router } from '@kit.ArkUI';
import { BusinessError } from '@kit.BasicServicesKit';


register_hsp_api()

export const global_cjLib: CJLib = requireCJLib("libohos_app_cangjie_entry.so") as CJLib


@Entry
@Component
struct Index {
  @State message: string = 'Hello World'

  build() {
    Column() {
      CJHybridComponentV2({
        library: 'ohos_app_cangjie_entry',
        component: 'Main'
      })
        .height('100%')
        .width('100%')

    }
    .height('100%')
    .width('100%')
  }
}