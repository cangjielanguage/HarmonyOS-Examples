/**
 * Created on 2024/8/21
 */
package ohos_app_cangjie_entry.utils

import std.socket.*
import encoding.url.*
import std.collection.*

public class Socket4CJ {
    let SERVER_ADDR: String = "192.168.3.66"
    let SERVER_PORT: UInt16 = 8080
    var tcpSocket: TcpSocket

    public init() {
        this.tcpSocket = TcpSocket(SERVER_ADDR, SERVER_PORT)
    }

    public func connectServer(): Unit {
        try {
            this.tcpSocket.connect()
            HiLog.info("Socket", "Connect to server successfully")
        } catch (e: Exception) {
            HiLog.error("Socket", "Connect to server failed, reason is ${e.message}")
        }
    }

    public func sendMsg(msg: String): Unit {
        try {
            this.tcpSocket.write(msg.toArray())
            HiLog.info("Socket", "Send message successfully")
        } catch (e: Exception) {
            HiLog.error("Socket", "Send message failed, reason is ${e.message}")
        }
    }

    public func receiveMsg(): (String, Int64) {
        let buffer: Array<UInt8> = Array<UInt8>(1024, item: 0)
        let bufferLen: Int64 = this.tcpSocket.read(buffer)
        HiLog.info("Socket", "Buffer length is ${bufferLen}")
        let msg: String = String.fromUtf8(buffer)
        return (msg, bufferLen)
    }

    public func closeClient(): Unit {
        this.tcpSocket.close()
    }
}
