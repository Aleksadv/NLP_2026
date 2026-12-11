defmodule Segments do
  def cross({x,y},{u,v},{p,q}), do: (u-x)*(q-y)-(v-y)*(p-x)
  def overlap(a,b,c,d), do: max(min(a,b),min(c,d)) <= min(max(a,b),max(c,d))
  def hit({{x,y}=a,{u,v}=b},{{p,q}=c,{r,s}=d}) do
    overlap(x,u,p,r) and overlap(y,v,q,s) and
      cross(a,b,c)*cross(a,b,d)<=0 and cross(c,d,a)*cross(c,d,b)<=0
  end
  def serve(listener, lines, total) do
    {:ok,s} = :gen_tcp.accept(listener)
    result = with {:ok,line} <- :gen_tcp.recv(s,0,5000),
                  [x,y,u,v] <- Enum.map(String.split(line), &Integer.parse/1),
                  [{a,""},{b,""},{c,""},{d,""}] <- [x,y,u,v],
                  true <- {a,b} != {c,d} do
      seg = {{a,b},{c,d}}
      n = Enum.count(lines, &hit(seg,&1))
      {"new=#{n} total=#{total+n}",[seg|lines],total+n}
    else
      _ -> {"ERR four integers, distinct endpoints",lines,total}
    end
    {reply,next,count} = result
    :gen_tcp.send(s,reply<>"\n"); :gen_tcp.close(s)
    serve(listener,next,count)
  end
end
opts = [:binary, active: false, packet: :line]
case System.argv() do
  ["server"] ->
    {:ok,l} = :gen_tcp.listen(5412,opts ++ [ip: {127,0,0,1}, reuseaddr: true])
    IO.puts("Segments 127.0.0.1:5412"); Segments.serve(l,[],0)
  args ->
    {:ok,s} = :gen_tcp.connect({127,0,0,1},5412,opts,3000)
    :ok = :gen_tcp.send(s,Enum.join(args," ")<>"\n")
    {:ok,r} = :gen_tcp.recv(s,0,5000); IO.write(r); :gen_tcp.close(s)
end
