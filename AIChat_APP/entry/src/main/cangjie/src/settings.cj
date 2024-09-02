/**
 * Created on 31/8/2024
 */
package ohos_app_cangjie_entry
internal import ohos.component.Blank
internal import ohos.component.Checkbox
internal import ohos.component.Slider
internal import ohos.component.SliderChangeMode
internal import ohos.preferences.*;
import ohos.state_macro_manage.Entry
import ohos.state_macro_manage.Component
import ohos.state_macro_manage.State
import ohos.state_macro_manage.r
import ohos.state_macro_manage.Builder
import ohos.router.Router
import ohos.component.InputType
import std.convert.Parsable
import std.format.Formatter

public func getContext(): CPointer<Unit> {
    return getStageContext(gloabl_context.getOrThrow())
}


@Entry
@Component
class Settings {
    @State
    var model: String = "";
    @State
    var api_key: String = "";
    @State
    var base_url: String = "";
    @State
    var system_prompt: String = "You are a helpful assistant.";
    @State
    var max_tokens: Int64 = 2000; // qwen-max only suport 2000 output
    
    @State
    var temperature: Float64 = 0.7;
    @State
    var top_p: Float64 = 1.0
    @State
    var stream: Bool = true;

    // excute before build
    protected func aboutToAppear() {
			var my_preference = Preferences.getPreferences(getContext(), "save")
      // model
      if (my_preference.has("model")) {
				match(my_preference.get("model", ValueType.string(""))) {
          case ValueType.string(temp_str) => this.model = temp_str;
          case _ => ()
				}
      }
      // api_key
      if (my_preference.has("api_key")) {
				match(my_preference.get("api_key", ValueType.string(""))) {
          case ValueType.string(temp_str) => this.api_key = temp_str;
          case _ => ()
				}
      }
      // base_url
      if (my_preference.has("base_url")) {
				match(my_preference.get("base_url", ValueType.string(""))) {
          case ValueType.string(temp_str) => this.base_url = temp_str;
          case _ => ()
				}
      }
      // system_prompt
      if (my_preference.has("system_prompt")) {
				match(my_preference.get("system_prompt", ValueType.string(""))) {
          case ValueType.string(temp_str) => if (temp_str.size > 0){this.system_prompt = temp_str;}
          case _ => ()
				}
      }
      // max_tokens
      if (my_preference.has("max_tokens")) {
				match(my_preference.get("max_tokens", ValueType.integer(0))) {
          case ValueType.integer(temp_int) => this.max_tokens = temp_int;
          case _ => ()
				}
      }
      // temperature
      if (my_preference.has("temperature")) {
				match(my_preference.get("temperature", ValueType.double(0.0))) {
          case ValueType.double(temp_float) => this.temperature = temp_float;
          case _ => ()
				}
      }
      // top_p
      if (my_preference.has("top_p")) {
				match(my_preference.get("top_p", ValueType.double(0.0))) {
          case ValueType.double(temp_float) => this.top_p = temp_float;
          case _ => ()
				}
      }
      // stream
      if (my_preference.has("stream")) {
				match(my_preference.get("stream", ValueType.bool(false))) {
          case ValueType.bool(temp_bool) => this.stream = temp_bool;
          case _ => ()
				}
      }
    }

    protected func onPageShow() {

    }

    func build() {
			 Column {
         Text(@r(app.string.setting)).fontSize(30).fontWeight(FontWeight.Bold)
         // model
         Text(@r(app.string.model)).fontSize(24).textAlign(TextAlign.Start).align(Alignment.Start)
         TextInput(text: this.model)
           .placeholderColor(Color.GRAY)
           .setType(InputType.Normal)
           .caretColor(Color.BLUE)
           .height(50)
           .fontSize(24)
           .fontColor(Color.BLACK)
           .borderRadius(10)
           .padding(left: 20)
           .borderRadius(6.fp)
			     .margin(left: 10, right: 10)
           .onChange({temp_str: String => this.model = temp_str})
         // api_key
         Text(@r(app.string.api_key)).fontSize(24).textAlign(TextAlign.Start).align(Alignment.Start)
         TextInput(text: this.api_key)
           .placeholderColor(Color.GRAY)
           .setType(InputType.Password)
           .caretColor(Color.BLUE)
           .height(50)
           .fontSize(24)
           .fontColor(Color.BLACK)
           .borderRadius(10)
           .padding(left: 20)
           .borderRadius(6.fp)
			     .margin(left: 10, right: 10)
           .onChange({temp_str: String => this.api_key = temp_str})
         // base_url
         Text(@r(app.string.base_url)).fontSize(24).textAlign(TextAlign.Start).align(Alignment.Start)
         TextArea(text: this.base_url)
           .placeholderColor(Color.GRAY)
           .caretColor(Color.BLUE)
           .height(80)
           .fontSize(24)
           .fontColor(Color.BLACK)
           .borderRadius(10)
           .align(Alignment.Center)
           .padding(left: 20)
           .borderRadius(6.fp)
			     .margin(left: 10, right: 10)
           .onChange({temp_str: String => this.base_url = temp_str})
         // system_prompt
         Text(@r(app.string.system_prompt)).fontSize(24).textAlign(TextAlign.Start).align(Alignment.Start)
         TextArea(text: this.system_prompt)
           .placeholderColor(Color.GRAY)
           .caretColor(Color.BLUE)
           .fontSize(24)
           .fontColor(Color.BLACK)
           .borderRadius(10)
           .padding(left: 20)
           .borderRadius(6.fp)
			     .margin(left: 10, right: 10)
           .onChange({temp_str: String => this.system_prompt = temp_str})
         // other model configure
         Text(" ")
         Text(@r(app.string.model_generator_configure)).fontSize(30).fontWeight(FontWeight.Bold)
         // max_tokens
         Row {
           Text(@r(app.string.max_tokens)).fontSize(24).textAlign(TextAlign.Start).align(Alignment.Start)
           TextInput(text: "${this.max_tokens}")
             .placeholderColor(Color.GRAY)
             .caretColor(Color.BLUE)
             .fontSize(24)
             .fontColor(Color.BLACK)
             .width(120)
             .borderRadius(10)
             .borderRadius(6.fp)
			       .margin(left: 10, right: 10)
             .onChange({temp_str: String => this.max_tokens = Int64.parse(temp_str)})
         }.margin(left: 10, right: 10)

         // temperature
         Row {
          Text(@r(app.string.temperature)).fontSize(24).textAlign(TextAlign.Start).align(Alignment.Start)
          Text("${this.temperature}")
         }
         Row {
          Slider(
             value: this.temperature,
             min: 0.0,
             max: 2.0,
             step: 0.1
          ).onChange({value: Float64, _: SliderChangeMode => this.temperature = value;})
         }
         // top_p
         Row {
          Text(@r(app.string.top_p)).fontSize(24).textAlign(TextAlign.Start).align(Alignment.Start)
          Text(" ${this.top_p}")
         }
         Row {
          Slider(
             value: this.top_p,
             min: 0.0,
             max: 1.0,
             step: 0.05
          ).onChange({value: Float64, _: SliderChangeMode => this.top_p = value;})
         }
         // stream
         Row {
            Text(@r(app.string.stream)).fontSize(24).textAlign(TextAlign.Start).align(Alignment.Start)
						Checkbox().select(this.stream).onChange({item: Bool => this.stream = item;})
         }
         // button
         Row {
            Button(@r(app.string.back))
              .margin(left: 10)
              .shape(ShapeType.Normal)
			  		  .height(40)
			  		  .width(60)
			  		  .fontSize(12)
			  		  .fontColor(0xffffff)
			  		  .borderRadius(6.fp)
			  		  .backgroundColor(Color(67, 151, 247))
              .onClick({=> Router.back()})
            Blank()
            Button(@r(app.string.save))
              .margin(right: 10)
              .shape(ShapeType.Normal)
			  		  .height(40)
			  		  .width(60)
			  		  .fontSize(12)
			  		  .fontColor(0xffffff)
			  		  .borderRadius(6.fp)
			  		  .backgroundColor(Color(67, 151, 247))
              .onClick({=>
                 var my_preference = Preferences.getPreferences(getContext(), "save")
								 my_preference.put("model", ValueType.string(this.model));
								 my_preference.put("api_key", ValueType.string(this.api_key));
								 my_preference.put("base_url", ValueType.string(this.base_url));
                 my_preference.put("system_prompt", ValueType.string(this.system_prompt));
                 my_preference.put("max_tokens", ValueType.integer(this.max_tokens));
                 my_preference.put("temperature", ValueType.double(this.temperature));
                 my_preference.put("top_p", ValueType.double(this.top_p));
                 my_preference.put("stream", ValueType.bool(this.stream));
                 my_preference.flush();
                 PromptAction.showToast(message: "Configure save ok! \n 配置保存成功！");
              })
         }.margin(top: 20).width(100.percent)
       }
    }
}