package net_server.socket4cj

import std.socket.{TcpServerSocket, TcpSocket}
import std.console.{Console}

public class Socket4CJ {
    var tcpServerSocket: TcpServerSocket
    var client: TcpSocket
    let SERVER_PORT: UInt16 = 8080

    public init() {
        this.tcpServerSocket = TcpServerSocket(bindAt: SERVER_PORT)
        try {
            this.tcpServerSocket.bind()
            println("Bind port successfully")
            this.client = this.tcpServerSocket.accept()
            println("Connect to client successfully")
        } catch (e: Exception) {
            println("Error has been appended, error is ${e.message}")
        }
    }

    public func readMsg(): Bool {
        let buffer: Array<UInt8> = Array<UInt8>(1024, item: 0)
        let len: Int64 = this.client.read(buffer)
        if (len == 0) {
            println("Client has been closed")
            return false
        } else {
            println("Buffer size is ${len}")
            let msg: String = String.fromUtf8(buffer)
            println("Msg is ${msg}")
            return true
        }
    }

    public func writeMsg(msg: String): Unit {
        this.client.write(msg.toArray())
    }

    public func startServer(): Unit {
        spawn {
            while (true) {
                let b: Bool = readMsg()
                if (!b) {
                    break
                }
            }
        }
        var message: String = ''
        Console.stdOut.write("Start dialog\n")
        while (true) {
            let input = Console.stdIn.readln()
            message = input.getOrThrow()
            if (message != "ok") {
                writeMsg(message)
            } else {
                break
            }
        }
        this.client.close()
        this.tcpServerSocket.close()
    }
}
