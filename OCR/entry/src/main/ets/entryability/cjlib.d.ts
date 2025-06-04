import { Context } from "@kit.AbilityKit"

export declare class OcrFileInfo {
}

export type OcrCallBackFunc = (fileInfo: OcrFileInfo, stage: number) => void;
export type MessageHandleFunc = (result: string, textStream: string) => boolean;
export type CloseHandleFunc = (errCode: number, errMessage: string) => void;
export type LoginImgValidateCallBackFunc = (result:boolean) => void;

export interface CJLib {
  registerJSFunction(funcName: string, navFunc: Function): void
  OcrFileInfo: {new (uri: string, size: number, ocrResult: string): OcrFileInfo}
  registerOcrWithSelectedImage(fn: (callback: OcrCallBackFunc) => void): void
  registerOcrWithCamera(fn: (callback: OcrCallBackFunc) => void): void
  registerOcrWithDocument(fn: (callback: OcrCallBackFunc) => void): void
  registerShowToast(fn: (toast: string) => void): void
}
