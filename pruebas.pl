% pruebas.pl
% Pruebas unitarias del proyecto Mundo Chiquito.

:- use_module(library(plunit)).
:- ensure_loaded('mundo_chiquito.pl').

% ==================================================
% Predicados auxiliares
% ==================================================

% Elimina todos los hechos de la base de conocimiento.
limpiar_mazo :-
    retractall(mostro(_, _, _, _)),
    retractall(conjuro(_)),
    retractall(en_mazo(_, _)),
    retractall(en_mano(_)).

% Prepara un catálogo y un mazo válidos para las pruebas.
preparar_mazo :-
    limpiar_mazo,
    assertz(mostro(a, 1, luz, 1000)),
    assertz(mostro(b, 1, agua, 1500)),
    assertz(mostro(c, 2, agua, 2000)),
    assertz(mostro(d, 5, fuego, 3000)),

    assertz(conjuro(mundo_chiquito)),

    assertz(en_mazo(a, 3)),
    assertz(en_mazo(b, 2)),
    assertz(en_mazo(c, 1)),
    assertz(en_mazo(mundo_chiquito, 1)),

    assertz(en_mano(a)),
    assertz(en_mano(b)),
    assertz(en_mano(c)).

% Prepara un mazo con los ocho tipos de errores.
preparar_mazo_invalido :-
    limpiar_mazo,

    assertz(mostro(a, 13, luz, 1000)),
    assertz(mostro(b, 2, hielo, 1025)),
    assertz(mostro(c, 3, fuego, 2000)),
    assertz(mostro(c, 3, fuego, 2000)),

    assertz(conjuro(mundo_chiquito)),

    assertz(en_mazo(a, 4)),
    assertz(en_mazo(a, 2)),
    assertz(en_mazo(desconocida, 1)),

    assertz(en_mano(mundo_chiquito)).

% Obtiene todos los hechos actuales, conservando duplicados.
estado_mazo(Estado) :-
    findall(mostro(N, L, A, P), mostro(N, L, A, P), Mostros),

    findall(conjuro(N), conjuro(N), Conjuros),

    findall(en_mazo(N, C), en_mazo(N, C), Mazo),

    findall(en_mano(N), en_mano(N), Mano),

    append([Mostros, Conjuros, Mazo, Mano], Estado).

% Prepara un archivo temporal para las pruebas de guardado.
preparar_archivo(Archivo) :-
    preparar_mazo,
    tmp_file_stream(text, Archivo, Stream),
    close(Stream).

% Elimina el archivo temporal y limpia el mazo.
limpiar_archivo(Archivo) :-
    delete_file(Archivo),
    limpiar_mazo.

% ==================================================
% Pruebas del núcleo
% ==================================================

:- begin_tests(nucleo).

test(compatibles_mismo_nivel,
     [setup(preparar_mazo), cleanup(limpiar_mazo), nondet]) :-
    compatibles(a, b).

test(compatibles_mismo_atributo,
     [setup(preparar_mazo), cleanup(limpiar_mazo), nondet]) :-
    compatibles(b, c).

test(compatibles_mismo_poder,
     [setup(preparar_mazo), cleanup(limpiar_mazo), nondet]) :-
    assertz(user:mostro(e, 8, tierra, 1000)),
    compatibles(a, e).

test(incompatibles_sin_caracteristicas,
     [setup(preparar_mazo), cleanup(limpiar_mazo), fail]) :-
    compatibles(a, c).

test(incompatibles_dos_caracteristicas,
     [setup(preparar_mazo), cleanup(limpiar_mazo), fail]) :-
    assertz(user:mostro(e, 1, luz, 3500)),
    compatibles(a, e).

test(incompatible_consigo_mismo,
     [setup(preparar_mazo), cleanup(limpiar_mazo), fail]) :-
    compatibles(a, a).

test(incompatible_con_conjuro,
     [setup(preparar_mazo), cleanup(limpiar_mazo), fail]) :-
    compatibles(a, mundo_chiquito).

test(terna_valida,
     [setup(preparar_mazo), cleanup(limpiar_mazo), nondet]) :-
    terna(a, b, c).

test(terna_mismo_mostro_mano_buscado,
     [setup(preparar_mazo), cleanup(limpiar_mazo), nondet]) :-
    terna(a, b, a).

test(terna_sin_copia_en_mazo,
     [setup(preparar_mazo), cleanup(limpiar_mazo), fail]) :-
    retractall(user:en_mazo(a, _)),
    terna(a, b, a).

test(terna_sin_puente_en_mazo,
     [setup(preparar_mazo), cleanup(limpiar_mazo), fail]) :-
    retractall(user:en_mazo(b, _)),
    terna(a, b, c).

test(terna_sin_mostro_en_mano,
     [setup(preparar_mazo), cleanup(limpiar_mazo), fail]) :-
    retractall(user:en_mano(a)),
    terna(a, b, c).

test(terna_con_conjuro,
     [setup(preparar_mazo), cleanup(limpiar_mazo), fail]) :-
    terna(a, mundo_chiquito, c).

test(copias_no_generan_ternas_repetidas,
     [setup(preparar_mazo), cleanup(limpiar_mazo),
      true(Ternas == [a-b-c])]) :-
    findall(a-b-c, terna(a, b, c), Ternas).

test(puentes_validos,
     [setup(preparar_mazo), cleanup(limpiar_mazo),
      true(Ps == [b])]) :-
    puentes(a, c, Ps).

test(puentes_inexistentes,
     [setup(preparar_mazo), cleanup(limpiar_mazo),
      true(Ps == [])]) :-
    puentes(a, d, Ps).

test(puentes_sin_duplicados,
     [setup(preparar_mazo), cleanup(limpiar_mazo),
      true(Ps == [b])]) :-
    assertz(user:en_mazo(b, 2)),
    puentes(a, c, Ps).

test(mundo_chiquito_ordenado,
     [setup(preparar_mazo), cleanup(limpiar_mazo),
      true(Texto == "a b a\na b c\nb a b\nb c b\nc b a\nc b c\n")]) :-
    with_output_to(string(Texto), mundo_chiquito).

test(mundo_chiquito_sin_duplicados,
     [setup(preparar_mazo), cleanup(limpiar_mazo),
      true(Texto == "a b a\na b c\nb a b\nb c b\nc b a\nc b c\n")]) :-
    assertz(user:en_mano(a)),
    assertz(user:en_mazo(b, 2)),
    with_output_to(string(Texto), mundo_chiquito).

test(mundo_chiquito_vacio,
     [setup(limpiar_mazo), cleanup(limpiar_mazo), fail]) :-
    mundo_chiquito.

:- end_tests(nucleo).


% ==================================================
% Pruebas de búsqueda
% ==================================================

:- begin_tests(busqueda).

test(cadena_directa,
     [setup(preparar_mazo), cleanup(limpiar_mazo),
      true(Cadena == [a, b])]) :-
    cadena_minima(a, b, Cadena).

test(cadena_indirecta,
     [setup(preparar_mazo), cleanup(limpiar_mazo),
      true(Cadena == [a, b, c])]) :-
    cadena_minima(a, c, Cadena).

test(cadena_inversa,
     [setup(preparar_mazo), cleanup(limpiar_mazo),
      true(Cadena == [c, b, a])]) :-
    cadena_minima(c, a, Cadena).

test(cadena_mismo_mostro,
     [setup(preparar_mazo), cleanup(limpiar_mazo),
      true(Cadena == [a])]) :-
    cadena_minima(a, a, Cadena).

test(cadena_inexistente,
     [setup(preparar_mazo), cleanup(limpiar_mazo), fail]) :-
    cadena_minima(a, d, _).

test(cadena_usa_catalogo,
     [setup(preparar_mazo), cleanup(limpiar_mazo),
      true(Cadena == [a, b, c])]) :-
    retractall(user:en_mazo(b, _)),
    cadena_minima(a, c, Cadena).

test(cadena_elige_camino_minimo,
     [setup(preparar_mazo), cleanup(limpiar_mazo),
      true(Cadena == [a, b, c])]) :-
    assertz(user:mostro(e, 3, luz, 2500)),
    assertz(user:mostro(f, 2, viento, 2500)),
    cadena_minima(a, c, Cadena).

test(cadena_no_devuelve_caminos_mayores,
     [setup(preparar_mazo), cleanup(limpiar_mazo),
      true(Cadenas == [[a, b, c]])]) :-
    assertz(user:mostro(e, 3, luz, 2500)),
    assertz(user:mostro(f, 2, viento, 2500)),
    findall(C, cadena_minima(a, c, C), Cadenas).

:- end_tests(busqueda).