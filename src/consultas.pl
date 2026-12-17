% consultas.pl
% Reconocimiento de consultas por DCG

:- ensure_loaded('condiciones.pl').

% ==================================================
% Condiciones simples
% ==================================================

condicion_simple(C) -->
    tipo_caracteristica(Car),
    operador_comparacion(Op),
    valor_caracteristica(Car, V),
    { C =.. [Op, Car, V] }.


tipo_caracteristica(nivel) --> [nivel].
tipo_caracteristica(atributo) --> [atributo].
tipo_caracteristica(poder) --> [poder].


operador_comparacion('>') --> [mayor, que].
operador_comparacion('<') --> [menor, que].
operador_comparacion('=') --> [].


valor_caracteristica(nivel, V) -->
    [Token], { atom_number(Token, V) }.

valor_caracteristica(poder, V) -->
    [Token], { atom_number(Token, V) }.

valor_caracteristica(atributo, V) -->
    [V].