import { photoAccessHelper } from '@kit.MediaLibraryKit';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { OcrFileInfo, OcrCallBackFunc } from '../entryability/cjlib';
import { fileIo } from '@kit.CoreFileKit';
import { textRecognition } from '@kit.CoreVisionKit';
import { global_cjLib } from '../entryability/EntryAbility';
import { image } from '@kit.ImageKit';
import { camera, cameraPicker as camerpicker } from '@kit.CameraKit'
import { FileUtils } from './FileUtils';
import { FINISHED, UPLOADING } from './ProcessStage';

export class Image_handle {
  private async openPhoto(): Promise<string> {
    try {
      let photoPicker: photoAccessHelper.PhotoViewPicker = new photoAccessHelper.PhotoViewPicker();
      let res = await photoPicker.select({
        MIMEType: photoAccessHelper.PhotoViewMIMETypes.IMAGE_TYPE,
        maxSelectNumber: 1
      })
      return res.photoUris[0];
    } catch (err) {
      hilog.error(0x0000, 'OCR', `failed to get photo image uri: ${JSON.stringify(err)}`);
      return '';
    }
  }

  public async selectImage(callback: OcrCallBackFunc): Promise<string> {
    let uri = await this.openPhoto();
    if (uri === undefined) {
      hilog.error(0x0000, 'OCR', "failed to get uri.");
      return '';
    }
    hilog.info(0x0000, 'OCR', 'image uri: ' + uri)
    let image = NewOcrFileInfo(uri, FileUtils.getFileSize(uri), "");
    callback(image, UPLOADING);
    let pixelMap = await this.loadImage(uri);
    this.pixelMapOcr(uri, pixelMap, callback);
    return uri
  }

  public async loadImage(uri: string) {
    let fileSource = await fileIo.open(uri, fileIo.OpenMode.READ_ONLY);
    //图片名字
    let inputText = fileSource.name
    let imageSource = image.createImageSource(fileSource.fd);
    return await imageSource.createPixelMap();
  }

  /**
   * 图片读文字
   * @param pixelMap
   */
  public async pixelMapOcr(uri: string, pixelMap: PixelMap, callback: OcrCallBackFunc) {
    if (!pixelMap) {
      hilog.info(0, "OCR", "undefined pixelMap");
      return;
    }
    // 调用文本识别接口
    let visionInfo: textRecognition.VisionInfo = {
      pixelMap: pixelMap
    };
    let textConfiguration: textRecognition.TextRecognitionConfiguration = {
      isDirectionDetectionSupported: false
    };
    hilog.info(0, "OcrWithImage", "ready to recognize text");
    let data = await textRecognition.recognizeText(visionInfo, textConfiguration)
    // 识别成功，获取对应的结果
    let recognitionString = JSON.stringify(data);
    hilog.info(0, 'OcrWithImage', `succeeded in recognizing text：${recognitionString}`);
    pixelMap.release();
    // 将结果更新到Text中显示
    // 图片文案
    let dataValues = data.value;
    hilog.info(0, 'OcrWithImage', "ocr result: " + dataValues);
    let image: OcrFileInfo = NewOcrFileInfo(uri, FileUtils.getFileSize(uri), dataValues);
    callback(image, FINISHED);
    return dataValues;
  }

  //拍照
  public async takePhoto(callback: OcrCallBackFunc): Promise<string> {
    let pickerProfile: camerpicker.PickerProfile = {
      cameraPosition: camera.CameraPosition.CAMERA_POSITION_BACK
      // saveUri: uri
    };
    let result: camerpicker.PickerResult =
      await camerpicker.pick(getContext(), [camerpicker.PickerMediaType.PHOTO],
        pickerProfile);
    console.info(`picker resultCode: ${result.resultCode}, resultUri: ${result.resultUri}, mediaType: ${result.mediaType}`);
    if (result.resultCode == 0) {
      let uri = result.resultUri;
      console.info('photo uri:' + uri)
      let image = NewOcrFileInfo(uri, FileUtils.getFileSize(uri), "");
      callback(image, UPLOADING);
      let pixelMap = await this.loadImage(uri);
      this.pixelMapOcr(uri, pixelMap, callback);
      return uri;
    } else {
      return "";
    }
  }
}

export default new Image_handle();

export let NewOcrFileInfo = (uri: string, size: number = 0, ocrResult: string = '') => {
  return new global_cjLib.OcrFileInfo(uri, size, ocrResult);
};
