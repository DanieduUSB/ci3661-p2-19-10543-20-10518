cargar_mazo(Archivo) :-
    open(Archivo, read, Stream),
    retractall(mostro(_, _, _, _)),
    retractall(conjunto(_)),
    retractall(en_mazo(_, _)),
    retractall(en_mano(_)),
    close(Stream).
    