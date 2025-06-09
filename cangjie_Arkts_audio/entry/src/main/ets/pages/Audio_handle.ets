import {audio} from '@kit.AudioKit';
import { ICapturerInterface } from './ICapturerInterface'
import { speechRecognizer } from '@kit.CoreSpeechKit';
import { BusinessError } from '@kit.BasicServicesKit';
import FileCapturer from './FileCapturer';
import { fileIo } from '@kit.CoreFileKit';
import AudioCapturer from './AudioCapturer'
import { AudioFileInfo,CustomLib  } from 'libark_interop_api.so'
import { requireCJLib } from 'libark_interop_loader.so'
import { hilog } from "@kit.PerformanceAnalysisKit";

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

export class AudioHandle {
  private activeSessionId: string = '';
  private recognitionResult: string = "Default Text";
  private callback: AudioCallback | null = null;
  private mAudioCapturer: ICapturerInterface = new AudioCapturer();
  private currentState: 'idle' | 'recording' | 'processing' | 'error' = 'idle';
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
        this.handleRecognitionError(sessionId, errorMessage, errorCode);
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
  * 处理识别错误
  */
  private handleRecognitionError(sessionId: string, errorMessage: string, errorCode: number) {
    if (this.callback && this.activeSessionId === sessionId) {
      const uri = `session://${sessionId}`;
      const info = NewAudioFileInfo(uri, 0, `Error[${errorCode}]: ${errorMessage}`);
      this.callback(info, FINISHED);
      this.cleanupSession(sessionId);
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
  * 开始实时录音识别
  */
  public async startRecording(callback: AudioCallback): Promise<string> {
    try {
      await this.createEngine();

      // 生成新会话ID
      this.activeSessionId = this.generateSessionId();
      this.callback = callback;

      // 设置识别参数
      const audioParams: speechRecognizer.AudioInfo = {
        audioType: 'pcm',
        sampleRate: 16000,
        soundChannel: 1,
        sampleBit: 16
      };

      const extraParams: Record<string, Object> = {
        "recognitionMode": 0, // 流式识别
        "vadBegin": 2000, // 开始静音检测时间(ms)
        "vadEnd": 3000,   // 结束静音检测时间(ms)
        "maxAudioDuration": 60000 // 最大音频时长(ms)
      };

      const startParams: speechRecognizer.StartParams = {
        sessionId: this.activeSessionId,
        audioInfo: audioParams,
        extraParams: extraParams
      };

      // 开始识别会话
      asrEngine.startListening(startParams);

      // 初始化音频采集器
      let data: ArrayBuffer;
      console.info(TAG, 'create capture success');
      this.mAudioCapturer.init((dataBuffer: ArrayBuffer) => {
        console.info(TAG, 'start write');
        console.info(TAG, 'ArrayBuffer ' + JSON.stringify(dataBuffer));
        data = dataBuffer
        let uint8Array: Uint8Array = new Uint8Array(data);
        console.info(TAG, 'ArrayBuffer uint8Array ' + JSON.stringify(uint8Array));

        asrEngine.writeAudio(this.activeSessionId, uint8Array);
      });

      // 开始录音
      await this.mAudioCapturer.start();
      await this.mAudioCapturer.release();
      // 通知开始录音
      const uri = `session://${this.activeSessionId}`;
      callback(NewAudioFileInfo(uri, 0, '正在录音...'), RECORDING);

      return this.activeSessionId;
    } catch (err) {
      hilog.error(0x0000, 'ASR', `Start error: ${err.message}`);
      return ''
    }
  }

  /**
  * 停止录音识别
  */
  public async stopRecognition(sessionId: string): Promise<void> {
    try {
      if (this.mAudioCapturer) {
        await this.mAudioCapturer.stop();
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
  * 处理音频文件识别（符合文档要求）
  public async recognizeFromFile(fileUri: string, callback: AudioCallback): Promise<void> {
    try {

      await this.createEngine();

      // 生成新会话ID
      const sessionId = this.generateSessionId();
      this.activeSessionId = sessionId;
      this.callback = callback;

      // 获取文件信息
      const fileSize = FileUtils.getFileSize(fileUri);
      const fileInfo = NewAudioFileInfo(fileUri, fileSize, '处理中...');
      callback(fileInfo, PROCESSING);

      // 开始识别会话
      const audioType = this.getAudioType(fileUri);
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

      // 读取并发送音频数据（按文档要求）
      const buffer = await FileUtils.readFile(fileUri);
      const uint8Array = new Uint8Array(buffer);

      // 按1280字节分块发送
      const chunkSize = 1280;
      for (let i = 0; i < uint8Array.length; i += chunkSize) {
        const chunkEnd = Math.min(i + chunkSize, uint8Array.length);
        const chunk = uint8Array.slice(i, chunkEnd);

        // 确保块大小符合要求
        if (chunk.length > 0) {
          asrEngine.writeAudio(sessionId, chunk);
        }

        // 更新进度
        const progress = Math.floor((i / uint8Array.length) * 100);
        callback(fileInfo, PROCESSING);
      }

      // 发送结束标志
      asrEngine.writeAudio(sessionId, new Uint8Array(0));

    } catch (err) {
      hilog.error(0x0000, 'ASR', `File recognition error: ${err.message}`);
      const fileInfo = NewAudioFileInfo(fileUri, 0, `错误: ${err.message}`);
      callback(fileInfo, FINISHED);
    }
  }
   */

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

export default new AudioHandle();

export let NewAudioFileInfo = (uri: string, size: number = 0, ocrResult: string = '') => {
    return new cjlib.AudioFileInfo(uri, size, ocrResult);
};