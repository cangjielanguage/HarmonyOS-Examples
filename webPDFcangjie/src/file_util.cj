package webPDFcangjie;

import std.fs.File;
import std.fs.OpenOption;
import compress.zlib.*;

func saveNoteCompressed(path: String, content: String) -> Bool {
    try {
        var tempFile = File(path, OpenOption.Create(true));
        var compressStream = CompressOutputStream(tempFile, GzipFormat);
        compressStream.write(content.toByteArray());
        compressStream.flush();
        compressStream.close();
        return true;
    } catch (e: ZlibException) {
        println("压缩失败: ${e.message}");
        return false;
    }
}

func loadNoteDecompressed(path: String) -> String? {
    try {
        var file = File(path, OpenOption.Open(true, false));
        var decompressStream = DecompressInputStream(file, GzipFormat);
        var bytes = decompressStream.readAll();
        return String.fromByteArray(bytes);
    } catch (e: FileNotFoundException) {
        println("文件不存在: $path");
        return null;
    } catch (e: ZlibException) {
        println("解压失败: ${e.message}");
        return null;
    }
}