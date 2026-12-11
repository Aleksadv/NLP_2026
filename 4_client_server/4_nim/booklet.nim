import std/[net, os, strutils]
const port = Port(5414)
proc layout(n: int): string =
  if n notin 1..1000: return "ERR range 1..1000"
  let padded = ((n+3) div 4)*4
  proc page(i: int): string =
    if i > n: "-" else: $i
  var sheets: seq[string]
  for i in 0 ..< padded div 4:
    let lo = 1+2*i
    let hi = padded-2*i
    sheets.add(page(hi) & "," & page(lo) & " / " & page(lo+1) & "," & page(hi-1))
  return sheets.join(" ; ")
if paramCount() != 1: quit("usage: booklet server|pages")
if paramStr(1) == "server":
  let listener = newSocket()
  listener.setSockOpt(OptReuseAddr,true)
  listener.bindAddr(port,"127.0.0.1")
  listener.listen()
  echo "Booklet 127.0.0.1:5414"
  while true:
    var s: owned(Socket)
    listener.accept(s)
    try:
      let line = s.recvLine(timeout=5000).strip
      try: s.send(layout(parseInt(line)) & "\n")
      except ValueError: s.send("ERR integer\n")
    except CatchableError: discard
    finally: s.close()
else:
  let s = newSocket()
  s.connect("127.0.0.1",port)
  s.send(paramStr(1) & "\n")
  echo s.recvLine(timeout=5000)
  s.close()
