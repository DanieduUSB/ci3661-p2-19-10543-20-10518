:- ensure_loaded('nucleo.pl').

% cadena_minima(+X, +Y, -Cadena)
cadena_minima(X, Y, Cadena) :-
    % Cortes verdes (ambos once)): Únicamente comprueban existencia
    once(mostro(X, _, _, _)),
    once(mostro(Y, _, _, _)),
    % Corte rojo (once): BFS encuentra primero un camino mínimo. Se descartan las soluciones
    % posteriores que podrían corresponder a caminos de mayor longitud.
    once(bfs([[X]], Y, Inv)),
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