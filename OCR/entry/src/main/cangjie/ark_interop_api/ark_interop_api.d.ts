export declare class OcrFileInfo {
}

export declare interface CustomLib {
    registerJSFunc(name: string, fn: () => void): void
    unregisterJSFunc(name: string): void
    callSync(msg: string): string
    callAsync(msg: string): Promise<string>
    OcrFileInfo: {new (uri: string, size: number, ocrResult: string): OcrFileInfo}
    registerOcrWithSelectedImage(fn: (funcArg0: (funcArgfuncArg0: OcrFileInfo, funcArgfuncArg1: number) => void) => void): void
    registerOcrWithCamera(fn: (funcArg0: (funcArgfuncArg0: OcrFileInfo, funcArgfuncArg1: number) => void) => void): void
    registerOcrWithDocument(fn: (funcArg0: (funcArgfuncArg0: OcrFileInfo, funcArgfuncArg1: number) => void) => void): void
    registerSetLoginImgValidateShow(fn: (funcArg0: (funcArgfuncArg0: boolean) => void) => void): void
    registerAskAiWithSearch(fn: (funcArg0: string, funcArg1: boolean, funcArg2: (funcArgfuncArg0: string, funcArgfuncArg1: string) => boolean, funcArg3: (funcArgfuncArg0: number, funcArgfuncArg1: string) => void) => void): void
    registerShowToast(fn: (funcArg0: string) => void): void
}