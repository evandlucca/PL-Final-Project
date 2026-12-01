world(Size, World) :- length(World, Size), typeOK(World).

typeOK([]).
typeOK([Head|World]) :- member(Head,[0,1]), typeOK(World).

indistinguishable(Index, World1, World2) :- length(World1, Len), length(World2, Len), indistinguishable(Index, World1, World2, Len).

indistinguishable(_, _, _, Len) :- Len is 0.

indistinguishable(0, [_|W1], [_|W2], Len) :- Len > 0, NewLen is Len - 1, indistinguishable(-1, W1, W2, NewLen).

indistinguishable(Index, [H1|W1], [H2|W2], Len) :- Index =\= 0, Len > 0, NewLen is Len - 1, H1 = H2, NewIndex is Index - 1, indistinguishable(NewIndex, W1, W2, NewLen).

isTrue(World, _, Fact) :- Fact = isPurple(Index), nth0(Index, World, 1).

isTrue(World, _, Fact) :- Fact = somePurple, memberchk(1, World).

isTrue(World, Possibilities, Fact) :- Fact = knows(Index, SubFact), knowsTrue(World, Possibilities, Possibilities, Index, SubFact). 

isTrue(World, Possibilities, Fact) :- Fact = neg(SubFact), \+ isTrue(World, Possibilities, SubFact).

isTrue(World, Possibilities, Fact) :- Fact = and(X, Y), isTrue(World, Possibilities, X), isTrue(World, Possibilities, Y).

knowsTrue(_, _, [], _, _). 

knowsTrue(World, Possibilities, [Head|Tail], Index, SubFact) :- indistinguishable(Index, World, Head), knowsTrue(World, Possibilities, Tail, Index, SubFact), isTrue(Head, Possibilities, SubFact).

knowsTrue(World, Possibilities, [Head|Tail], Index, SubFact) :- \+ indistinguishable(Index, World, Head), knowsTrue(World, Possibilities, Tail, Index, SubFact).  

announce(Possibilities, Statement, FinalFiltered) :- announce(Possibilities, Statement, [], Possibilities, FinalFiltered).

announce(_, _, Filtered, [], FinalFiltered) :- Filtered = FinalFiltered. 

announce(Possibilities, Statement, Filtered, [Head|Tail], FinalFiltered) :- isTrue(Head, Possibilities, Statement), append(Filtered, [Head], NewFiltered), announce(Possibilities, Statement, NewFiltered, Tail, FinalFiltered).

announce(Possibilities, Statement, Filtered, [Head|Tail], FinalFiltered) :- \+ isTrue(Head, Possibilities, Statement), announce(Possibilities, Statement, Filtered, Tail, FinalFiltered).

deserters(World, Possibilities, Islanders) :- length(World, Len), RealLen is Len - 1, findall(Index, (between(0,RealLen,Index), isTrue(World,Possibilities,knows(Index,isPurple(Index)))), Islanders).

night(World, Possibilities, Deserters, NewPossibilities) :- deserters(World, Possibilities, Deserters), nextDay(World, Deserters, Statement), announce(Possibilities, Statement, NewPossibilities). 

nextDay(World, Deserters, Message) :- length(World, Len), RealLen is Len - 1, nextDay(World, Deserters, RealLen, somePurple, Message).

nextDay(_, _, -1, WIPMessage, Message) :- Message = WIPMessage. 

nextDay(World, Deserters, Index, WIPMessage, Message) :- Index > -1, member(Index, Deserters), NewIndex is Index - 1, NewWIPMessage = and(knows(Index,isPurple(Index)),WIPMessage), nextDay(World, Deserters, NewIndex, NewWIPMessage, Message).

nextDay(World, Deserters, Index, WIPMessage, Message) :- Index > -1, \+ member(Index, Deserters), NewIndex is Index - 1, NewWIPMessage = and(neg(knows(Index,isPurple(Index))),WIPMessage), nextDay(World, Deserters, NewIndex, NewWIPMessage, Message). 

run(Input, FinalDay, Purples) :- length(Input, Len), findall(W, world(Len, W), All), announce(All, somePurple, Day1), run(Input, Day1, 1, _, FinalDay, Purples). 

run(World, OldDay, Num, NewDay, FinalDay, Purples) :- night(World, OldDay, Deserters, NewDay), Deserters = [], NewNum is Num + 1, run(World, NewDay, NewNum, _, FinalDay, Purples).

run(World, OldDay, Num, NewDay, FinalDay, Purples) :- night(World, OldDay, Deserters, NewDay), Deserters \== [], FinalDay = Num, Purples = Deserters.  

report(Input) :-
    (   run(Input, Night, Purples)
    ->  atomic_list_concat(Purples, ', ', Text),
        format("Night ~d: islanders ~w desert~n", [Night, Text])
    ;   format("No result for ~w~n", [Input])
    ).
