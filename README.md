# ¿Cuánto hay que reajustar un plan si cambian los datos?

Trabajo de Fin de Grado de Javier Maciá Davó: **El módulo de Lipschitz en la programación lineal**.
Grado en Estadística Empresarial, Universidad Miguel Hernández de Elche, 2025. Tutora: M. J. Cánovas.

[Memoria completa (PDF)](memoria/TFG-Modulo-de-Lipschitz-Javier-Macia.pdf) · [Publicación en el repositorio de la UMH](https://dspace.umh.es/server/api/core/bitstreams/7e7241f1-c61c-4d48-8f1c-339094b4c777/content)

## Qué hay en este repositorio

| Contenido | Para quién |
| --- | --- |
| [TFG](#en-un-minuto): el módulo de Lipschitz del conjunto factible | Memoria y código del trabajo presentado |
| [Segunda parte (borrador)](segunda-parte/README.md): cuánto se mueve la solución óptima | Lectura matemática, sin revisión externa |
| [Caso técnico: plan de medios por audiencias](casos/plan-medios-audiencias/README.md) | 8 canales y 23 restricciones, con datos simulados |
| [Caso sencillo: presupuesto anual de medios](casos/presupuesto-medios/README.md) | El que acompaña a la web |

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

## Otros dos ejemplos sencillos, de marketing

La fórmula solo mira los límites del plan, así que sirve igual para una campaña. Los datos de estos ejemplos son inventados y no forman parte de la memoria.

**Repartir un presupuesto** (`ejemplo_presupuesto.m`). Hay 10.000 € para buscadores (40 contactos por cada 1.000 €) y redes sociales (30 contactos), con un mínimo de 3.000 € en redes. El mejor reparto es 7.000 € y 3.000 €, con 370 contactos. El módulo es √5 ≈ 2,24.

| Límite que cambia en 1.000 € | Reparto válido más cercano | Distancia (miles de €) |
| --- | --- | --- |
| Baja el presupuesto | 6.000 € y 3.000 € | 1 |
| Sube el mínimo en redes | 6.000 € y 4.000 € | 1,41 |
| Las dos cosas a la vez | 5.000 € y 4.000 € | 2,24 |

Dos recortes pequeños que coinciden obligan a un ajuste mayor que cualquiera de ellos por separado. El módulo mide ese peor caso.

**Llegar a un mínimo de público** (`ejemplo_alcance.m`). Una campaña debe sumar 60.000 impactos. Un día en redes consigue 3.000 y cuesta 100 €; uno de vídeo, 4.000 y 200 €. Ya hay 3 días de vídeo contratados. Lo más barato son 16 días en redes y 3 de vídeo, por 2.200 €. El módulo es 0,2 días por cada 1.000 impactos: pedir 5.000 más exige mover el plan 1 como mínimo.

Los módulos de ejemplos distintos no se comparan entre sí, porque cada uno tiene sus unidades.

## Dos casos aplicados

Son desarrollos posteriores al TFG y no forman parte de la memoria.

**Caso técnico.** [Plan de medios por audiencias](casos/plan-medios-audiencias/README.md) reparte impresiones entre 8 canales al mínimo coste, con 23 restricciones y datos simulados. Calcula el plan válido más cercano y el nuevo óptimo, los módulos con pesos, el recorrido paramétrico, las regiones críticas, un certificado de infactibilidad y la frontera entre coste y movimiento.

**Caso sencillo.** [Optimizar un presupuesto de medios](casos/presupuesto-medios/README.md) reparte 1,79 millones de euros entre cinco canales. Modeliza el beneficio de cada uno con su curva de saturación, busca el reparto que más gana y calcula de dónde quitar si recortan el presupuesto. Es el caso que acompaña a la web.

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
\mathrm{lip}~F(\bar b, \bar x) = \frac{1}{d\left(0,\ \mathrm{conv}\lbrace a_i : i \in I_b(\bar x) \rbrace\right)}
$$

La fórmula es un teorema de Cánovas, Dontchev, López y Parra (2005). El trabajo explica la teoría necesaria, la lleva a MATLAB y la aplica al caso de la fábrica. El desarrollo está en el capítulo 2 de la memoria.

## Ejecutar el código

Hace falta MATLAB con Optimization Toolbox (probado en R2021a). Desde la carpeta `matlab`:

```matlab
caso_produccion       % el ejemplo de la fábrica
ejemplo_teorico       % el ejemplo del capítulo 2
ejemplo_presupuesto   % reparto entre dos canales
ejemplo_alcance       % campaña con alcance mínimo
comprobar             % verifica los resultados de la memoria y de los ejemplos
```

| Archivo | Contenido |
| --- | --- |
| `matlab/modulo_lipschitz.m` | Función que calcula el plan, las restricciones activas y el módulo |
| `matlab/caso_produccion.m` | Caso de la fábrica (capítulo 3) |
| `matlab/ejemplo_teorico.m` | Ejemplo teórico (capítulo 2) |
| `matlab/ejemplo_presupuesto.m` | Ejemplo sencillo: reparto de un presupuesto |
| `matlab/ejemplo_alcance.m` | Ejemplo sencillo: campaña con alcance mínimo |
| `matlab/comprobar.m` | Comprobación de resultados, con 300 cambios al azar en los límites |
| `matlab/dibujar_figura.m` | Genera la figura de esta página |
| `casos/plan-medios-audiencias/` | Caso técnico: plan de medios por audiencias, con datos simulados, código, figuras y comprobaciones |
| `casos/presupuesto-medios/` | Caso sencillo de presupuesto de medios, con sus datos, código y comprobaciones |
| `segunda-parte/` | Borrador sobre la solución óptima: texto, código y figura |
| `memoria/` | Memoria del TFG en PDF |

El código de la fábrica y del ejemplo teórico es una versión ordenada del que aparece en la memoria y da los mismos resultados.

## Referencias

1. D. Bertsimas y J. N. Tsitsiklis. *Introduction to Linear Optimization*. Athena Scientific, 1997.
2. M. J. Cánovas, A. L. Dontchev, M. A. López y J. Parra. Metric regularity of semi-infinite constraint systems. *Mathematical Programming, Series B*, 104, 329-346, 2005.
3. R. T. Rockafellar. *Convex Analysis*. Princeton University Press, 1970.
