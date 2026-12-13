% nucleo.pl
% Contiene las jugadas de Mundo Chiquito

:- ensure_loaded('catalogo.pl').

% compatibles(?MostroA, ?MostroB)
compatibles(A, B) :-
    mostro(A, N, A1, P1),
    mostro(B, N, A2, P2),
    A \== B,
    A1 \== A2,
    P1 \== P2.

compatibles(A, B) :-
    mostro(A, N1, At, P1),
    mostro(B, N2, At, P2),
    A \== B,
    N1 \== N2,
    P1 \== P2.

compatibles(A, B) :-
    mostro(A, N1, A1, P),
    mostro(B, N2, A2, P),
    A \== B,
    N1 \== N2,
    A1 \== A2.

% terna(?Mano, ?Puente, ?Buscado)
terna(M, P, B) :-
    en_mano(M),
    en_mazo(P, _),
    en_mazo(B, _),
    compatibles(M, P),
    compatibles(P, B).

% mundo_chiquito
mundo_chiquito :-
    setof(M-P-B, terna(M, P, B), Ternas),
    print_ternas(Ternas).

% print_ternas(+Ternas)
print_ternas([]).
print_ternas([M-P-B | Resto]) :-
    format('~w ~w ~w~n', [M, P, B]),
    print_ternas(Resto).

% puentes(+Mano, +Buscado, -Puentes)
puentes(M, B, Ps) :-
    findall(P, terna(M, P, B), Puentes),
    sort(Puentes, Ps).