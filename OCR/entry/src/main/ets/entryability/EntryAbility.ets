import { AbilityConstant, Configuration, ConfigurationConstant, UIAbility, Want } from '@kit.AbilityKit';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { window } from '@kit.ArkUI';
import { requireCJLib } from 'libark_interop_loader.so'
import Image_handle from '../utils/Image_handle';
import File_handle from '../utils/File_handle';
import { CJLib, CloseHandleFunc, OcrFileInfo, MessageHandleFunc } from './cjlib';
import { promptAction } from '@kit.ArkUI';
import { preferences } from '@kit.ArkData';
import { KeyboardAvoidMode } from '@kit.ArkUI';
import { inputMethod } from '@kit.IMEKit'


export const global_cjLib: CJLib = requireCJLib("libohos_app_cangjie_entry.so") as CJLib


export default class EntryAbility extends UIAbility {

  onCreate(want: Want, launchParam: AbilityConstant.LaunchParam): void {
    hilog.info(0x0000, 'testTag', '%{public}s', 'Ability onCreate');

    global_cjLib.registerOcrWithSelectedImage((callback: (image: OcrFileInfo, stage: number) => void) => {
      Image_handle.selectImage(callback).then((uri: string) => {
        hilog.info(0, "OCR", "selectedImage.uri: " + uri)
      })
    })

    global_cjLib.registerOcrWithCamera((callback: (image: OcrFileInfo, stage: number) => void) => {
      Image_handle.takePhoto(callback).then((uri: string) => {
        hilog.info(0, "OCR", "tookPhoto.uri: " + uri)
      })
    })

    global_cjLib.registerOcrWithDocument((callback: (doc: OcrFileInfo, stage: number) => void) => {
      File_handle.parseFile(callback)
    })

    global_cjLib.registerShowToast((msg: string) => {
      promptAction.showToast({
        message: msg,
        duration: 1500,
        offset: { dx: 0, dy: -80 }
      });
    })

  }

  onDestroy(): void {
    hilog.info(0x0000, 'testTag', '%{public}s', 'Ability onDestroy');
  }

  onWindowStageCreate(windowStage: window.WindowStage): void {
    // Main window is created, set main page for this ability
    hilog.info(0x0000, 'testTag', '%{public}s', 'Ability onWindowStageCreate');

    windowStage.loadContent('pages/Index', (err) => {
      if (err.code) {
        hilog.error(0x0000, 'testTag', 'Failed to load the content. Cause: %{public}s', JSON.stringify(err) ?? '');
        return;
      }
      hilog.info(0x0000, 'testTag', 'Succeeded in loading the content.');
    });
  }

  onWindowStageDestroy(): void {
    // Main window is destroyed, release UI related resources
    hilog.info(0x0000, 'testTag', '%{public}s', 'Ability onWindowStageDestroy');
  }

  onForeground(): void {
    // Ability has brought to foreground
    hilog.info(0x0000, 'testTag', '%{public}s', 'Ability onForeground');
  }

  onBackground(): void {
    // Ability has back to background
    hilog.info(0x0000, 'testTag', '%{public}s', 'Ability onBackground');
  }
}
