world(Size, World, Bound) :- World = [Eyes,Dates], length(Eyes, Size), length(Dates, Size), eyesOK(Eyes), datesOK(Dates, Bound, 0).

eyesOK([]).
eyesOK([Head|Eyes]) :- member(Head,[0,1]), eyesOK(Eyes).

datesOK([], _, _).
datesOK([Head|Dates], Bound, Prev) :- between(Prev, Bound, Head), datesOK(Dates, Bound, Head).

indistinguishable(Index, Eyes1, Dates1, Eyes2, Dates2) :- length(Eyes1, Len), length(Eyes2, Len), length(Dates1, Len), length(Dates2, Len), indistinguishable(Index, Eyes1, Dates1, Eyes2, Dates2, Len).

indistinguishable(_, _, _, _, _, Len) :- Len is 0.

indistinguishable(0, [_|E1], [H1|D1], [_|E2], [H2|D2], Len) :- Len > 0, NewLen is Len - 1, H1 = H2, indistinguishable(-1, E1, D1, E2, D2, NewLen).

indistinguishable(Index, [H1|E1], [_|D1], [H2|E2], [_|D2], Len) :- Index =\= 0, Len > 0, NewLen is Len - 1, H1 = H2, NewIndex is Index - 1, indistinguishable(NewIndex, E1, D1, E2, D2, NewLen).

isTrue(World, _, Fact, _) :- World = [Eyes, Dates], Fact = isPurple(Index), nth0(Index, Eyes, 1).

isTrue(World, _, Fact, _) :- World = [Eyes, Dates], Fact = somePurple, memberchk(1, Eyes).

isTrue(World, Possibilities, Fact, Date) :- Fact = knows(Index, SubFact), knowsTrue(World, Possibilities, Possibilities, Index, SubFact, Date).

isTrue(World, Possibilities, Fact, Date) :- Fact = neg(SubFact), \+ isTrue(World, Possibilities, SubFact, Date).

isTrue(World, Possibilities, Fact, Date) :- Fact = and(X, Y), isTrue(World, Possibilities, X, Date), isTrue(World, Possibilities, Y, Date).

isTrue(World, Possibilities, Fact, Date) :- Fact = received(Index), World = [Eyes, Dates], nth0(Index, Dates, Num), between(0, Date, Num).

knowsTrue(_, _, [], _, _, _).

knowsTrue(World, Possibilities, [Head|Tail], Index, SubFact, Date) :- World = [Eyes1, Dates1], Head = [Eyes2, Dates2], indistinguishable(Index, Eyes1, Dates1, Eyes2, Dates2), knowsTrue(World, Possibilities, Tail, Index, SubFact, Date), isTrue(Head, Possibilities, SubFact, Date).

knowsTrue(World, Possibilities, [Head|Tail], Index, SubFact, Date) :- World = [Eyes1, Dates1], Head = [Eyes2, Dates2], \+ indistinguishable(Index, Eyes1, Dates1, Eyes2, Dates2), knowsTrue(World, Possibilities, Tail, Index, SubFact, Date).

announce(Possibilities, Statement, FinalFiltered, Date) :- announce(Possibilities, Statement, [], Possibilities, FinalFiltered, Date).

announce(_, _, Filtered, [], FinalFiltered, Date) :- Filtered = FinalFiltered.

announce(Possibilities, Statement, Filtered, [Head|Tail], FinalFiltered, Date) :- isTrue(Head, Possibilities, Statement, Date), append(Filtered, [Head], NewFiltered), announce(Possibilities, Statement, NewFiltered, Tail, FinalFiltered, Date).

announce(Possibilities, Statement, Filtered, [Head|Tail], FinalFiltered, Date) :- \+ isTrue(Head, Possibilities, Statement, Date), announce(Possibilities, Statement, Filtered, Tail, FinalFiltered, Date).

deserters(World, Possibilities, Islanders, Date) :- World = [Eyes, Dates], length(Eyes, Len), RealLen is Len - 1, findall(Index, (between(0,RealLen,Index), isTrue(World,Possibilities,and(received(Index),knows(Index,isPurple(Index))), Date)), Islanders).

night(World, Possibilities, Deserters, NewPossibilities, Date) :- deserters(World, Possibilities, Deserters, Date), nextDay(World, Deserters, Statement, Date), announce(Possibilities, Statement, NewPossibilities, Date).

nextDay(World, Deserters, Message, Date) :- World = [Eyes, Dates], length(Eyes, Len), RealLen is Len - 1, nextDay(World, Deserters, RealLen, somePurple, Message, Date).

nextDay(_, _, -1, WIPMessage, Message, Date) :- Message = WIPMessage.

nextDay(World, Deserters, Index, WIPMessage, Message, Date) :- Index > -1, member(Index, Deserters), NewIndex is Index - 1, NewWIPMessage = and(and(received(Index),knows(Index,isPurple(Index))),WIPMessage), nextDay(World, Deserters, NewIndex, NewWIPMessage, Message, Date).

nextDay(World, Deserters, Index, WIPMessage, Message, Date) :- Index > -1, \+ member(Index, Deserters), NewIndex is Index - 1, NewWIPMessage = and(neg(and(received(Index),knows(Index,isPurple(Index)))),WIPMessage), nextDay(World, Deserters, NewIndex, NewWIPMessage, Message, Date).

run(Input, Events, Bound) :- Input = [Eyes, Dates], length(Dates, Len), findall(W, world(Len, W, Bound), All), announce(All, somePurple, Day1, 0), run(Input, Day1, Events, Bound, 0).

run(World, OldDay, Events, Bound, Date) :- night(World, OldDay, Deserters, NewDay, Date), \+ (OldDay == NewDay, Date >= Bound), NewDate is Date + 1, Events = [[Date, Deserters]|Rest], run(World, NewDay, Rest, Bound, NewDate).

run(World, OldDay, Events, Bound, Date) :- night(World, OldDay, Deserters, NewDay, Date), OldDay == NewDay, Date >= Bound, Events = [[Date, Deserters]].

report(Input, Bound) :-
    (   run(Input, Events, Bound)
    ->  forall(member([Day, Deserters], Events),
               (   Deserters == []
               ->  format("Night ~d: no islanders have deserted~n", [Day])
               ;   atomic_list_concat(Deserters, ', ', Text),
                   format("Night ~d: islanders ~w have deserted~n", [Day, Text])
               )),
        Input = [Eyes, _],
        last(Events, [_, Final]),
        findall(Index, (nth0(Index, Eyes, 1), \+ memberchk(Index, Final)), Stayers),
        (   Stayers == []
        ->  true
        ;   atomic_list_concat(Stayers, ', ', StayText),
            format("Islanders ~w never desert~n", [StayText])
        )
    ;   format("No result for ~w with bound ~w~n", [Input, Bound])
    ).
