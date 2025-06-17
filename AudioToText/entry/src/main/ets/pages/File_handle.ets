import {audio} from '@kit.AudioKit';

import { speechRecognizer } from '@kit.CoreSpeechKit';
import { BusinessError } from '@kit.BasicServicesKit';
import { fileIo } from '@kit.CoreFileKit';
import { hilog } from "@kit.PerformanceAnalysisKit";
import { picker } from '@kit.CoreFileKit';
import { AudioFileInfo,CustomLib  } from 'libark_interop_api.so'
import { requireCJLib } from 'libark_interop_loader.so'
import File from '@system.file';
import { ICapturerInterface } from './ICapturerInterface'
import FileCapturer from './FileCapturer';
import { FileUtils } from "./FileUtils";
import { Util } from "./Util"

export let cjlib = requireCJLib("libohos_app_cangjie_entry.so") as CustomLib
const TAG: string = 'AsrDemo';
let asrEngine: speechRecognizer.SpeechRecognitionEngine;
// 处理阶段常量
const IDLE = 0;
const RECORDING = 10;
const PROCESSING = 20;
const FINISHED = 30;

// 音频处理器回调类型
export type AudioCallback = (info: AudioFileInfo, stage: number) => void;

export class FileHandle {
  private activeSessionId: string = '';
  private recognitionResult: string = "Default Text";
  private callback: AudioCallback | null = null;
  private mFileCapturer: ICapturerInterface = new FileCapturer()
  private supportedAudioTypes: Array<string> = [".pcm", ".wav", ".mp3", ".aac"];
  // 生成唯一会话ID
  private generateSessionId(): string {
    return `session_${Date.now()}_${Math.floor(Math.random() * 1000)}`;
  }

  /**
   * 创建语音识别引擎
   */
  private async createEngine() {
    const initParamsInfo: speechRecognizer.CreateEngineParams = {
      language: 'zh-CN',
      online: 1, // 使用在线识别
      extraParams: {
        locate: 'CN',
        recognizerMode: 'short' // 短语音模式
      }
    };
    try {
      speechRecognizer.createEngine(initParamsInfo, (err: BusinessError, engine: speechRecognizer.SpeechRecognitionEngine) => {
        if (err) {
          console.error("errCode: " + err.code + " errMessage: " + JSON.stringify(err.message));
        } else {
          console.info(TAG, 'createEngine is success');
          asrEngine = engine;
          asrEngine.setListener(this.setListener());
        }
      });
    } catch (error) {
      let message = (error as BusinessError).message;
      let code = (error as BusinessError).code;
      console.error(`createEngine failed, error code: ${code}, message: ${message}.`)
    }
  }

  /**
   * 创建识别监听器
   */
  private setListener(): speechRecognizer.RecognitionListener {
    return {
      onStart: (sessionId: string, eventMessage: string) => {
        this.recognitionResult = '';
        console.info(TAG, "setListener onStart sessionId: " + sessionId + "eventMessage: " + eventMessage);
      },

      onEvent: (sessionId: string, eventCode: number, eventMessage: string) => {
        console.info(TAG, "setListener onEvent sessionId: " + sessionId + "eventMessage: " + eventCode + "eventMessage: " + eventMessage);
      },

      onResult: (sessionId: string, result: speechRecognizer.SpeechRecognitionResult) => {
        // 最终结果或部分结果
        if (result.isFinal) {
          this.recognitionResult += result.result + ' ';
        }

        // 实时更新UI
        this.updatePartialResult(sessionId, result.result, result.isFinal);
        console.info('setListener onResult: ' + 'sessionId: ' + sessionId + ' isFinal: '+ result.isFinal + ' isLast: ' + result.isLast + ' result: ' + result.result);
      },

      onComplete: (sessionId: string, eventMessage: string) => {
        this.finalizeRecognition(sessionId);
        console.info(TAG, "setListener onComplete sessionId: " + sessionId + "eventMessage: " + eventMessage);
      },

      onError: (sessionId: string, errorCode: number, errorMessage: string) => {
        console.error(TAG, "setListener onError sessionId: " + sessionId + "errorCode: " + errorCode + "errorMessage: " + errorMessage);
      }
    };
  }

  /**
   * 更新部分识别结果
   */
  private updatePartialResult(sessionId: string, partialResult: string, isFinal: boolean = false) {
    if (this.callback && this.activeSessionId === sessionId) {
      const uri = `session://${sessionId}`;
      const info = NewAudioFileInfo(uri, 0, partialResult);
      // 区分中间结果和最终结果的状态
      const stage = isFinal ? FINISHED : RECORDING;
      this.callback(info, stage);
    }
  }


  /**
   * 完成识别
   */
  private finalizeRecognition(sessionId: string) {
    if (this.callback && this.activeSessionId === sessionId) {
      const uri = `session://${sessionId}`;
      const info = NewAudioFileInfo(uri, 0, this.recognitionResult.trim());
      this.callback(info, FINISHED);
      this.cleanupSession(sessionId);
    }
  }

  /**
   * 清理会话资源
   */
  private cleanupSession(sessionId: string) {
    if (asrEngine && this.activeSessionId === sessionId) {
      try {
        asrEngine.finish(sessionId);
        hilog.info(0x0000, 'ASR', `Finished session: ${sessionId}`);
      } catch (err) {
        hilog.error(0x0000, 'ASR', `Finish error: ${err.message}`);
      }

      this.activeSessionId = '';
      this.recognitionResult = '';
    }
  }

  /**
   * 停止录音识别
   */
  public async stopRecognition(sessionId: string): Promise<void> {
    try {
      if (this.mFileCapturer) {
        await this.mFileCapturer.stop();
      }

      // 通知引擎输入结束
      if (asrEngine && this.activeSessionId === sessionId) {
        asrEngine.writeAudio(this.activeSessionId, new Uint8Array(0));
      }
    } catch (err) {
      hilog.error(0x0000, 'ASR', `Stop error: ${err.message}`);
    }
  }

  /**
   * 文件选择器方法
   */
  public async openAudioPicker(): Promise<string[]> {
    let uris: string[] = [];
    try {
      const context = getContext(this);
      const audioPicker = new picker.DocumentViewPicker(context);

      const selectedFiles = await audioPicker.select({
        selectMode: picker.DocumentSelectMode.FILE,
        fileSuffixFilters: this.supportedAudioTypes,
        maxSelectNumber: 1 // 每次只允许选择一个文件
      });

      uris = selectedFiles.filter(uri => uri?.length > 0);
      console.info('AudioPicker', 'Selected files: ' + uris);
    } catch (error) {
      console.error('AudioPickerError', JSON.stringify(error as BusinessError));
    }
    return uris;
  }

  /*
  * 处理音频文件识别
  */
  public async recognizeFromFile(callback: AudioCallback): Promise<void> {

    // 1. 打开文件选择器
    const selectedFiles = await this.openAudioPicker();
    if (selectedFiles.length === 0) {
      callback(NewAudioFileInfo('', 0, '未选择文件'), FINISHED);
      return;
    }
    const fileUri = selectedFiles[0];
    const fileSize = FileUtils.getFileSize(fileUri);

    // 2. 验证文件类型
    if (!FileUtils.isSupportedAudioType(fileUri)) {
      callback(NewAudioFileInfo(fileUri, 0, '不支持的音频格式'), FINISHED);
      return;
    }

    // 3. 创建引擎
    await this.createEngine();

    // 生成新会话ID
    const sessionId = this.generateSessionId();
    this.activeSessionId = sessionId;
    this.callback = callback;

    const fileInfo = NewAudioFileInfo(fileUri, fileSize, `处理中...${fileUri}_${fileSize}`);
    callback(fileInfo, PROCESSING);

    // 6. 复制到沙箱（确保文件访问安全）
    const sandboxPath = await FileUtils.copyAudioToSandbox(fileUri);
    if (!sandboxPath) {
      callback(NewAudioFileInfo(fileUri, fileSize, '文件处理失败'+`${fileUri}`), FINISHED);
      return;
    }
    // 开始识别会话
    const audioType = this.getAudioType(sandboxPath);
    const audioParams: speechRecognizer.AudioInfo = {
      audioType: audioType,
      sampleRate: 16000,
      soundChannel: 1,
      sampleBit: 16
    };

    const startParams: speechRecognizer.StartParams = {
      sessionId: sessionId,
      audioInfo: audioParams
    };

    asrEngine.startListening(startParams);
    callback(NewAudioFileInfo(fileUri, fileSize, '识别中...'), PROCESSING);

    // 读取并发送音频数据
    let file = fileIo.openSync(fileUri,fileIo.OpenMode.READ_WRITE)
    try {
      let buf: ArrayBuffer = new ArrayBuffer(1280);
      let offset : number = 0;
      while( 1280 == fileIo.readSync(file.fd,buf,{
        offset : offset
      })) {
        let uint8Array: Uint8Array = new Uint8Array(buf);
        asrEngine.writeAudio(sessionId, uint8Array);
        await Util.countDownLatch(1);
        offset = offset + 1280;
      }

      await this.mFileCapturer.start();

      // 发送结束标志
      asrEngine.writeAudio(sessionId, new Uint8Array(0));

    } catch (err) {
      hilog.error(0x0000, 'ASR', `File recognition error: ${err.message}`);
      const fileInfo = NewAudioFileInfo('', 0, `错误: ${err.message}`);
      callback(fileInfo, FINISHED);
    } finally {
      if (null != file) {
        fileIo.closeSync(file);
      }
    }
  }

  /**
   * 根据文件扩展名获取音频类型
   */
  private getAudioType(fileUri: string): string {
    if (fileUri.endsWith('.wav')) return 'wav';
    if (fileUri.endsWith('.mp3')) return 'mp3';
    if (fileUri.endsWith('.aac')) return 'aac';
    return 'pcm'; // 默认PCM格式
  }

  /**
   * 释放引擎资源
   */
  public async releaseEngine(): Promise<void> {
    if (asrEngine) {
      try {
        // 先取消当前会话
        if (this.activeSessionId) {
          asrEngine.cancel(this.activeSessionId);
        }

        // 释放引擎
        asrEngine.shutdown();
        hilog.info(0x0000, 'ASR', 'Engine released');
      } catch (err) {
        hilog.error(0x0000, 'ASR', `Release error: ${err.message}`);
      }
    }
  }
}

export default new FileHandle();

export let NewAudioFileInfo = (uri: string, size: number = 0, ocrResult: string = '') => {
  return new cjlib.AudioFileInfo(uri, size, ocrResult);
};