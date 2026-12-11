import java.net.*
fun answer(line: String): String {
    val f = line.trim().split(Regex("\\s+"))
    if (f.size != 2) return "ERR two years"
    val a = f[0].toIntOrNull() ?: return "ERR year"
    val b = f[1].toIntOrNull() ?: return "ERR year"
    if (a !in 1..9999 || b !in a..9999) return "ERR range"
    val years = (a..b).filter { it%400==0 || (it%4==0 && it%100!=0) }
    return years.joinToString(" ").ifEmpty { "NONE" }
}
fun main(args: Array<String>) {
    val addr = InetAddress.getByName("127.0.0.1")
    if (args.toList() == listOf("server")) {
        ServerSocket(5413,16,addr).use { server ->
            println("Years 127.0.0.1:5413")
            while (true) server.accept().use { s ->
                try {
                    s.soTimeout = 5000
                    val line = s.getInputStream().bufferedReader().readLine()
                    s.getOutputStream().write((answer(line ?: "")+"\n").toByteArray())
                } catch (_: java.io.IOException) { /* client disconnected */ }
            }
        }
    } else Socket(addr,5413).use { s ->
        s.soTimeout = 5000
        s.getOutputStream().write((args.joinToString(" ")+"\n").toByteArray())
        println(s.getInputStream().bufferedReader().readLine())
    }
}
