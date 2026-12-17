:- ensure_loaded('catalogo.pl').

error_mazo(copias_invalidas(N, K)) :-
    en_mazo(N, K),
    (\+ integer(K);
    integer(K), (K < 1; K > 3)
    ).

error_mazo(repetida_en_mazo(N)) :-
    en_mazo(N, _),
    findall(K, en_mazo(N, K), Copias),
    length(Copias, Cantidad),
    Cantidad > 1.

error_mazo(desconocida(N)) :-
    (en_mazo(N, _); en_mano(N)),
    \+ nombre_catalogo(N).

error_mazo(mano_no_mostro(N)) :-
    en_mano(N),
    conjuro(N).

error_mazo(duplicada(N)) :-
    nombre_catalogo(N),
    findall(_, nombre_catalogo(N), Apariciones),
    length(Apariciones, Cantidad),
    Cantidad > 1.

error_mazo(nivel_invalido(N, V)) :-
    mostro(N, V, _, _),
    (\+ integer(V);
    integer(V), (V < 1; V > 12)
    ).

error_mazo(poder_invalido(N, V)) :-
    mostro(N, _, _, V),
    (\+ integer(V);
    integer(V), (V < 0; V mod 50 =\= 0)
    ).

error_mazo(atributo_invalido(N, V)) :-
    mostro(N, _, V, _),
    \+ member(V, [agua, fuego, viento, tierra, luz, oscuridad, divino]).

nombre_catalogo(N) :- mostro(N, _, _, _).
nombre_catalogo(N) :- conjuro(N).

errores_mazo(Es) :-
    findall(E, error_mazo(E), Errores),
    sort(Errores, Es).

mazo_valido :-
    errores_mazo([]).