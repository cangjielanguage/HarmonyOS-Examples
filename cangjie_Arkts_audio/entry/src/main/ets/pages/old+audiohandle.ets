import {audio} from '@kit.AudioKit';
import { ICapturerInterface } from './ICapturerInterface'
import { speechRecognizer } from '@kit.CoreSpeechKit';
import { BusinessError } from '@kit.BasicServicesKit';
import FileCapturer from './FileCapturer';
import { fileIo } from '@kit.CoreFileKit';
import AudioCapturer from './AudioCapturer'
import { promptAction } from '@kit.ArkUI';
import { CJHybridComponentV2 } from 'cjhybridview';
import { CustomLib } from 'libark_interop_api.so'
import { requireCJLib } from 'libark_interop_loader.so'

export let cjlib = requireCJLib("libohos_app_cangjie_entry.so") as CustomLib

const TAG: string = 'AsrDemo';
let asrEngine: speechRecognizer.SpeechRecognitionEngine;

export class Audio_handle {
  private  createCount: number = 0;
  private  result: boolean = false;
  private  string = "";
  private  sessionId: string = "123456";
  private  sessionId2: string = "1234567";
  public  generatedText: string = "Default Text";
  private mFileCapturer: ICapturerInterface = new FileCapturer();
  private mAudioCapturer: ICapturerInterface = new AudioCapturer();

  // Create an engine, which is returned in callback mode.
  public async createByCallback() {
    // Setting Engine Creation Parameters
    let extraParam: Record<string, Object> = { "locate": "CN", "recognizerMode": "short" };
    let initParamsInfo: speechRecognizer.CreateEngineParams = {
      language: 'zh-CN',
      online: 1,
      extraParams: extraParam
    };

    try {
      // Invoke the createEngine method.
      speechRecognizer.createEngine(initParamsInfo, (err: BusinessError, speechRecognitionEngine: speechRecognizer.SpeechRecognitionEngine) => {
        if (!err) {
          console.info(TAG, 'createEngine is success');
          // Receive an instance of the creation engine
          asrEngine = speechRecognitionEngine;
        } else {
          console.error("errCode: " + err.code + " errMessage: " + JSON.stringify(err.message));
        }
      });
    } catch (error) {
      let message = (error as BusinessError).message;
      let code = (error as BusinessError).code;
      console.error(`createEngine failed, error code: ${code}, message: ${message}.`)
    }
  }

  // Recording to text
  public async startRecording() {
    this.setListener();
    // Set the parameters related to the start of identification.
    let audioParam: speechRecognizer.AudioInfo = { audioType: 'pcm', sampleRate: 16000, soundChannel: 1, sampleBit: 16 }
    let extraParam: Record<string, Object> = {
      "recognitionMode": 0,
      "vadBegin": 2000,
      "vadEnd": 3000,
      "maxAudioDuration": 20000
    }
    let recognizerParams: speechRecognizer.StartParams = {
      sessionId: this.sessionId,
      audioInfo: audioParam,
      extraParams: extraParam
    }
    // Invoke the start recognition method.
    console.info(TAG, 'startListening start');
    asrEngine.startListening(recognizerParams);

    // Recording Obtaining Audio
    let data: ArrayBuffer;
    this.mFileCapturer = this.mAudioCapturer;
    console.info(TAG, 'create capture success');
    this.mFileCapturer.init((dataBuffer: ArrayBuffer) => {
      console.info(TAG, 'start write');
      console.info(TAG, 'ArrayBuffer ' + JSON.stringify(dataBuffer));
      data = dataBuffer
      let uint8Array: Uint8Array = new Uint8Array(data);
      console.info(TAG, 'ArrayBuffer uint8Array ' + JSON.stringify(uint8Array));
      // Writing Audio Streams
      asrEngine.writeAudio(this.sessionId, uint8Array);
    });

  };

  // Audio to text
  public async writeAudio() {
    this.setListener();
    // Set the parameters related to the start of identification.
    let audioParam: speechRecognizer.AudioInfo = { audioType: 'pcm', sampleRate: 16000, soundChannel: 1, sampleBit: 16 }
    let recognizerParams: speechRecognizer.StartParams = {
      sessionId: this.sessionId2,
      audioInfo: audioParam
    }
    // Invoke the start recognition method.
    asrEngine.startListening(recognizerParams);

    // Get Audio from File
    let data: ArrayBuffer;
    let ctx = getContext(this);
    let filenames: string[] = fileIo.listFileSync(ctx.resourceDir);
    if (filenames.length <= 0) {
      console.error('length is null');
      return;
    }
    let filePath: string = ctx.resourceDir + '/' + filenames[0];
    (this.mFileCapturer as FileCapturer).setFilePath(filePath);
    this.mFileCapturer.init((dataBuffer: ArrayBuffer) => {
      data = dataBuffer
      let uint8Array: Uint8Array = new Uint8Array(data);
      asrEngine.writeAudio(this.sessionId2, uint8Array);
    });
    await this.mFileCapturer.start();
    await this.mFileCapturer.release();
  }

  // Setting callbacks
  private setListener() {
    // Creating a Callback Object
    let setListener: speechRecognizer.RecognitionListener = {
      // Callback for successful recognition start
      onStart: (sessionId: string, eventMessage: string) => {
        this.generatedText = '';
        console.info(TAG, "setListener onStart sessionId: " + sessionId + "eventMessage: " + eventMessage);
      },
      // Event callback
      onEvent(sessionId: string, eventCode: number, eventMessage: string) {
        console.info(TAG, "setListener onEvent sessionId: " + sessionId + "eventMessage: " + eventCode + "eventMessage: " + eventMessage);
      },
      // Identification result callback, including intermediate results and final results.
      onResult: (sessionId: string, res: speechRecognizer.SpeechRecognitionResult) => {
        let isFinal: boolean = res.isFinal;
        let isLast: boolean = res.isLast;
        let result: string = res.result;
        this.generatedText = result;
        cjlib.getString(res.result);
        console.info('setListener onResult: ' + 'sessionId: ' + sessionId + ' isFinal: ' + isFinal + ' isLast: ' + isLast + ' result: ' + result);
      },
      // Recognition completion callback
      onComplete(sessionId: string, eventMessage: string) {
        console.info(TAG, "setListener onComplete sessionId: " + sessionId + "eventMessage: " + eventMessage);
      },
      // Error callback. The error code is returned by this method.
      onError(sessionId: string, errorCode: number, errorMessage: string) {
        console.error(TAG, "setListener onError sessionId: " + sessionId + "errorCode: " + errorCode + "errorMessage: " + errorMessage);
      }
    }
    // Invoke the callback method.
    asrEngine.setListener(setListener);
  };
}

export default new Audio_handle()