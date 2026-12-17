:- ensure_loaded('catalogo.pl').

cargar_mazo(Archivo) :-
    open(Archivo, read, Stream),
    retractall(mostro(_, _, _, _)),
    retractall(conjuro(_)),
    retractall(en_mazo(_, _)),
    retractall(en_mano(_)),
    leer_mazo(Stream),
    close(Stream).

leer_mazo(Stream) :-
    read(Stream, Termino),
    procesar_termino(Termino, Stream).

procesar_termino(end_of_file, _) :-
    !. % Corte verde: la lectura terminó y no hay más hechos

procesar_termino(Termino, Stream) :-
    assertz(Termino),
    leer_mazo(Stream).

guardar_mazo(Archivo) :-
    open(Archivo, write, Stream),
    guardar_hechos(Stream),
    close(Stream).

guardar_hechos(Stream) :-
    forall(mostro(N, L, A, P),  escribir_hecho(Stream, mostro(N, L, A, P))),
    forall(conjuro(N),          escribir_hecho(Stream, conjuro(N))),
    forall(en_mazo(N, C),       escribir_hecho(Stream, en_mazo(N, C))),
    forall(en_mano(N),          escribir_hecho(Stream, en_mano(N))).

escribir_hecho(Stream, Hecho) :-
    writeq(Stream, Hecho),
    write(Stream, '.'),
    nl(Stream).