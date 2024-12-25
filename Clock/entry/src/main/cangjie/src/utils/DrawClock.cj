/**
 * Created on 2024/9/9
 */
package ohos_app_cangjie_entry.utils

internal import ohos.base.*
import ohos.component.*
import ohos.state_macro_manage.*
import cj_res_entry.app
import std.math.*

public class DrawClock{
    public func drawClock(context: CanvasRenderingContext2D, radius: Float64, canvasWidth: Float64, hour: Float64, minute: Float64, second: Float64, time: String){
        context.save()
        this.drawBackground(context, radius, canvasWidth)
        this.drawHour(context, radius, hour, minute)
        this.drawMinute(context, radius, minute)
        this.drawSecond(context, radius, second)
        this.drawDot(context)
        this.drawTime(context, radius, time)
        context.restore()
        AppLog.info("width: ${canvasWidth.toString()}, radius: ${radius.toString()}")
    }

    public func drawBackground(context: CanvasRenderingContext2D, radius: Float64, canvasWidth: Float64){
        //绘制背景
//        context.save()
        let grad = context.createRadialGradient(radius, radius, radius-32.0, radius, radius, radius)
        grad.addColorStop(0.0, Color.WHITE)
        grad.addColorStop(0.9, 0xeeeeee)
        grad.addColorStop(1.0, Color.WHITE)
        context.fillStyle(grad)
        context.fillRect(0.0, 0.0, canvasWidth, canvasWidth)

        //绘制外圈圆
        context.translate(radius, radius)
        context.lineWidth(6.0)
        context.beginPath()
        context.strokeStyle(0xffffff)
        context.arc(0.0, 0.0, radius- 5.0, 0.0, 2.0 * Float64.PI, anticlockwise: false)
        context.stroke()

        //绘制时间文字
        context.font(size: 40.px)
        context.textAlign(TextAlignStyle.Center)
        context.textBaseline(TextBaseline.Middle)
        context.fillStyle(0x000000)
        let hoursList = ['3','4','5','6','7','8','9','10','11','12','1','2']
        var index: Int64 = 0
        for (hour in hoursList){
//            context.save()
            let rad = 2.0 * Float64.PI / 12.0 * Float64(index)
            let x = cos(rad) * (radius - 38.0)
            let y = sin(rad) * (radius - 38.0)
            context.fillText(hour, x, y)
            index ++
        }
        //绘制刻度
        var scale: Int64 = 0
        do{
            let rad = 2.0 * Float64.PI / 60.0 * Float64(scale)
            let x = cos(rad) * (radius - 12.0)
            let y = sin(rad) * (radius - 12.0)
            context.beginPath()
            context.moveTo(x, y)
            if(scale % 5 == 0) {
                let x1 = cos(rad) * (radius - 20.0)
                let y1 = sin(rad) * (radius - 20.0)
                context.strokeStyle(0x000000)
                context.lineWidth(2.0)
                context.lineTo(x1, y1)
            }else{
                let x1 = cos(rad) * (radius - 18.0)
                let y1 = sin(rad) * (radius - 18.0)
                context.strokeStyle(0xcccccc)
                context.lineWidth(1.0)
                context.lineTo(x1, y1)
            }
            context.stroke()
            scale ++
        }while(scale < 60)
    }

    //绘制时针
    public func drawHour(context: CanvasRenderingContext2D, radius: Float64, hour: Float64, minute: Float64){
        context.save()
        context.beginPath()
        context.lineWidth(8.0)
        context.lineCap(LineCapStyle.Round)
        let rad = 2.0 * Float64.PI / 12.0 * hour
        let mrad = 2.0 * Float64.PI / 12.0 /60.0 * minute
        context.rotate(rad + mrad)
        context.moveTo(0, 10)
        context.strokeStyle(0x000000)
        context.lineTo(0.0, -radius / 2.0)
        context.stroke()
        context.restore()
    }

    //绘制分针
    public func drawMinute(context: CanvasRenderingContext2D, radius: Float64, minute: Float64){
        context.save()
        context.beginPath()
        context.lineWidth(5.0)
        context.lineCap(LineCapStyle.Round)
        let rad = 2.0 * Float64.PI / 60.0 * minute
        context.rotate(rad)
        context.moveTo(0, 10)
        context.strokeStyle(0x000000)
        context.lineTo(0.0, -radius + 40.0)
        context.stroke()
        context.restore()
    }

    //绘制秒针
    public func drawSecond(context: CanvasRenderingContext2D, radius: Float64, second: Float64){
        context.save()
        context.beginPath()
        context.lineWidth(2.0)
        context.lineCap(LineCapStyle.Round)
        let rad = 2.0 * Float64.PI / 60.0 * second
        context.rotate(rad)
        context.moveTo(0, 10)
        context.strokeStyle(0x0055ff)
        context.lineTo(0.0, -radius + 21.0)
        context.stroke()
        context.restore()
    }

    //绘制中心点
    public func drawDot(context: CanvasRenderingContext2D){
        context.save()
        context.beginPath()
        context.fillStyle(0x0055ff)
        context.arc(0.0, 0.0, 4.0, 0.0, 2.0 * Float64.PI, anticlockwise: false)
        context.fill()
        context.restore()
    }

    //绘制时间文本
    public func drawTime(context: CanvasRenderingContext2D, radius: Float64, time: String){
        context.save()
        context.beginPath()
        context.font(size: 90.px)
        context.textAlign(TextAlignStyle.Center)
        context.textBaseline(TextBaseline.Middle)
        context.fillStyle(0x000)
        context.fillText(time, 0.0, radius + 80.0)
        context.restore()
    }
}