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

procesar_termino(end_of_file, _).

procesar_termino(Termino, Stream) :-
    Termino \== end_of_file,
    assertz(Termino),
    leer_mazo(Stream).