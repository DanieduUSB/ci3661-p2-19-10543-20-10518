% consultas.pl
% Reconocimiento de consultas por DCG

:- ensure_loaded('condiciones.pl').

% leer_consulta(+Texto, ?Consulta)
leer_consulta(Texto, Consulta) :-
    string_lower(Texto, Minusculas),
    split_string(Minusculas, " \t\n\r", " \t\n\r", Palabras),
    maplist(atom_string, Tokens, Palabras),
    % Corte verde (once): la gramática reconoce una única interpretación válida
    % para cada texto. Se descartan puntos de elección innecesarios
    once(phrase(consulta(Consulta), Tokens)).

% ==================================================
% Tipos de consultas
% ==================================================

consulta(ternas(N)) -->
    [ternas, con], nombre(N).

consulta(puentes(M, B)) -->
    [puentes, de], nombre(M), [a], nombre(B).

consulta(cadena(X, Y)) -->
    [cadena, de], nombre(X), [a], nombre(Y).

consulta(cartas(C)) -->
    [cartas, con], condicion(C).

consulta(cuantas(C)) -->
    palabra_cuantas, [cartas, con], condicion(C).


palabra_cuantas --> [cuantas].
palabra_cuantas --> [cuántas].


nombre(N) --> [N].

% ==================================================
% Condiciones y precedencia
% ==================================================

condicion(C) -->
    condicion_o(C).


% Disyunción: menor precedencia.
condicion_o(C1 o C2) -->
    condicion_y(C1), [o], condicion_o(C2).

condicion_o(C) -->
    condicion_y(C).


% Conjunción: precedencia intermedia.
condicion_y(C1 y C2) -->
    condicion_no(C1), [y], condicion_y(C2).

condicion_y(C) -->
    condicion_no(C).


% Negación: mayor precedencia.
condicion_no(no C) -->
    [no], condicion_no(C).

condicion_no(C) -->
    condicion_simple(C).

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