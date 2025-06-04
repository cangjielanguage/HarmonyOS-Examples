import { StrUtil, ToastUtil } from "@pura/harmony-utils";
import { common } from "@kit.AbilityKit";
import { BusinessError } from "@kit.BasicServicesKit";
import { fileIo as fs, picker } from '@kit.CoreFileKit';
import { pdfService } from "@kit.PDFKit";
import { buffer } from '@kit.ArkTS';
import { hilog } from "@kit.PerformanceAnalysisKit";
import { OcrCallBackFunc } from "../entryability/cjlib";
import { FileUtils } from "./FileUtils";
import { FINISHED, PARSING, PENDING, UPLOADING } from "./ProcessStage";
import ImageOcr, { NewOcrFileInfo } from "./Image_handle";
import { ResourcePool } from "./ResourcePool";

export class File_handle {
  private supportedDocTypes: Array<string> = [
    ".pdf",
    ".txt",
    ".docx",
    ".xlsx",
    ".pptx",
  ];
  private pendingPool: ResourcePool<readonly [string, OcrCallBackFunc]> = new ResourcePool(
    async (element: readonly [string, OcrCallBackFunc]) => {
      let uri = element[0];
      let callback = element[1];
      hilog.info(0, 'OcrWithOffice', `${FileUtils.getExt(uri)} uri: ${uri}`)
      getContext().eventHub.emit('web_ocr', uri, callback);
      let promise = new Promise<void>((resolve, reject) => {
        getContext().eventHub.on("web_ocr_finished", () => {
          resolve()
        });
      });
      await promise;
    });

  /**
   * 解析文件
   */
  public async parseFile(callback: OcrCallBackFunc) {
    // 调用文件选择器，选择PDF文件
    const docPaths = await this.openDocument();
    if (docPaths.length == 0) {
      ToastUtil.showToast('没有选择文件')
      return;
    }
    for (let i = 0; i < docPaths.length; i++) {
      let docPath = docPaths[i];
      let fileSize = FileUtils.getFileSize(docPath);
      let doc = NewOcrFileInfo(docPath, fileSize);
      callback(doc, UPLOADING);
      let result = '';
      if (docPath.endsWith('.pdf')) {
        let tmp = await this.parsePdf(docPath, callback)
        if (tmp) {
          result = tmp;
        }
      } else if (docPath.endsWith('.txt')) {
        let tmp = await this.parseTxt(docPath, callback)
        if (tmp) {
          result = tmp;
        }
      } else if (docPath.endsWith('.docx') || docPath.endsWith('.xlsx') || docPath.endsWith('.pptx')) {
        callback(NewOcrFileInfo(docPath, fileSize), PENDING);
        this.pendingPool.addElement([docPath, callback]);
        continue;
      } else {
        continue;
      }
      hilog.info(0, 'OcrWithDoc', FileUtils.getFileName(docPath) + ' result: ' + result)
      doc = NewOcrFileInfo(docPath, fileSize, result);
      callback(doc, FINISHED);
    }
  }

  async parseTxt(uri: string, callback: OcrCallBackFunc) {
    try {
      const sandboxPath = getContext().cacheDir + '/' + this.generateFileName('txt'); // 定义沙盒路径
      // 复制文件到沙盒路径
      const copySuccess = await this.copyToSandbox(uri, sandboxPath);
      if (!copySuccess) {
        ToastUtil.showToast('复制文件到沙箱失败')
        return;
      }
      callback(NewOcrFileInfo(uri), PARSING);
      let file = fs.openSync(sandboxPath, fs.OpenMode.READ_ONLY);
      if (file) {
        let arrayBuffer = new ArrayBuffer(2048);
        let fss = fs.readSync(file.fd, arrayBuffer);
        let buf = buffer.from(arrayBuffer, 0, fss);
        console.info(`The content of file读取TxT文件: ${buf.toString()}`);
        fs.closeSync(file);
        return buf.toString()
      }
    } catch (e) {
      hilog.error(0, 'OcrWithTxt', 'exception: ' + JSON.stringify(e))
    }
    return ''
  }

  async openDocument() {
    let uri: string[] = [];
    try {
      let context = getContext(this) as common.Context;
      let documentPicker = new picker.DocumentViewPicker(context);
      let arrSelectDocument: Array<string> = await documentPicker.select({
        selectMode: picker.DocumentSelectMode.FILE,
        fileSuffixFilters: this.supportedDocTypes,
        maxSelectNumber: 3,
      });
      if (arrSelectDocument.length > 0) {
        for (let i = 0; i < arrSelectDocument.length; i++) {
          if (!StrUtil.isEmpty(arrSelectDocument[i])) {
            uri.push(arrSelectDocument[i]);
          }
        }
        hilog.info(0, 'OcrWithDoc', 'selectedDoc.uri: ' + uri);
      }
    } catch (error) {
      let err: BusinessError = error as BusinessError;
      hilog.error(0, 'OcrWithDoc', 'DocumentViewPicker failed with err: ' + JSON.stringify(err));
    }
    return uri;
  }

  /**
   * 将源文件文件复制到沙箱路径
   * @param sourcePath
   * @param distPath   沙箱路径 示例：let sanboxPath =  getContext().cacheDir + '/test.pdf'
   * @returns
   */
  async copyToSandbox(sourcePath: string, sandboxPath: string): Promise<boolean> {
    try {
      let originFile: fs.File = fs.openSync(sourcePath, fs.OpenMode.READ_ONLY);
      let newFile: fs.File =
        fs.openSync(sandboxPath, fs.OpenMode.READ_WRITE | fs.OpenMode.CREATE);
      let buf = new ArrayBuffer(fs.statSync(originFile.fd).size);
      fs.readSync(originFile.fd, buf)
      fs.writeSync(newFile.fd, buf)
      fs.closeSync(newFile);
      fs.closeSync(originFile);
      return true;
    } catch (error) {
      hilog.error(0, 'OcrWithDoc', 'failed to copy file: ' + error);
      return false;
    }
  }

  generateFileName(extension = "txt") {
    // 获取当前时间的时间戳（单位为毫秒）
    const timestamp = Date.now();
    // 构造文件名，格式为 "timestamp.extension"
    const fileName = `${timestamp}.${extension}`;
    return fileName;
  }

  /**
   * 从本地选择PDF文件并提取文本
   * @returns
   */
  async parsePdf(uri: string, callback: OcrCallBackFunc) {
    try {
      const sandboxPath = getContext().cacheDir + '/' + this.generateFileName('pdf'); // 定义沙盒路径
      // 复制文件到沙盒路径
      const copySuccess = await this.copyToSandbox(uri, sandboxPath);
      if (!copySuccess) {
        ToastUtil.showToast('复制文件到沙箱失败')
        return '';
      }

      callback(NewOcrFileInfo(uri), PARSING);
      // 加载PDF文件
      const pdfDocument = new pdfService.PdfDocument();
      const loadResult = await pdfDocument.loadDocument(sandboxPath);

      if (loadResult) {
        ToastUtil.showToast('加载PDF文件失败')
        return '';
      }

      const outputDir = getContext().cacheDir;
      // await fs.mkdir(outputDir);
      const imagePath = `${outputDir}`;
      // 将第一页转换为图像,转换后的路径为imagePath/1.png
      const convertResult = pdfDocument.convertToImage(imagePath, 0);
      if (convertResult) {
        let pixelMap: PixelMap | undefined = await ImageOcr.loadImage(`${imagePath}/1.png`); // 加载并显示图像
        if (pixelMap) {
          return await ImageOcr.pixelMapOcr(uri, pixelMap, callback);
        }
      } else {
        ToastUtil.showToast('转换PDF页面为图像失败')
      }

    } catch (e) {
      hilog.error(0, 'OcrWithPdf', 'exception: ' + JSON.stringify(e))
    }
    return ''
  }

  async parseOffice(documentPath: string): Promise<ArrayBuffer> {
    // 获取文件名
    let fileName = documentPath.substring(documentPath.lastIndexOf('/') + 1);
    // 获取后缀名
    let fileExtension = fileName.substring(fileName.lastIndexOf('.') + 1);

    console.info("文件后缀名：", fileExtension);

    try {
      const sandboxPath = getContext().cacheDir + '/' + this.generateFileName(fileExtension); // 定义沙盒路径
      // 复制文件到沙盒路径
      const copySuccess = await this.copyToSandbox(documentPath, sandboxPath);
      if (!copySuccess) {
        ToastUtil.showToast('复制文件到沙箱失败')
        return new ArrayBuffer(0);
      }
      // 获取文件大小
      let fileStat = fs.statSync(sandboxPath);
      let fileSize = fileStat.size;

      // 打开文件
      let file = fs.openSync(sandboxPath, fs.OpenMode.READ_ONLY);

      // 分配足够大的缓冲区
      let totalBuffer = new ArrayBuffer(fileSize);
      let totalView = new Uint8Array(totalBuffer);

      console.info('OcrWithOffice', 'file size: ' + fileSize)
      // 循环读取文件内容
      let position = 0;
      const chunkSize = 1024; // 每次读取的大小
      while (position < fileSize) {
        let chunkBuffer = new ArrayBuffer(chunkSize);
        let chunkView = new Uint8Array(chunkBuffer);
        let bytesRead = fs.readSync(file.fd, chunkBuffer);

        // 将读取的内容拼接到总缓冲区
        totalView.set(chunkView.slice(0, bytesRead), position);
        position += bytesRead;
      }
      // 关闭文件
      fs.closeSync(file);
      console.info(`File read successfully. Total size: ${position}`);
      return totalBuffer;
    } catch (e) {
      console.info('OcrWithOffice', 'exception: ' + JSON.stringify(e))
    }
    return new ArrayBuffer(0)
  }
}

export default new File_handle();
