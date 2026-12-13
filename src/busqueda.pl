:- ensure_loaded('nucleo.pl').

% cadena_minima(+X, +Y, -Cadena)
cadena_minima(X, Y, Cadena) :-
    bfs([[X]], Y, Inv),
    reverse(Inv, Cadena).

% bfs(+Cola, +Fin, -Cadena)
bfs([[Fin | Resto] | _], Fin, [Fin | Resto]).
bfs([[Actual | Resto] | Cola], Fin, Cadena) :-
    findall([Sig, Actual | Resto],
            ( compatibles(Actual, Sig),
              \+ member(Sig, [Actual | Resto]) ),
            Nuevos),
    append(Cola, Nuevos, Cola2),
    bfs(Cola2, Fin, Cadena).