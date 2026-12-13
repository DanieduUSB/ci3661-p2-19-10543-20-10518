:- ensure_loaded('catalogo.pl').

copias_invalidas(N, K) :-
    en_mazo(N, K),
    (K < 1; K > 3).

repetida_en_mazo(N) :-
    en_mazo(N, _),
    findall(K, en_mazo(N, K), Copias),
    length(Copias, Cantidad),
    Cantidad > 1.

desconocida(N) :-
    (en_mazo(N, _); en_mano(N)),
    \+ nombre_catalogo(N).

mano_no_mostro(N) :-
    en_mano(N),
    conjuro(N).

duplicada(N) :-
    nombre_catalogo(N),
    findall(_, nombre_catalogo(N), Apariciones),
    length(Apariciones, Cantidad),
    Cantidad > 1.

nivel_invalido(N, V) :-
    mostro(N, V, _, _),
    (V < 1; V > 12).

poder_invalido(N, V) :-
    mostro(N, _, _, V),
    (V < 0; V mod 50 =\= 0).

atributo_invalido(N, V) :-
    mostro(N, _, V, _),
    \+ member(V, [agua, fuego, viento, tierra, luz, oscuridad, divino]).

nombre_catalogo(N) :- mostro(N, _, _, _).
nombre_catalogo(N) :- conjuro(N).