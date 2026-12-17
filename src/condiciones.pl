% condiciones.pl
% Evaluación de condiciones sobre los mostros del catálogo.

:- ensure_loaded('catalogo.pl').

:- op(900, fy, no).
:- op(950, xfy, y).
:- op(960, xfy, o).

% cartas(+Condicion, ?Lista)
cartas(C, L) :-
    findall(N,
            (mostro(N, _, _, _), cumple_condicion(N, C)),
            Encontradas),
    sort(Encontradas, L).

% cumple_condicion(+Mostro, +Condicion)
cumple_condicion(N, no C) :-
    \+ cumple_condicion(N, C).

cumple_condicion(N, C1 y C2) :-
    cumple_condicion(N, C1),
    cumple_condicion(N, C2).

cumple_condicion(N, C1 o C2) :-
    (cumple_condicion(N, C1);
    cumple_condicion(N, C2)).

cumple_condicion(N, C) :-
    C =.. [Op, Car, Valor],
    caracteristica(N, Car, V),
    comparar(Op, V, Valor).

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