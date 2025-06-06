export declare class AudioFileInfo {
}

export declare interface CustomLib {
    AudioFileInfo: {new (uri: string, size: number, AudioResult: string): AudioFileInfo}
    setListener(fn: (funcArg0: AudioFileInfo) => void): void
    getString(fn: string): void
    initial(fn: (funcArg0: string) => void): void
}