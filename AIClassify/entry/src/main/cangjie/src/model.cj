package ohos_app_cangjie_entry

import ohos.hilog.Hilog
// custom import
import ohos_app_cangjie_entry.common.CommonConstants
import ohos_app_cangjie_entry.mindspore.*;
// other import
import std.random.Random
import std.math.round
import std.collection.ArrayList
import std.collection.HashSet

// c function
foreign func malloc(size: UIntNative): CPointer<Unit>
foreign func memcpy(dst:CPointer<Unit>, src:CPointer<Unit>, size: UIntNative): CPointer<Unit>
foreign func free(ptr: CPointer<Unit>): Unit


// 模型推理结果
// enum InferenceStatus {
//   Failed | Success | NotLoadModel
// }


public class Model {
  // 计算单通道图片面积
  private let image_area = Int64(CommonConstants.MODEL_INPUT_HEIGHT) * Int64(CommonConstants.MODEL_INPUT_WIDTH);
  // 准备读取模型的指针
  private var p_model_buffer: CPointer<UInt8> = CPointer<UInt8>();
  private var model_buffer_size: UIntNative = 0;
  // ==== 准备输入数据，[1, w, h, c]; c=3 ===
  // 输入数据个数
  private let input_buffer_size = UIntNative(this.image_area * 3);
  // 输入数据字节数
  private let input_buffer_bytes = this.input_buffer_size * 4;
  // 输入数据void指针
  private var p_input_unit_buffer: CPointer<Unit> = CPointer<Unit>();
  // 输入数据float32指针
  private var p_input_buffer: CPointer<Float32> = CPointer<Float32>();

  

  // 准备一个空模型，等编译的时候再初始化
  private var model: OH_AI_ModelHandle = OH_AI_ModelHandle();

  // 模型总的输入/输出指针
  private var inputs: OH_AI_TensorHandleArray = OH_AI_TensorHandleArray();
  private var outputs: OH_AI_TensorHandleArray = OH_AI_TensorHandleArray();
  private var p_outputs: CPointer<OH_AI_TensorHandleArray> = unsafe{
    CPointer<OH_AI_TensorHandleArray>(
         malloc(sizeOf<OH_AI_TensorHandleArray>())
    )
  };

  func malloc_input_buffer() {
    // 给输入数据分配内存 sizeOf(float32) = 4
    Hilog.info(0, "malloc", "===== malloc input output buffer =====")
    this.p_input_unit_buffer = unsafe {malloc(this.input_buffer_bytes)};
    this.p_input_buffer = unsafe {CPointer<Float32>(this.p_input_unit_buffer)};
  }

  func free_input_buffer() {
    // 释放输入数据的内存
    Hilog.info(0, "free", "===== free input buffer begin =====")
    if (!this.p_input_unit_buffer.isNull()) {
      unsafe {free(this.p_input_unit_buffer)};
    }
    Hilog.info(0, "free", "===== free input buffer finish =====")
  }

  func is_empty_model(): Bool {
    return this.model.isNull();
  }

  func load_model_buffer():Bool {
    // 读取模型，然后将其拷贝给C指针
    Hilog.info(0, "load_model", "==== Begin load Model =====");
    let stage_context = getStageContext(get_context());
    let resource_manager = ResourceManager.getResourceManager(stage_context);
    try {
      let model_buffer = resource_manager.getRawFileContent("mobilenetv2.ms");
      let model_size = model_buffer.size;
      this.model_buffer_size = UIntNative(model_buffer.size);
      this.p_model_buffer = unsafe {CPointer<UInt8>(malloc(this.model_buffer_size))};
      // 给数组指向的指针赋值，需要一个临时指针
      var temp_p: CPointer<UInt8> = this.p_model_buffer;
      // 开始给数组批量赋值
      for (i in 0..model_size) {
        unsafe {
          temp_p.write(model_buffer[i]);
          temp_p = temp_p + 1;
        }
      }
      Hilog.info(0, "load_model", "==== model buffer size: ${model_buffer.size} =====");
      return true;
    }
    catch(e: Exception) {
      Hilog.error(0, "load_model", "===== load model error, message: ${e.message}");
      // return Array<UInt8>();
      return false;
    }
  }

  func build_model(): Bool {
    // === try build model with mindspore ===
    Hilog.info(0, "create context", "=== create context ===");
    var context: OH_AI_ContextHandle = oh_ai_context_create();
    if (context.isNull()) {
      Hilog.error(0, "context create", "===== MS_LITE_ERR: Create MSLite context failed.===== \n");
      return false;
    }
    Hilog.info(0, "create context", "=== context create ok ===");
    // 优先使用NNRT推理。
    // 这里利用查找到的第一个ACCELERATORS类别的NNRT硬件，来创建nnrt设备信息，并设置硬件使用高性能模式推理。还可以通过如：OH_AI_GetAllNNRTDeviceDescs()接口获取当前环境中所有NNRT硬件的描述信息，按设备名、类型等信息查找，找到某一具体设备作为NNRT推理硬件。
    // Hilog.info(0, "create context", "=== create npu device info ===");
    // let nnrt_device_info: OH_AI_DeviceInfoHandle = oh_ai_create_nnrt_device_info_by_type(
    //   OH_AI_NNRTDeviceTypeEnum.OH_AI_NNRTDEVICE_ACCELERATOR
    // );
    // var nnrt_device_info: OH_AI_DeviceInfoHandle = oh_ai_device_info_create(
    //   OH_AI_DeviceTypeEnum.OH_AI_DEVICETYPE_NNRT
    // );
    // if (nnrt_device_info.isNull()) {
    //   Hilog.error(0, "npu_info create", "===== MS_LITE_ERR: OH_AI_DeviceInfoCreate failed.===== \n");
    //   oh_ai_context_destroy(context)
    //   return false;
    // }
    // oh_ai_device_info_set_performance_mode(nnrt_device_info, OH_AI_PerformanceModeEnum.OH_AI_PERFORMANCE_HIGH);
    // oh_ai_context_add_device_info(context, nnrt_device_info);
    Hilog.info(0, "create context", "=== create cpu device info ===");
    // 开始2个CPU线程，并设置大核优先（如果使用NPU，则注释下面的2行）
    oh_ai_context_set_threadnum(context, 2);
    oh_ai_context_set_thread_affinity_mode(context, 1)
    var cpu_info: OH_AI_DeviceInfoHandle = oh_ai_device_info_create(OH_AI_DeviceTypeEnum.OH_AI_DEVICETYPE_CPU);
    if (cpu_info.isNull()) {
      // 释放context
      oh_ai_context_destroy(context)
      Hilog.error(0, "cpu_info create", "===== MS_LITE_ERR: Create CPU Info failed.===== \n");
      return false;
    }
    Hilog.info(0, "create context", "=== cpu_info enable fp16 ===");
    oh_ai_device_info_set_enable_fp16(cpu_info, true)
    Hilog.info(0, "create context", "=== bind cpu info to context ===");
    oh_ai_context_add_device_info(context, cpu_info);
    Hilog.info(0, "create context", "=== create empty model ===");
    this.model = oh_ai_model_create();
    if (this.model.isNull()) {
      // 释放context
      oh_ai_context_destroy(context)
      Hilog.error(0, "create model", "===== MS_LITE_ERR: create model failed.===== \n");
      return false;
    }
    Hilog.info(0, "build_model", "=== begin build model ===");
    let status: OH_AI_Status = oh_ai_model_build(
      model,
      CPointer<Unit>(this.p_model_buffer),
      UIntNative(this.model_buffer_size),
      OH_AI_ModelTypeEnum.OH_AI_MODELTYPE_MINDIR,
      context
    );
    if (status != OH_AI_StatusEnum.OH_AI_STATUS_SUCCESS) {
     // 此时context已经到模型中，如果失败，则需要释放模型，context会随着模型一起释放
     oh_ai_model_destroy(this.model);
     let error_msg = OH_AI_StatusEnum.get_error_message(status);
     Hilog.error(0, "build model", "===== MS_LITE_ERR: model failed, code = ${status}, error_msg = ${error_msg}.===== \n");
     return false;
    }
    Hilog.info(0, "build_model", "=== MS_LITE_INFO: model build sucess ===");
    return true;
  }

  func destory_model_buffer() {
    // 释放模型占用的C指针
    Hilog.info(0, "load_model", "==== model destory model buffer begin =====");
    if (!this.model.isNull()) {
      oh_ai_model_destroy(this.model);
    }
    Hilog.info(0, "load_model", "==== model destory model buffer finish =====");
  }

  func preprocess(input_uint8_buffer: Array<UInt8>) {
    // 处理图片，丢弃第四通道, 此时数据格式[H, W, C]
    // 新的图片数组使用fp32的数据格式，和上面的UInt8有所不同，并且这个图片就是三通道了，因为模型只支持三通道图片输入
    // var index: Int64 = 0;
    var i: Int64 = 0;
    var item1: Float32 = 0.0;
    var item2: Float32 = 0.0;
    var item3: Float32 = 0.0;
    var p: CPointer<Float32> = this.p_input_buffer;
    while (i < input_uint8_buffer.size) {
      // 在第四通道，对前3通道的数据做处理
      if ((i + 1) % 4 == 0) {
        // channel 1: Blue
        item1 = Float32(
          (
            Float64(input_uint8_buffer[i - 3]) / Float64(CommonConstants.RGB_MAX_VALUE) - CommonConstants.MEANS[0]
          ) / CommonConstants.STDS[0]
        );
        unsafe {p.write(item1); p += 1};
        // channel 2: Green
        item2 = Float32(
          (
            Float64(input_uint8_buffer[i - 2]) / Float64(CommonConstants.RGB_MAX_VALUE) - CommonConstants.MEANS[1]
          ) / CommonConstants.STDS[1]
        );
        unsafe {p.write(item2); p += 1};
        // channel 3: Red
        item3 = Float32(
          (
            Float64(input_uint8_buffer[i - 1]) / Float64(CommonConstants.RGB_MAX_VALUE) - CommonConstants.MEANS[2]
          ) / CommonConstants.STDS[2]
        );
        unsafe {p.write(item2); p += 1};
        // index += 3;
      }
      i++;
    }
    // todo: 应该还缺一个BGR->RGB，以及[NHWC]转[NCHW]数据过程，原版示例没有看到，后面补上
    // 打印前20的数据
    var print_str = "";
    var temp_i = 0;
    var input_item: Float32 = 0.0;
    var p_input: CPointer<Float32> = this.p_input_buffer;
    while(temp_i < 20) {
      input_item = unsafe{p_input.read()};
      unsafe{p_input = p_input + 1};
      print_str += ' ' + "${input_item}";
      temp_i ++;
    }
    Hilog.info(0, "pirint_data","===== MS_LITE_LOG: float32View data: ${print_str} =====");
  }

  func bind_io(): Bool {
    // 绑定模型输入输出
    this.inputs = oh_ai_model_get_inputs(model);
    if (inputs.handle_list.isNull()) {
      Hilog.error(0, "get_inputs", "===== OH_AI_ModelGetInputs handle failed, ret: ===== \n");
      oh_ai_model_destroy(this.model);
      return false;
    }
    Hilog.info(0, "get_inputs", "===== MS_LITE_LOG: model inputs handle number = ${inputs.handle_num}. ====\n");
    // 获取第一个输入，相当于input.handle_list[0]
    let first_input: OH_AI_TensorHandle = unsafe {this.inputs.handle_list.read()};
    // 复用用户输入数据, 减少一次数据拷贝
    // let input_status: OH_AI_Status = oh_ai_tensor_set_user_data(
    //   first_input,
    //   this.p_input_unit_buffer,
    //   this.input_buffer_bytes
    // );
    // if (input_status != OH_AI_StatusEnum.OH_AI_STATUS_SUCCESS) {
    //   Hilog.error(0, "set_inputs", "===== OH_AI_Model set inputs failed, code: ${input_status} ===== \n");
    //   oh_ai_model_destroy(this.model);
    //   return false;
    // }
    // 设置用户输入数据的句柄，和上面一样的效果，可以减少数据拷贝，并且释放模型的时候同样是自动释放
    oh_ai_tensor_set_data(first_input, this.p_input_unit_buffer);
    Hilog.info(0, "get_inputs", "===== MS_LITE_LOG: set model inputs success. ====\n");
    if (this.inputs.handle_num != 1) {
      Hilog.error(0, "get_inputs", "===== input handle_num is not 1, will exit =====")
      oh_ai_model_destroy(this.model);
      return false;
    }
    // 获取输出数据
    this.outputs = oh_ai_model_get_outputs(model);
    if (this.outputs.handle_list.isNull()) {
      Hilog.error(0, "get_outputs", "===== OH_AI_ModelGetouts handle failed, ret: ===== \n");
      oh_ai_model_destroy(this.model);
      return false;
    }
    if (this.outputs.handle_num != 1) {
      Hilog.error(0, "get_outputs", "===== output handle_num is not 1, will exit =====")
      oh_ai_model_destroy(this.model);
      return false;
    }
    Hilog.info(0, "get_outputs", "===== MS_LITE_LOG: model outputs handle number = ${this.inputs.handle_num}. ====\n");
    // 由于推理的时候，outputs这边传入的是指针，所以还需要求outputs指针所在地址
    // 创建一个绑定输出结构体的指针,
    unsafe{this.p_outputs.write(this.outputs)};
    return true;
  }

  public func postprocess(outputs_array: VArray<Float32, $500>): (Float32, Array<Int64>, Array<Int64>) {
    var max_value: Float32 = 0.0;
    let max_value_array: Array<Int64> = Array<Int64>(5, {_:Int64 => 0});
    let max_index_array: Array<Int64> = Array<Int64>(5, {_: Int64 => 0});
    // 后处理
    // 记录已经添加过的最大索引
    var has_seem_index: HashSet<Int64> = HashSet<Int64>();
    // var max_value: Float32 = 0.0;
    var max_index: Int64 = 0;
    // 取前5个概率最高的
    for (x in 0..5) {
       max_value = outputs_array[0];
       max_index = 0;
       for (j in 1..CommonConstants.LABELS_NAME_MAP.size) {
         if(outputs_array[j] > max_value && !has_seem_index.contains(j)) {
           max_value = outputs_array[j];
           max_index = j;
           has_seem_index.put(j);
         }
       }
       // 将最大值添加进数组,顺便放大 CommonConstants.TEN_THOUSAND，即1万倍，后面再除回来。
       max_value_array[x] = Int64(round(max_value * Float32(CommonConstants.TEN_THOUSAND)))
       max_index_array[x] = max_index;
    }
    Hilog.info(0, "model_infer","===== MS_LITE_LOG: max_index_array.size = ${max_index_array.size} =====");
    Hilog.info(0, "model_infer","===== MS_LITE_LOG: max_value_array.size = ${max_value_array.size} =====");
    Hilog.info(0, "model_infer","===== MS_LITE_LOG: ALL finish =====");
    return (max_value, max_value_array, max_index_array)
  }

  public func model_prepare() {
    // 一些准备工作: 可以将该函数放到主函数，有智能提示
    // 准备输入buffer
    this.malloc_input_buffer();
    // 导入模型buffer
    this.load_model_buffer();
    // 编译模型
    this.build_model()
    // 绑定输入输出
    this.bind_io();
  }

  public func inference(image_buffer: Array<UInt8>): (Float32, Array<Int64>, Array<Int64>) {
    // 执行模型推理
    // 返回1：max_value  排行第一的最大概率
    // 返回2：max_value_array  排行前5的概率值
    // 返回3：max_index_array  排行前5的索引值
    // 对图片预处理
    this.preprocess(image_buffer);
    var max_value: Float32 = 0.0;
    let max_value_array: Array<Int64> = Array<Int64>(5, {_:Int64 => 0});
    let max_index_array: Array<Int64> = Array<Int64>(5, {_: Int64 => 0});
    // 新办法：直接bind C库来执行模型推理过程
    if (this.model.isNull()) {
      Hilog.error(0, "model_inference", "===== model is null, skip =====");
      return (max_value, max_value_array.toArray(), max_index_array.toArray());
    }
    // 执行模型推理
    let before_fun = CPointer<Unit>();
    let after_fun = CPointer<Unit>();
    let model_infer_result: OH_AI_Status = oh_ai_model_predict(
      this.model, this.inputs, this.p_outputs, before_fun, after_fun
    );
    if (model_infer_result != OH_AI_StatusEnum.OH_AI_STATUS_SUCCESS) {
      let error_msg = OH_AI_StatusEnum.get_error_message(model_infer_result);
      Hilog.error(
        0,
        "model_infer",
        "===== OH_AI_Model model infer failed, code: ${model_infer_result}, error_msg = ${error_msg} ===== \n"
      );
      // 释放绑定输出的指针
      unsafe{free(CPointer<Unit>(p_outputs))};
      return (max_value, max_value_array, max_index_array);
    } else {
      Hilog.info(0, "model_infer","===== MS_LITE_LOG: model infer finish =====");
      // 如果模型执行成功
      // 先拷贝一份输出数据
      let first_output_handle = unsafe{this.outputs.handle_list.read()};
      let p_first_output: CPointer<Unit> = oh_ai_tensor_get_data(first_output_handle);
      if (p_first_output.isNull()) {
        Hilog.error(0, "get_outputs", "===== OH_AI_Model model get outputs failed ===== \n");
      }
      var outputs_array: VArray<Float32, $500> = VArray<Float32, $500>({_: Int64 => 0.0});
      var p_temp_output: CPointer<Float32> = unsafe{CPointer<Float32>(p_first_output)};
      for (ii in 0..outputs_array.size) {
        outputs_array[ii] = unsafe{p_temp_output.read()};
        unsafe{p_temp_output = p_temp_output + 1};
      }
      Hilog.info(0, "copy output", "===== copy output data to array ok =====");
      // 对识别结果进行后处理
      return postprocess(outputs_array);
    }
  }

  public func free() {
    this.destory_model_buffer();
    // 已经将input_buffer的句柄交给model，所以释放模型的时候同样释放输入数据，下面的代码可以省略了。
    // this.free_input_buffer();
    // 释放绑定输出的指针(这个结尾再释放)
    unsafe{free(CPointer<Unit>(this.p_outputs))};
  }
  
}