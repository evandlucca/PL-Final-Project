isSudoku(List) :- isSudoku([], 0, List).

isSudoku(List, 81, List).

isSudoku(Prefix, Num, List) :- Num < 81, append(Prefix,Next,Ext), member(Next, [[1],[2],[3],[4],[5],[6],[7],[8],[9]]), rowOK(Ext,Num), colOK(Ext,Num), boxOK(Ext,Num), NumUp is Num + 1, isSudoku(Ext, NumUp, List).

rowOK(Ext,Num) :- Num1 is Num - 1, rowOK(Ext,Num1,Num).

rowOK(Ext,Num1,Num2) :- Num1 < (Num2 - (Num2 mod 9)).

rowOK(Ext,Num1,Num2) :- Num1 >= (Num2 - (Num2 mod 9)), nth0(Num1,Ext,X), nth0(Num2,Ext,Y), X =\= Y, Num1Next is Num1 - 1, rowOK(Ext,Num1Next,Num2).

colOK(Ext, Num) :- Num1 is Num - 9, colOK(Ext,Num1,Num).

colOK(Ext,Num1,Num2) :- Num1 < 0.

colOK(Ext,Num1,Num2) :- Num1 >= 0, nth0(Num1,Ext,X), nth0(Num2,Ext,Y), X =\= Y, Num1Next is Num1 - 9, colOK(Ext, Num1Next, Num2).

boxOK(Ext,Num) :- (Num // 9) mod 3 =:= 0.

boxOK(Ext,Num) :- (Num // 9) mod 3 =:= 1, Back1 is Num - 9 - (Num mod 3) + 2, Stop1 is Num - 9 - (Num mod 3), boxOK(Ext,Back1,Stop1,Num).

boxOK(Ext,Num) :- (Num // 9) mod 3 =:= 2, Back1 is Num - 9 - (Num mod 3) + 2, Stop1 is Num - 9 - (Num mod 3), Back2 is Num - 18 - (Num mod 3) + 2, Stop2 is Num - 18 - (Num mod 3), boxOK(Ext,Back1,Stop1,Num), boxOK(Ext,Back2,Stop2,Num).

boxOK(Ext,Num1,Stop,Num2) :- Num1 < Stop.

boxOK(Ext,Num1,Stop,Num2) :- Num1 >= Stop, nth0(Num1,Ext,X), nth0(Num2,Ext,Y), X =\= Y, Num1Next is Num1 - 1, boxOK(Ext,Num1Next,Stop,Num2).
