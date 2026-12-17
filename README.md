# ci3661-p2-19-10543-20-10518
Proyecto #2 Laboratorio de Lenguajes de Programación (CI3661) Trimestre Sep-Dic 2026.

## Integrantes

- Daniela Gragirena 19-10543
- Daniel Quijada 20-10518

## Ejecución

```bash
swipl mundo_chiquito.pl
```

## Ejemplo de uso

Cargar el mazo original:

```prolog
?- cargar_mazo('mazos/best_card_game.pl').
```

Validar el mazo:

```prolog
?- mazo_valido.
```

Mostrar las ternas disponiles:

```prolog
?- mundo_chiquito.
```

Consultar cartas del catálogo:

```prolog
?- cartas(nivel > 5, L).
```

## Pruebas

```bash
swipl -g run_tests -t halt pruebas.pl
```

Se espera:

```
% All 100 tests passed in X seconds (X cpu)
```