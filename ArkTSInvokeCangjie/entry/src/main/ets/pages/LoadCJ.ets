import {requireCJLib} from "libark_interop_loader.so"

interface CJLib {
  CJStrSort(src: string): string;
}

@Entry
@Component
struct Index {
  @State message: string = 'Hello World';
  @State cjInPutStr: string = '';
  @State cjOutPutStr: string = '';
  build() {
    Column() {
      Text("请输入待排序字符串并以逗号分割")
        .width("100%")
        .height("48vp")
        .position({ x: "7%", y: "0vp" })
        .fontFamily("HarmonyHeiTi-Medium")
        .fontSize("16fp")
        .fontColor("#182431")
        .lineHeight(22)
        .fontWeight(500)

      TextArea({text:this.cjInPutStr})
        .width("93.3%")
        .height("139vp")
        .position({ x: "3.3%", y: "48vp" })
        .textAlign(TextAlign.Start)
        .fontFamily("HarmonyHeiTi")
        .fontSize("16fp")
        .fontColor("#182431")
        .fontWeight(400)
        .padding({ top: "8vp" , left: "16vp", right: "16vp", bottom: "21vp" })
        .borderRadius("24vp")
        .backgroundColor("#f5f5f5")
        .onChange((value: string) => {
          this.cjInPutStr = value
        })

      Text("排序结果")
        .width("100%")
        .height("48")
        .position({ x: "7%", y: "187vp" })
        .fontFamily("HarmonyHeiTi-Medium")
        .fontSize("16fp")
        .fontColor("#182431")
        .lineHeight(22)
        .fontWeight(500)

      Scroll() {
        Text(this.cjOutPutStr)
          .fontFamily("HarmonyHeiTi")
          .fontSize("16fp")
          .fontColor("#182431")
          .fontWeight(400)
          .padding({ top: "8vp" , left: "16vp", right: "16vp", bottom: "21vp" })
      }
      .width("93.3%")
      .height("139vp")
      .position({ x: "3.3%", y: "235vp" })
      .borderRadius("24vp")
      .backgroundColor("#f5f5f5")
      .align(Alignment.TopStart)

      GridRow({columns: 4,
        gutter: { x: 12, y: 12 },
        breakpoints: { value: ["360vp", "480vp"]},
        direction: GridRowDirection.Row}) {
        GridCol ({ span: 2, offset: 0 }) {
          Button() {
            Text("清空")
              .width("100%")
              .height("22")
              .fontFamily("HarmonyHeiTi-Medium")
              .fontSize("16fp")
              .fontColor("#007DFF")
              .textAlign(TextAlign.Center)
              .lineHeight(22)
              .fontWeight(500)
          }
          .height("40vp")
          .borderRadius("20vp")
          .backgroundColor("rgba(24,36,49,0.05)")
          .onClick(()=>{
            this.cjOutPutStr = '';
            this.cjInPutStr = '';
          })
        }

        GridCol ({ span: 2, offset: 0 }) {
          Button() {
            Text("字符串排序")
              .width("100%")
              .height("22")
              .fontFamily("HarmonyHeiTi-Medium")
              .fontSize("16fp")
              .fontColor("#FFFFFF")
              .textAlign(TextAlign.Center)
              .lineHeight(22)
              .fontWeight(500)
          }
          .height("40vp")
          .borderRadius("20vp")
          .backgroundColor("#007DFF")
          .onClick(()=>{
            const lib = requireCJLib("libentry.so") as CJLib
            this.cjOutPutStr = lib.CJStrSort(this.cjInPutStr)
          })
        }
      }
      .width("100%")
      .height("40vp")
      .position({ x: "0", y: "555vp" })
      .padding({ left: "24vp", right: "24vp" })
    }
    .width("100%")
    .height("100%")
    .justifyContent(FlexAlign.Center)
  }
}