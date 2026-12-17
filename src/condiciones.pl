% condiciones.pl
% Evaluación de condiciones sobre los mostros del catálogo.

:- ensure_loaded('catalogo.pl').

:- op(900, fy, no).
:- op(950, xfy, y).
:- op(960, xfy, o).

% caracteristica(+Mostro, ?Caracteristica, ?Valor)
caracteristica(N, nivel, V) :-
    mostro(N, V, _, _).

caracteristica(N, atributo, V) :-
    mostro(N, _, V, _).

caracteristica(N, poder, V) :-
    mostro(N, _, _, V).

% comparar(+Operador, +A, +B)
comparar('=', A, B) :-
    A == B.

comparar('\\=', A, B) :-
    A \== B.

comparar('<', A, B) :-
    number(A),
    number(B),
    A < B.

comparar('>', A, B) :-
    number(A),
    number(B),
    A > B.

comparar('=<', A, B) :-
    number(A),
    number(B),
    A =< B.

comparar('>=', A, B) :-
    number(A),
    number(B),
    A >= B.