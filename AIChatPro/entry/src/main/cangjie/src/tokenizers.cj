package ohos_app_cangjie_entry
import std.fs.File
import std.fs.Path
import std.fs.Directory
import std.collection.ArrayList
import std.os.posix.creat

// c function
foreign func malloc(size: UIntNative): CPointer<Unit>
foreign func memcpy(dst:CPointer<Unit>, src:CPointer<Unit>, size: UIntNative): CPointer<Unit>
foreign func free(ptr: CPointer<Unit>): Unit

public type TokenizerHandle = CPointer<Unit>;

@C
public struct TokenizerEncodeResult {
  public var token_ids: CPointer<UInt32> = CPointer<UInt32>();
  public var len: UIntNative = 0;
}

foreign func tokenizers_new_from_str(input_cstr: CPointer<UInt8>, len: UIntNative): TokenizerHandle;
// 从json文件中读取内容，构建TokenizerHandle
// param input_cstr: 已经读取的文件内容指针
// param len: 内容长度

foreign func byte_level_bpe_tokenizers_new_from_str(
  vocab: CPointer<UInt8>,
  vocab_len: UIntNative,
  merges: CPointer<UInt8>,
  merges_len: UIntNative,
  added_tokens: CPointer<UInt8>,
  added_tokens_len: UIntNative
  ): TokenizerHandle;
// 直接传入vocab/merges/add_tokens的内容对象，来创建TokenizerHandle

foreign func tokenizers_encode(
  handle: TokenizerHandle,
  data: CPointer<UInt8>,
  len: UIntNative,
  add_special_token: Int32,
  result: CPointer<TokenizerEncodeResult>
): Unit;
// 编码：字符串转数字id

foreign func tokenizers_encode_batch(
  handle: TokenizerHandle,
  data: CPointer<CPointer<UInt8>>,
  len: CPointer<UIntNative>,
  num_seqs: UIntNative,
  add_special_token: Int32,
  result: CPointer<TokenizerEncodeResult>
): Unit;
// 批量编码

foreign func tokenizers_free_encode_results(
  results: CPointer<TokenizerEncodeResult>,
  num_seqs: UIntNative
): Unit;
// 释放编码结果所占内存

foreign func tokenizers_decode(
  handle: TokenizerHandle,
  data: CPointer<UInt32>,
  len: UIntNative,
  skip_special_token: Int32
): Unit;
// 解码, id转字符串

foreign func tokenizers_get_decode_str(
  handle: TokenizerHandle,
  data: CPointer<CPointer<UInt8>>,
  len: CPointer<UIntNative>
): Unit;
// 获取解码结果


foreign func tokenizers_free(handel: TokenizerHandle): Unit;
// 释放tokenizer


foreign func tokenizers_get_vocab_size(
  handle: TokenizerHandle,
  size: CPointer<UIntNative>
): Unit;
// 获取词表大小


foreign func tokenizers_id_to_token(
  handel: TokenizerHandle,
  id: UInt32,
  data: CPointer<CPointer<UInt8>>,
  len: CPointer<UIntNative>
): Unit;
// 转id为token

foreign func tokenizers_token_to_id(
  handele: TokenizerHandle,
  token: CPointer<UInt8>,
  len: UIntNative,
  id: CPointer<UInt32>
): Unit;
// 转token为id

public class Tokenizer {
  // 用于绑定tokenizer
  public var tokenizers_handle: TokenizerHandle;
  // 用于绑定tokenizer.json的内容
  public let tokenizer_cstr_p: CPointer<UInt8>;
  // 用于绑定tokenizer.json的内容长度
  public let tokenizer_cstr_len: UIntNative;

  public init(buffer: Array<UInt8>) {
    // load tokenizer
    this.tokenizer_cstr_len = UIntNative(buffer.size);
    this.tokenizer_cstr_p = unsafe{CPointer<UInt8>(malloc(this.tokenizer_cstr_len))}
    // 拷贝json内容到C指针数组里面
    var temp_p: CPointer<UInt8> = this.tokenizer_cstr_p;
    for (i in 0..buffer.size) {
      unsafe{
        temp_p.write(buffer[i]);
        temp_p = temp_p + 1;
      }
    }
    // 创建tokenizer
    this.tokenizers_handle = unsafe{
      tokenizers_new_from_str(
        this.tokenizer_cstr_p, this.tokenizer_cstr_len
      );
    }
  }

  public func apply_chat_template(
    messages: ArrayList<Message>,
    add_generation_prompt!: Bool = false
  ): String {
    // only support qwen
    var result_str = "";
    if (messages.size == 0) {
      return result_str;
    }
    // get system message
    match (messages[0].role) {
      case RoleType.System =>
        result_str += "<|im_start|>system\n${messages[0].content}<|im_end|>\n"
        messages.remove(0);
      case _ => ()
    }
    // muse be double size
    if (messages.size % 2 != 1) {
      throw Exception("input times - assistant times must = 1");
    }
    for (i in 0..messages.size) {
      if (i % 2 == 0) {
        result_str += "<|im_start|>user\n${messages[i].content}<|im_end|>\n"
      } else {
        result_str += "<|im_start|>assistant\n${messages[i].content}<|im_end|>\n"
      }
    }
    // add_generation_prompt
    if (add_generation_prompt) {
      result_str += "<|im_start|>assistant\n"
    }
    return result_str;
  }

  public func encode(str: String, add_special_tokens!: Bool = false): Array<UInt32> {
    let add_sepecial: Int32 = if (add_special_tokens) {1} else {0};
    // 创建一个C语言字符串
    return unsafe {
      var c_str = LibC.mallocCString(str);
      var c_result_raw = malloc(sizeOf<TokenizerEncodeResult>());
      var c_result_point = CPointer<TokenizerEncodeResult>(c_result_raw);
      tokenizers_encode(
        this.tokenizers_handle,
        c_str.getChars(),
        UIntNative(c_str.size()),
        add_sepecial,
        c_result_point
      )
      // 读取c_result
      let c_result: TokenizerEncodeResult = c_result_point.read();
      var temp_p: CPointer<UInt32> = c_result.token_ids;
      let temp_size: Int64 = Int64(c_result.len);
      // 创建一个数组，拷贝c_result到数组中
      var result_array: ArrayList<UInt32> = ArrayList<UInt32>(temp_size, {_=>0});
      for (i in 0 .. temp_size) {
        result_array.set(i, temp_p.read());
        temp_p = temp_p + 1;
      }
      // 释放C语言字符串
      LibC.free(c_str);
      // 释放c_result
      free((c_result_raw));
      // 传回result_array;
      result_array.toArray();
    }
  }

  public func decode(tokens: Array<UInt32>, skip_special_token!: Bool = false): String {
    let skip_special: Int32 = if (skip_special_token) {1} else {0};
    let data_array = unsafe {
      // 创建一个UInt32的指针来储存输入的tokens
      var tokens_size = UIntNative(tokens.size);
      var tokens_raw = malloc(tokens_size * 4);
      var tokens_point = CPointer<UInt32>(tokens_raw);
      // 拷贝数据进去
      var temp_p: CPointer<UInt32> = tokens_point;
      for (i in 0..tokens.size) {
        temp_p.write(tokens[i]);
        temp_p = temp_p + 1;
      }
      // 开始解码
      tokenizers_decode(
        this.tokenizers_handle,
        tokens_point,
        tokens_size,
        skip_special
      )
      // 获取解码结果
      var cstr_raw: CPointer<Unit> = malloc(sizeOf<CPointer<CPointer<UInt8>>>());
      var cstr_p = CPointer<CPointer<UInt8>>(cstr_raw);
      var cstr_len_raw: CPointer<Unit> = malloc(sizeOf<CPointer<UIntNative>>());
      var cstr_len_p = CPointer<UIntNative>(cstr_len_raw);
      tokenizers_get_decode_str(
        this.tokenizers_handle,
        cstr_p,
        cstr_len_p
      )
      // 将结果储存到一个UInt8数组中
      let array_len: Int64 = Int64(cstr_len_p.read());
      let cstr_p2: CPointer<UInt8> = cstr_p.read();
      var temp_p2: CPointer<UInt8> = cstr_p2;
      var result_array: ArrayList<UInt8> = ArrayList<UInt8>(array_len, {_=>0});
      for (j in 0..array_len) {
        result_array.set(j, temp_p2.read());
        temp_p2 = temp_p2 + 1;
      }
      free(cstr_len_raw);
      free(cstr_raw);
      free(tokens_raw)
      // 返回UInt8数组
      result_array.toArray()
    }
    return String.fromUtf8(data_array);
  }

  public func free() {
    unsafe {
      // println("free tokenizer finish");
      tokenizers_free(this.tokenizers_handle);
      // println("free tokenizer json content");
      free(CPointer<Unit>(this.tokenizer_cstr_p));
    }
  }

  // ~init() {}


}




