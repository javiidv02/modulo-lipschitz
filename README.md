# ¿Cuánto hay que reajustar un plan si cambian los datos?

Trabajo de Fin de Grado de Javier Maciá Davó: **El módulo de Lipschitz en la programación lineal**.
Grado en Estadística Empresarial, Universidad Miguel Hernández de Elche, 2025. Tutora: M. J. Cánovas.

[Memoria completa (PDF)](memoria/TFG-Modulo-de-Lipschitz-Javier-Macia.pdf) · [Publicación en el repositorio de la UMH](https://dspace.umh.es/server/api/core/bitstreams/7e7241f1-c61c-4d48-8f1c-339094b4c777/content)

## En un minuto

Una empresa calcula su plan de producción con unos datos: cuánta materia prima tiene, cuánto puede fabricar y qué pedidos debe servir. Si uno de esos datos cambia, el plan puede dejar de cumplir las condiciones.

Este trabajo calcula un número que responde a una pregunta: **por cada unidad que cambie un límite, ¿cuánto hay que mover el plan, como mucho, para que vuelva a ser válido?** Ese número se llama *módulo de Lipschitz*. Cuanto más pequeño es, menos hay que tocar el plan.

## El ejemplo: una fábrica con dos productos

Fabricar una unidad de P1 cuesta 5 € y una de P2, 4 €. Se quiere gastar lo mínimo cumpliendo cada día estas condiciones:

- Hay 100 kg de materia prima. P1 gasta 2 kg por unidad y P2, 1 kg.
- Se pueden fabricar como máximo 40 unidades de P1 y 60 de P2.
- Hay que servir al menos 30 unidades en total.

![A la izquierda, la zona con todos los planes de producción posibles y el más barato. A la derecha, el plan actual y el plan válido más cercano cuando la demanda mínima sube de 30 a 35 unidades.](figuras/caso-produccion.png)

| Resultado | Valor | Qué significa |
| --- | --- | --- |
| Plan más barato | 0 de P1 y 30 de P2 | Cuesta 120 € al día. |
| Condición que manda | Demanda mínima | Es la única de los límites estudiados que se cumple sin margen. |
| Coste de una unidad más de demanda | 4 € | Es lo que cuesta fabricar una unidad más de P2. |
| Módulo de Lipschitz | 0,7071 | Por cada unidad que cambie un límite, basta mover el plan 0,71 como mucho. |

**Cómo se usa.** Si la demanda mínima sube 5 unidades, el módulo anticipa un ajuste de 0,7071 × 5 = 3,54. Al calcularlo, el plan válido más cercano es fabricar 2,5 unidades más de cada producto, y está justo a esa distancia.

**Qué no dice.** Indica cuánto hay que moverse para volver a cumplir las condiciones, no cuál es el nuevo plan más barato. Ese sería fabricar 35 unidades de P2, por 140 €. Además, es una medida local: vale para cambios pequeños alrededor del plan estudiado.

## Vocabulario

| Término | En palabras sencillas |
| --- | --- |
| Programación lineal | Método para encontrar la mejor decisión, por ejemplo la más barata, cuando hay límites que respetar. |
| Conjunto factible | Todos los planes que cumplen las condiciones. Es la zona sombreada de la figura. |
| Restricción activa | Condición que el plan cumple justo, sin margen. |
| Perturbación | Cambio pequeño en uno de los datos. |
| Propiedad de Aubin | Garantía de que un cambio pequeño en los datos solo obliga a un ajuste proporcional del plan. |
| Módulo de Lipschitz | El número que mide esa proporción. |

## Cómo se calcula

1. `linprog` encuentra el mejor plan y se identifican las restricciones activas.
2. `quadprog` calcula la distancia del origen a la envoltura convexa de los coeficientes de esas restricciones.
3. El módulo es el inverso de esa distancia.

$$
\operatorname{lip} F(\bar b, \bar x) = \frac{1}{d\left(0,\ \operatorname{conv}\lbrace a_i : i \in I_b(\bar x) \rbrace\right)}
$$

La fórmula es un teorema de Cánovas, Dontchev, López y Parra (2005). El trabajo explica la teoría necesaria, la lleva a MATLAB y la aplica al caso de la fábrica. El desarrollo está en el capítulo 2 de la memoria.

## Ejecutar el código

Hace falta MATLAB con Optimization Toolbox (probado en R2021a). Desde la carpeta `matlab`:

```matlab
caso_produccion   % el ejemplo de la fábrica
ejemplo_teorico   % el ejemplo del capítulo 2
comprobar         % verifica que los resultados coinciden con la memoria
```

| Archivo | Contenido |
| --- | --- |
| `matlab/modulo_lipschitz.m` | Función que calcula el plan, las restricciones activas y el módulo |
| `matlab/caso_produccion.m` | Caso de la fábrica (capítulo 3) |
| `matlab/ejemplo_teorico.m` | Ejemplo teórico (capítulo 2) |
| `matlab/comprobar.m` | Comprobación de resultados, con 300 cambios al azar en los límites |
| `matlab/dibujar_figura.m` | Genera la figura de esta página |
| `memoria/` | Memoria del TFG en PDF |

El código es una versión ordenada del que aparece en la memoria y da los mismos resultados.

## Referencias

1. D. Bertsimas y J. N. Tsitsiklis. *Introduction to Linear Optimization*. Athena Scientific, 1997.
2. M. J. Cánovas, A. L. Dontchev, M. A. López y J. Parra. Metric regularity of semi-infinite constraint systems. *Mathematical Programming, Series B*, 104, 329-346, 2005.
3. R. T. Rockafellar. *Convex Analysis*. Princeton University Press, 1970.
