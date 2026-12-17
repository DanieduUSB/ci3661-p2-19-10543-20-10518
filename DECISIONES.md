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

## ADR 2 — Reconocimiento de consultas y precedencia de operadores

**Autor:** Daniel

### Contexto

Las consultas deben reconocerse mediante una DCG y traducirse a términos de Prolog. Las condiciones pueden contener los conectores `no`, `y` y `o`, respetando su precedencia y asociatividad.

### Opciones consideradas

- Utilizar una única regla gramatical para reconocer todos los conectores.
- Reconocer las condiciones sin considerar la precedencia y reorganizar posteriormente el término obtenido.
- Estratificar la gramática en diferentes niveles según la precedencia de los operadores.

### Decisión

Se decidió dividir la gramática en los predicados `condicion_o`, `condicion_y`, `condicion_no` y `condicion_simple`.

Cada nivel reconoce las expresiones de mayor precedencia antes de procesar su propio operador, De manera que `no` tiene mayor precedencia que `y`, y este tiene mayor precedencia que `o`.

Los operadores binarios se implementan mediante recursión por la derecha, respetando la asociatividad establecida por su declaración `xfy`.

Antes de aplicar la DCG, el texto se convierte a minúsculas y se divide en una lista de tokens. Las condiciones simples se construyen mediante el operador `=..`, generando términos compatibles con `cartas/2`.

### Consecuencias

La división permite obtener directamente la estructura correcta de las condiciones, sin necesidad de reorganizar los términos después de reconocerlos.

Se evita la recursión por la izquierda, que podría provocar una búsqueda infinita al realizar llamadas recursivas sin consumir tokens.

La gramática resulta más extensa que una implementación con una única regla, pero facilita su comprensión.

---

## ADR 3 — Representación de la frontera en la búsqueda en anchura

**Autor:** Daniel

### Contexto

El predicado `cadena_minima/3` debe encontrar un camino de longitud mínima entre dos mostros compatibles, utilizando búsqueda en anchura. El algoritmo debe terminar incluso cuando existan ciclos o cuando el destino sea inalcanzable.

### Opciones consideradas

- Representar la frontera mediante una cola de caminos completos.
- Representar únicamente los nodos pendientes y almacenar información adicional sobre sus predecesores.
- Mantener una lista global de nodos visitados para evitar explorar un mismo nodo mediante caminos diferentes.

### Decisión

Se decidió representar la frontera mediante una lista de caminos invertidos. Cada camino almacena el mostro actual en la cabeza y los mostros recorridos anteriormente en la cola.

Para expandir un camino se utiliza `findall/3`, obteniendo todos los mostros compatibles con el actual que no estén presentes en dicho camino. Los nuevos caminos se agregan al final de la frontera mediante `append/3`.

Cuando se alcanza el destino, se utiliza `reverse/2` para recuperar el orden original del camino.

### Consecuencias

La representación permite agregar un nuevo mostro a un camino mediante unificación, sin recorrer toda la lista.

La comprobación de los mostros previamente visitados dentro de cada camino evita los ciclos, y debido a que el catálogo es finito, existe una cantidad finita de caminos sin repeticiones, garantizando la terminación de la búsqueda.

Como desventaja, un mismo mostro puede explorarse mediante diferentes caminos, aumentando el consumo de memoria y el tiempo de ejecución frente a una implementación con visitados globales.