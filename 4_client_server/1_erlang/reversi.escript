#!/usr/bin/env escript
main(["server"]) ->
    {ok,L}=gen_tcp:listen(5411,[{ip,{127,0,0,1}},{packet,line},{active,false},{reuseaddr,true}]),
    io:format("Reversi 127.0.0.1:5411~n"), serve(L);
main(Args) ->
    {ok,S}=gen_tcp:connect({127,0,0,1},5411,[{packet,line},{active,false}],3000),
    ok=gen_tcp:send(S,[string:join(Args," "),"\n"]),
    {ok,Reply}=gen_tcp:recv(S,0,5000), io:put_chars(Reply), gen_tcp:close(S).
serve(L) ->
    {ok,S}=gen_tcp:accept(L),
    Reply=try {ok,Line}=gen_tcp:recv(S,0,5000), check(string:lexemes(Line," \t\r\n"))
          catch _:_ -> "ERR board color row col" end,
    gen_tcp:send(S,[Reply,"\n"]), gen_tcp:close(S), serve(L).
check([B,[P],Rs,Cs]) ->
    true=(length(B)=:=64 andalso lists:all(fun(X)->lists:member(X,".BW") end,B)),
    R=list_to_integer(Rs)-1, C=list_to_integer(Cs)-1,
    true=(R>=0 andalso R<8 andalso C>=0 andalso C<8),
    O=case P of $B->$W; $W->$B end,
    N=case lists:nth(R*8+C+1,B) of
      $. -> lists:sum([ray(B,P,O,R+I,C+J,I,J,0) || I<-[-1,0,1], J<-[-1,0,1], {I,J}=/={0,0}]);
      _ -> 0 end,
    case N of 0 -> "ILLEGAL 0"; _ -> "LEGAL "++integer_to_list(N) end.
ray(_,_,_,R,C,_,_,_) when R<0; R>=8; C<0; C>=8 -> 0;
ray(B,P,O,R,C,I,J,N) ->
    case lists:nth(R*8+C+1,B) of
      O -> ray(B,P,O,R+I,C+J,I,J,N+1);
      P -> N;
      _ -> 0 end.
