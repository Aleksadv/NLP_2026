:- use_module(library(apply)).
:- use_module(library(lists)).
pick([], 0, []).
pick([X|Xs], S, [X|Ys]) :-
    X =< S, T is S-X, pick(Xs,T,Ys).
pick([_|Xs], S, Ys) :- pick(Xs,S,Ys).
positive(X) :- integer(X), X>0.
main :-
    read(Xs), read(S),
    (is_list(Xs), maplist(positive,Xs), sort(Xs,U), same_length(Xs,U),
     integer(S), S>=0 -> true ; throw(invalid_input)),
    findall(Y,pick(Xs,S,Y),Answers),
    (Answers=[] -> writeln('no solution'); maplist(writeln,Answers)).
:- initialization(main, main).
