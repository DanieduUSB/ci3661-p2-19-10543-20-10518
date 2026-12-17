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