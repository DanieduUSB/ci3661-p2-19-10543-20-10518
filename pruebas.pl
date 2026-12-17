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

test(cadena_mostro_inexistente,
     [setup(preparar_mazo), cleanup(limpiar_mazo), fail]) :-
    cadena_minima(inexistente, inexistente, _).

test(cadena_conjuro,
     [setup(preparar_mazo), cleanup(limpiar_mazo), fail]) :-
    cadena_minima(mundo_chiquito, mundo_chiquito, _).

:- end_tests(busqueda).

% ==================================================
% Pruebas de validación
% ==================================================

:- begin_tests(validacion).

test(mazo_valido,
     [setup(preparar_mazo), cleanup(limpiar_mazo)]) :-
    mazo_valido.

test(mazo_invalido,
     [setup(preparar_mazo_invalido),
      cleanup(limpiar_mazo), fail]) :-
    mazo_valido.

test(sin_errores,
     [setup(preparar_mazo), cleanup(limpiar_mazo),
      true(Es == [])]) :-
    errores_mazo(Es).

test(copias_invalidas,
     [setup(preparar_mazo), cleanup(limpiar_mazo),
      true(Es == [copias_invalidas(d, 4)])]) :-
    assertz(user:en_mazo(d, 4)),
    errores_mazo(Es).

test(cero_copias,
     [setup(preparar_mazo), cleanup(limpiar_mazo),
      true(Es == [copias_invalidas(d, 0)])]) :-
    assertz(user:en_mazo(d, 0)),
    errores_mazo(Es).

test(repetida_en_mazo,
     [setup(preparar_mazo), cleanup(limpiar_mazo),
      true(Es == [repetida_en_mazo(a)])]) :-
    assertz(user:en_mazo(a, 2)),
    errores_mazo(Es).

test(desconocida_en_mazo,
     [setup(preparar_mazo), cleanup(limpiar_mazo),
      true(Es == [desconocida(x)])]) :-
    assertz(user:en_mazo(x, 1)),
    errores_mazo(Es).

test(desconocida_en_mano,
     [setup(preparar_mazo), cleanup(limpiar_mazo),
      true(Es == [desconocida(x)])]) :-
    assertz(user:en_mano(x)),
    errores_mazo(Es).

test(mano_no_mostro,
     [setup(preparar_mazo), cleanup(limpiar_mazo),
      true(Es == [mano_no_mostro(mundo_chiquito)])]) :-
    assertz(user:en_mano(mundo_chiquito)),
    errores_mazo(Es).

test(duplicada,
     [setup(preparar_mazo), cleanup(limpiar_mazo),
      true(Es == [duplicada(a)])]) :-
    assertz(user:mostro(a, 1, luz, 1000)),
    errores_mazo(Es).

test(duplicada_entre_mostro_y_conjuro,
     [setup(preparar_mazo), cleanup(limpiar_mazo),
      true(Es == [duplicada(d)])]) :-
    assertz(user:conjuro(d)),
    errores_mazo(Es).

test(nivel_superior,
     [setup(preparar_mazo), cleanup(limpiar_mazo),
      true(Es == [nivel_invalido(e, 13)])]) :-
    assertz(user:mostro(e, 13, luz, 1000)),
    errores_mazo(Es).

test(nivel_inferior,
     [setup(preparar_mazo), cleanup(limpiar_mazo),
      true(Es == [nivel_invalido(e, 0)])]) :-
    assertz(user:mostro(e, 0, luz, 1000)),
    errores_mazo(Es).

test(poder_negativo,
     [setup(preparar_mazo), cleanup(limpiar_mazo),
      true(Es == [poder_invalido(e, -100)])]) :-
    assertz(user:mostro(e, 1, luz, -100)),
    errores_mazo(Es).

test(poder_no_multiplo,
     [setup(preparar_mazo), cleanup(limpiar_mazo),
      true(Es == [poder_invalido(e, 1025)])]) :-
    assertz(user:mostro(e, 1, luz, 1025)),
    errores_mazo(Es).

test(atributo_invalido,
     [setup(preparar_mazo), cleanup(limpiar_mazo),
      true(Es == [atributo_invalido(e, hielo)])]) :-
    assertz(user:mostro(e, 1, hielo, 1000)),
    errores_mazo(Es).

test(valores_limite_validos,
     [setup(preparar_mazo), cleanup(limpiar_mazo),
      true(Es == [])]) :-
    assertz(user:mostro(e, 1, divino, 0)),
    assertz(user:mostro(f, 12, oscuridad, 50)),
    assertz(user:en_mazo(e, 1)),
    assertz(user:en_mazo(f, 3)),
    errores_mazo(Es).

test(todos_los_errores,
     [setup(preparar_mazo_invalido), cleanup(limpiar_mazo)]) :-
    sort([
        copias_invalidas(a, 4),
        repetida_en_mazo(a),
        desconocida(desconocida),
        mano_no_mostro(mundo_chiquito),
        duplicada(c),
        nivel_invalido(a, 13),
        poder_invalido(b, 1025),
        atributo_invalido(b, hielo)
    ], Esperados),
    errores_mazo(Es),
    assertion(Es == Esperados).

test(copias_no_enteras,
     [setup(preparar_mazo), cleanup(limpiar_mazo),
      true(Es == [copias_invalidas(d, 1.5)])]) :-
    assertz(user:en_mazo(d, 1.5)),
    errores_mazo(Es).

test(nivel_no_entero,
     [setup(preparar_mazo), cleanup(limpiar_mazo),
      true(Es == [nivel_invalido(e, abc)])]) :-
    assertz(user:mostro(e, abc, luz, 1000)),
    errores_mazo(Es).

test(poder_no_entero,
     [setup(preparar_mazo), cleanup(limpiar_mazo),
      true(Es == [poder_invalido(e, 150.5)])]) :-
    assertz(user:mostro(e, 1, luz, 150.5)),
    errores_mazo(Es).

:- end_tests(validacion).

% ==================================================
% Pruebas de carga y guardado
% ==================================================

:- begin_tests(archivos).

test(guardar_y_cargar,
     [setup(preparar_archivo(Archivo)),
      cleanup(limpiar_archivo(Archivo))]) :-
    estado_mazo(Antes),

    guardar_mazo(Archivo),
    limpiar_mazo,
    cargar_mazo(Archivo),

    estado_mazo(Despues),
    assertion(Antes == Despues).

test(cargar_reemplaza_hechos,
     [setup(preparar_archivo(Archivo)),
      cleanup(limpiar_archivo(Archivo))]) :-
    estado_mazo(Antes),
    guardar_mazo(Archivo),

    assertz(user:mostro(extra, 12, divino, 5000)),
    assertz(user:en_mazo(extra, 1)),
    assertz(user:en_mano(extra)),

    cargar_mazo(Archivo),

    estado_mazo(Despues),
    assertion(Antes == Despues).

test(guardar_conserva_duplicados,
     [setup(preparar_archivo(Archivo)),
      cleanup(limpiar_archivo(Archivo))]) :-
    assertz(user:en_mazo(a, 3)),
    assertz(user:mostro(a, 1, luz, 1000)),

    estado_mazo(Antes),

    guardar_mazo(Archivo),
    limpiar_mazo,
    cargar_mazo(Archivo),

    estado_mazo(Despues),
    assertion(Antes == Despues).

test(cargar_mazo_invalido,
     [setup(preparar_archivo(Archivo)),
      cleanup(limpiar_archivo(Archivo))]) :-
    preparar_mazo_invalido,
    estado_mazo(Antes),

    guardar_mazo(Archivo),
    limpiar_mazo,
    cargar_mazo(Archivo),

    estado_mazo(Despues),
    assertion(Antes == Despues).

test(guardar_nombres_con_espacios,
     [setup(preparar_archivo(Archivo)),
      cleanup(limpiar_archivo(Archivo))]) :-
    assertz(user:mostro('Mago Oscuro', 7, oscuridad, 2500)),
    assertz(user:en_mazo('Mago Oscuro', 1)),

    estado_mazo(Antes),

    guardar_mazo(Archivo),
    limpiar_mazo,
    cargar_mazo(Archivo),

    estado_mazo(Despues),
    assertion(Antes == Despues).

test(guardar_y_cargar_mazo_vacio,
     [setup(preparar_archivo(Archivo)),
      cleanup(limpiar_archivo(Archivo))]) :-
    limpiar_mazo,
    guardar_mazo(Archivo),

    preparar_mazo,
    cargar_mazo(Archivo),

    estado_mazo(Estado),
    assertion(Estado == []).

:- end_tests(archivos).

% ==================================================
% Pruebas de evaluación de condiciones
% ==================================================

:- begin_tests(condiciones).

test(igualdad,
     [setup(preparar_mazo), cleanup(limpiar_mazo),
      true(L == [a, b])]) :-
    cartas(nivel = 1, L).

test(desigualdad,
     [setup(preparar_mazo), cleanup(limpiar_mazo),
      true(L == [b, c, d])]) :-
    cartas(atributo \= luz, L).

test(mayor_que,
     [setup(preparar_mazo), cleanup(limpiar_mazo),
      true(L == [c, d])]) :-
    cartas(nivel > 1, L).

test(menor_que,
     [setup(preparar_mazo), cleanup(limpiar_mazo),
      true(L == [a, b])]) :-
    cartas(poder < 2000, L).

test(mayor_o_igual,
     [setup(preparar_mazo), cleanup(limpiar_mazo),
      true(L == [c, d])]) :-
    cartas(poder >= 2000, L).

test(menor_o_igual,
     [setup(preparar_mazo), cleanup(limpiar_mazo),
      true(L == [a, b, c])]) :-
    cartas(nivel =< 2, L).

test(negacion,
     [setup(preparar_mazo), cleanup(limpiar_mazo),
      true(L == [a, d])]) :-
    cartas(no atributo = agua, L).

test(conjuncion,
     [setup(preparar_mazo), cleanup(limpiar_mazo),
      true(L == [b])]) :-
    cartas(nivel = 1 y atributo = agua, L).

test(disyuncion,
     [setup(preparar_mazo), cleanup(limpiar_mazo),
      true(L == [a, b, c])]) :-
    cartas(atributo = luz o atributo = agua, L).

test(precedencia_y_o,
     [setup(preparar_mazo), cleanup(limpiar_mazo),
      true(L == [a, b])]) :-
    cartas(atributo = luz o atributo = agua y nivel = 1, L).

test(precedencia_no_y,
     [setup(preparar_mazo), cleanup(limpiar_mazo),
      true(L == [c])]) :-
    cartas(no nivel = 1 y atributo = agua, L).

test(resultados_sin_repeticiones,
     [setup(preparar_mazo), cleanup(limpiar_mazo),
      true(L == [a, b, c])]) :-
    cartas(nivel = 1 o atributo = agua, L).

test(sin_resultados,
     [setup(preparar_mazo), cleanup(limpiar_mazo),
      true(L == [])]) :-
    cartas(nivel > 12, L).

test(cartas_fuera_del_mazo,
     [setup(preparar_mazo), cleanup(limpiar_mazo),
      true(L == [d])]) :-
    cartas(atributo = fuego, L).

test(comparacion_aritmetica_invalida,
     [setup(preparar_mazo), cleanup(limpiar_mazo),
      true(L == [])]) :-
    cartas(atributo > luz, L).

:- end_tests(condiciones).

% ==================================================
% Pruebas de DCG
% ==================================================

:- begin_tests(consultas).

test(consulta_ternas,
     [true(C == ternas(kyubey))]) :-
    leer_consulta("ternas con kyubey", C).

test(consulta_puentes,
     [true(C == puentes(madoka, homura))]) :-
    leer_consulta("puentes de madoka a homura", C).

test(consulta_cadena,
     [true(C == cadena(kyubey, walpurgis))]) :-
    leer_consulta("cadena de kyubey a walpurgis", C).

test(consulta_cartas_igualdad,
     [true(C == cartas(nivel = 7))]) :-
    leer_consulta("cartas con nivel 7", C).

test(consulta_mayor_que,
     [true(C == cartas(nivel > 5))]) :-
    leer_consulta("cartas con nivel mayor que 5", C).

test(consulta_menor_que,
     [true(C == cartas(poder < 2000))]) :-
    leer_consulta("cartas con poder menor que 2000", C).

test(consulta_atributo,
     [true(C == cartas(atributo = luz))]) :-
    leer_consulta("cartas con atributo luz", C).

test(consulta_cuantas,
     [true(C == cuantas(atributo = agua))]) :-
    leer_consulta("cuantas cartas con atributo agua", C).

test(consulta_cuantas_tilde,
     [true(C == cuantas(atributo = agua))]) :-
    leer_consulta("cuántas cartas con atributo agua", C).

test(consulta_mayusculas,
     [true(C == ternas(madoka))]) :-
    leer_consulta("TERNAS CON MADOKA", C).

test(consulta_espacios_extra,
     [true(C == puentes(madoka, homura))]) :-
    leer_consulta("  puentes   de madoka  a   homura  ", C).

test(consulta_mayusculas_y_tilde,
     [true(C == cuantas(nivel = 5))]) :-
    leer_consulta("CUÁNTAS CARTAS CON NIVEL 5", C).

test(precedencia_no_y,
     [true(C == cartas(y(no(=(atributo, luz)), >(nivel, 5))))]) :-
    leer_consulta(
        "cartas con no atributo luz y nivel mayor que 5",
        C).

test(precedencia_y_o,
     [true(C == cartas(o(=(atributo, luz),
                        y(=(atributo, agua), >(nivel, 5))))),
      nondet]) :-
    leer_consulta(
        "cartas con atributo luz o atributo agua y nivel mayor que 5",
        C).

test(precedencia_completa,
     [true(C == cartas(o(=(atributo, luz),
                        y(>(nivel, 5), no(=(atributo, oscuridad)))))),
      nondet]) :-
    leer_consulta(
        "cartas con atributo luz o nivel mayor que 5 y no atributo oscuridad",
        C).

test(asociatividad_o,
     [true(C == cartas(o(=(atributo, luz),
                        o(=(atributo, agua), =(atributo, fuego))))),
      nondet]) :-
    leer_consulta(
        "cartas con atributo luz o atributo agua o atributo fuego",
        C).

test(asociatividad_y,
     [true(C == cartas(y(>(nivel, 5),
                        y(=(atributo, luz), >(poder, 2000))))),
      nondet]) :-
    leer_consulta(
        "cartas con nivel mayor que 5 y atributo luz y poder mayor que 2000",
        C).

test(negacion_multiple,
     [true(C == cartas(no(no(=(atributo, luz))))), nondet]) :-
    leer_consulta("cartas con no no atributo luz", C).

test(consulta_invalida, [fail]) :-
    leer_consulta("hola mundo", _).

test(consulta_incompleta, [fail]) :-
    leer_consulta("puentes de madoka a", _).

test(condicion_incompleta, [fail]) :-
    leer_consulta("cartas con nivel mayor que", _).

test(nivel_no_numerico, [fail]) :-
    leer_consulta("cartas con nivel abc", _).

test(caracteristica_invalida, [fail]) :-
    leer_consulta("cartas con defensa 1000", _).

test(tokens_sobrantes, [fail]) :-
    leer_consulta("ternas con kyubey palabras extra", _).

:- end_tests(consultas).

% ==================================================
% Pruebas de integración
% ==================================================

:- begin_tests(integracion).

test(leer_y_evaluar_cartas,
     [setup(preparar_mazo), cleanup(limpiar_mazo),
      true(L == [b])]) :-
    leer_consulta(
        "cartas con nivel 1 y atributo agua",
        cartas(Cond)),
    cartas(Cond, L).

test(leer_y_contar_cartas,
     [setup(preparar_mazo), cleanup(limpiar_mazo),
      true(N == 3)]) :-
    leer_consulta(
        "cuántas cartas con atributo luz o atributo agua",
        cuantas(Cond)),
    cartas(Cond, L),
    length(L, N).

test(leer_y_buscar_puentes,
     [setup(preparar_mazo), cleanup(limpiar_mazo),
      true(Ps == [b])]) :-
    leer_consulta(
        "puentes de a a c",
        puentes(M, B)),
    puentes(M, B, Ps).

test(leer_y_buscar_cadena,
     [setup(preparar_mazo), cleanup(limpiar_mazo),
      true(Cadena == [a, b, c])]) :-
    leer_consulta(
        "cadena de a a c",
        cadena(X, Y)),
    cadena_minima(X, Y, Cadena).

:- end_tests(integracion).