isSudoku(Soln) :- Soln = [R1,R2,R3,R4,R5,R6,R7,R8,R9], rows(Soln), columns(R1,R2,R3,R4,R5,R6,R7,R8,R9), squares(R1,R2,R3,R4,R5,R6,R7,R8,R9).


rows([]).
rows([Head|Soln]) :- permutation(Head,[1,2,3,4,5,6,7,8,9]), rows(Soln).

columns([],[],[],[],[],[],[],[],[]).
columns([H1|R1],[H2|R2],[H3|R3],[H4|R4],[H5|R5],[H6|R6],[H7|R7],[H8|R8],[H9|R9]) :- permutation([1,2,3,4,5,6,7,8,9],[H1,H2,H3,H4,H5,H6,H7,H8,H9]), columns(R1,R2,R3,R4,R5,R6,R7,R8,R9).

squares(R1,R2,R3,R4,R5,R6,R7,R8,R9) :- squaresSub(R1,R2,R3), squaresSub(R4,R5,R6), squaresSub(R7,R8,R9).

squaresSub([],[],[]).
squaresSub([A1,B1,C1|D1],[A2,B2,C2|D2],[A3,B3,C3|D3]) :- permutation([A1,A2,A3,B1,B2,B3,C1,C2,C3],[1,2,3,4,5,6,7,8,9]), squaresSub(D1,D2,D3).
