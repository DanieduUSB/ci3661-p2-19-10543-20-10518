# Decisiones de diseño

## ADR 1 — Generación de ternas y eliminación de duplicados

**Autor:** Daniel

### Contexto

El predicado `mundo_chiquito/0` debe imprimir todas las jugadas válidas de Mundo Chiquito, ordenadas lexicográficamente y sin repeticiones. Prolog puede generar una misma solución varias veces cuando existen diferentes demostraciones de una relación, por ejemplo, cuando hay hechos repetidos en el catálogo, mazo o mano.

Además, la generación de ternas debe respetar la disponibilidad de las cartas y permitir que el mostro de la mano y el buscado tengan el mismo nombre únicamente cuando este último también esté en el mazo.

### Opciones consideradas

- Imprimir directamente cada solución de `terna/3` mediante backtracking.
- Reunir todas las ternas mediante `findall/3` y posteriormente utilizar `sort/2`.
- Utilizar `setof/3` para obtener directamente las ternas ordenadas y sin repetidos.

### Decisión

Se decidió utilizar `setof/3` en `mundo_chiquito/0`, representando cada terna mediante el término `M-P-B`.

El predicado `terna/3` se encarga de garantizar la validez de las jugadas, comprobando la presencia de M en la mano, de P y B en el mazo y la compatibilidad entre los pares correspondientes.

Las copias se representan mediante el segundo argumento de `en_mazo/2`, sin generar una solución por cada copia de una carta. No se exige que M y B sean distintos, ya que se permite esta situación.

### Consecuencias

Se separa la generación de jugadas de su presentación, manteniendo sencilla la implementación de `terna/3`. El uso de `setof/3` garantiza el orden y elimina las soluciones repetidas sin necesidad de utilizar cortes.

Como contrapartida, es necesario reunir todas las ternas antes de imprimirlas. Además, `setof/3` falla cuando no existen soluciones.

---