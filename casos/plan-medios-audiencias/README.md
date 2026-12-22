# Plan de medios por audiencias: estabilidad de la solución de un programa lineal

> **Todos los datos son simulados.** Precios, audiencias, inventarios y objetivos son cifras verosímiles en orden de magnitud. No proceden de ninguna empresa ni de ninguna fuente. El caso sirve para enseñar el método, no para decidir una compra de medios.

Una campaña de lanzamiento reparte impresiones entre ocho canales al mínimo coste. Cuando el plan ya está cerrado cambian los datos. Este caso calcula cuánto hay que moverlo para que vuelva a ser válido, cuánto para que vuelva a ser el mejor y qué cuesta quedarse en medio.

Aplica el [módulo de Lipschitz](../../README.md) de mi TFG y la [segunda parte](../../segunda-parte/README.md) sobre la solución óptima. Es un desarrollo posterior y no forma parte de la memoria. Hay una [versión sencilla](../presupuesto-medios/README.md), con otro problema, para una primera lectura.

## Resultados principales

- El plan óptimo compra 128,2 millones de impresiones por 1.035,4 miles de euros. Es un vértice con 8 restricciones activas y 8 variables.
- Cerca del plan actual, por cada punto que cambien los límites, basta mover el plan 1,12 millones de impresiones para que siga siendo válido. Para que siga siendo óptimo puede hacer falta mover 4,59.
- En un escenario con más objetivo joven y menos inventario de YouTube, el plan válido más cercano está a 11,16 millones y cuesta 1.265,0 miles de euros. El nuevo óptimo está a 14,61 y cuesta 1.210,8.
- Al avanzar ese escenario, el coste de un millón más de impactos jóvenes pasa de 18,4 a 72,4 miles de euros. A partir de t = 1,379 no existe ningún plan válido.
- El plan aguanta cambios simultáneos de hasta un 4,96 % en todos los precios. Más allá puede saltar a otro vértice.

![Polígonos de planes válidos antes y después del cambio en el plano que contiene el plan actual, el plan válido más cercano y el nuevo óptimo, con las dos distancias.](figuras/2-distancias.png)

Cómo leerla: es un corte del conjunto factible por el plano de los tres planes, así que las distancias están a escala real. El polígono azul son los planes válidos antes del cambio y el naranja los válidos después. Las líneas discontinuas unen planes del mismo coste.

## Planteamiento

La variable $`x_j`$ son los millones de impresiones del canal $j$. El coste $`c_j`$ es el CPM en euros, que equivale a miles de euros por millón de impresiones.

$$
\min_{x \in \mathbb{R}^8} \ c^{\top}x \quad \text{sujeto a} \quad Ax \le b
$$

Cada canal aporta, por millón de impresiones:

| $j$ | Canal | CPM (€) | Impactos 18-34 (M) | Impactos 35-54 (M) | Impactos 55+ (M) | Vídeos completos (M) | Clics (miles) | Tope (M) |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | TV lineal | 7,5 | 0,10 | 0,32 | 0,58 | 0,85 | 0 | sin tope |
| 2 | TV conectada | 24 | 0,28 | 0,42 | 0,30 | 0,95 | 0 | 10 |
| 3 | YouTube | 9,5 | 0,36 | 0,38 | 0,26 | 0,45 | 0,8 | 20 |
| 4 | Redes sociales | 6,5 | 0,48 | 0,36 | 0,16 | 0,12 | 6 | 26 |
| 5 | Audio digital | 13 | 0,38 | 0,40 | 0,22 | 0 | 0,3 | 13 |
| 6 | Exterior digital | 10 | 0,30 | 0,42 | 0,28 | 0 | 0 | 11 |
| 7 | Display | 3,2 | 0,24 | 0,40 | 0,36 | 0 | 1,2 | sin tope |
| 8 | Prensa digital | 8,5 | 0,14 | 0,38 | 0,48 | 0 | 2,5 | 12 |

Las 15 restricciones del problema, escritas como $`a_i^{\top}x \le b_i`$ en este orden, con $`T=\sum_j x_j`$:

| $i$ | Restricción | Forma $`a_i^{\top}x \le b_i`$ | $`b_i`$ | $`w_i`$ |
| --- | --- | --- | --- | --- |
| 1 | Al menos 35 M de impactos 18-34 | menos impactos 18-34 | −35 | 35 |
| 2 | Al menos 47 M de impactos 35-54 | menos impactos 35-54 | −47 | 47 |
| 3 | Al menos 40 M de impactos 55+ | menos impactos 55+ | −40 | 40 |
| 4 | Al menos 50 M de vídeos completos | menos vídeos | −50 | 50 |
| 5 | Al menos 170.000 clics | menos clics | −170 | 170 |
| 6 | Inventario de TV conectada | $`x_2`$ | 10 | 10 |
| 7 | Inventario de YouTube | $`x_3`$ | 20 | 20 |
| 8 | Inventario de redes | $`x_4`$ | 26 | 26 |
| 9 | Inventario de audio | $`x_5`$ | 13 | 13 |
| 10 | Inventario de exterior | $`x_6`$ | 11 | 11 |
| 11 | Inventario de prensa | $`x_8`$ | 12 | 12 |
| 12 | Contrato mínimo de TV lineal: 16 M | $`-x_1`$ | −16 | 16 |
| 13 | Display como máximo el 15 % del total | $`x_7-0{,}15\,T`$ | 0 | 0 |
| 14 | Redes y YouTube como máximo el 40 % | $`x_3+x_4-0{,}40\,T`$ | 0 | 0 |
| 15 | TV lineal como máximo el 30 % | $`x_1-0{,}30\,T`$ | 0 | 0 |

Se añaden las 8 condiciones $`-x_j \le 0`$, filas 16 a 23, con $`w_i=0`$.

### Cómo se mide un cambio

Los límites tienen unidades distintas, así que se usan cambios relativos. Cada límite puede cambiar como mucho $`t\,w_i`$:

$$
\Vert \Delta b \Vert_w = \max_{w_i>0} \frac{\vert \Delta b_i \vert}{w_i}, \qquad \Delta b_i = 0 \ \text{si} \ w_i = 0
$$

En los 12 límites que son datos, $`w_i=\vert b_i\vert`$. Las tres cuotas y la no negatividad son reglas internas y no se perturban. Un cambio de tamaño $t=0{,}01$ se llama aquí **un punto**. El movimiento del plan se mide con la distancia euclídea, en millones de impresiones.

## Plan óptimo y precios sombra

El primal y su dual son:

$$
\min \lbrace c^{\top}x : Ax \le b \rbrace = \max \lbrace -b^{\top}\lambda : A^{\top}\lambda = -c,\ \lambda \ge 0 \rbrace
$$

Las condiciones KKT en $`\bar x`$ son:

$$
c + A^{\top}\lambda = 0, \qquad \lambda \ge 0, \qquad A\bar x \le b, \qquad \lambda_i \left( a_i^{\top}\bar x - b_i \right) = 0
$$

La solución es:

| Canal | TV lineal | TV conectada | YouTube | Redes | Audio | Exterior | Display | Prensa | Total |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| $`\bar x_j`$ (M) | 38,45 | 5,47 | 20,00 | 26,00 | 3,77 | 11,00 | 19,23 | 4,26 | 128,18 |

El coste es 1.035,4 miles de euros. Hay exactamente 8 restricciones activas, $`D=\lbrace 1,2,4,7,8,10,13,15 \rbrace`$, con filas linealmente independientes. El vértice no está degenerado y

$$
\bar x = A_D^{-1} b_D, \qquad \lambda_D = -A_D^{-\top} c > 0
$$

Como todos los multiplicadores son estrictamente positivos, la solución del primal es única.

| Restricción activa | $`\lambda_i`$ (miles de € por unidad) | Sobrecoste por endurecerla un 1 % (miles de €) |
| --- | --- | --- |
| Impactos 18-34 | 18,44 | 6,46 |
| Impactos 35-54 | 3,67 | 1,72 |
| Vídeos completos | 13,44 | 6,72 |
| Inventario de YouTube | 9,11 | 1,82 |
| Inventario de redes | 9,81 | 2,55 |
| Inventario de exterior | 1,60 | 0,18 |
| Cuota de display (15 %) | 7,22 | regla fija |
| Cuota de TV lineal (30 %) | 11,47 | regla fija |

Las restricciones no activas tienen holgura: 6,18 M de impactos 55+, 36.860 clics, 4,53 M de TV conectada, 9,23 M de audio, 7,74 M de prensa, 22,45 M sobre el contrato de TV y 5,27 M en la cuota de plataformas.

## El conjunto factible en tres dimensiones

El conjunto factible $`\mathcal F(b)`$ es un poliedro de $`\mathbb{R}^8`$ y no se puede dibujar entero. Cinco restricciones están activas en todo el recorrido que se estudia más abajo: los inventarios de YouTube, redes y exterior y las cuotas de display y TV lineal. Fijarlas en igualdad define una cara de $`\mathcal F(b)`$ con $8-5=3$ grados de libertad: TV conectada, audio y prensa.

$$
x_3=b_7,\quad x_4=b_8,\quad x_6=b_{10},\quad T=\frac{b_7+b_8+b_{10}+x_2+x_5+x_8}{0{,}55},\quad x_1=0{,}30\,T,\quad x_7=0{,}15\,T
$$

La reducción es exacta: no es una proyección ni una aproximación. Con los datos de partida la cara tiene 14 vértices. En el escenario de la sección siguiente queda un tetraedro.

![Dos poliedros en los ejes TV conectada, audio y prensa: antes del cambio, con 14 vértices, y después, un tetraedro, con el recorrido del óptimo.](figuras/1-politopo.png)

Cómo leerla: cada punto es un plan completo, porque los otros cinco canales quedan determinados. A la derecha, la línea oscura es el camino del óptimo y los cuadrados son los cambios de base. El contorno punteado es el poliedro de partida. El plan válido más cercano no está en esta cara, porque no agota la cuota de TV (40,88 M frente a un máximo de 43,49 M).

## Qué pasa si cambian los límites

El escenario es $`b(t)=b+t\,\Delta`$. En $t=1$ el objetivo de impactos 18-34 sube un 12 % (de 35 a 39,2 M) y el inventario de YouTube baja un 20 % (de 20 a 16 M). El plan actual incumple esas dos condiciones.

Hay dos preguntas distintas:

1. **Seguir siendo válido.** El plan válido más cercano es la proyección euclídea sobre el nuevo conjunto factible:

$$
\min_x \ \tfrac12 \Vert x-\bar x \Vert^2 \quad \text{sujeto a} \quad Ax \le b(1)
$$

2. **Seguir siendo óptimo.** Se resuelve de nuevo el programa lineal con $`b(1)`$.

| Canal (M de impresiones) | Plan actual | Válido más cercano | Nuevo óptimo |
| --- | --- | --- | --- |
| TV lineal | 38,45 | 40,88 | 44,84 |
| TV conectada | 5,47 | 10,00 | 4,20 |
| YouTube | 20,00 | 16,00 | 16,00 |
| Redes sociales | 26,00 | 26,00 | 26,00 |
| Audio digital | 3,77 | 11,85 | 13,00 |
| Exterior digital | 11,00 | 11,00 | 11,00 |
| Display | 19,23 | 21,75 | 22,42 |
| Prensa digital | 4,26 | 7,50 | 12,00 |
| Total | 128,18 | 144,98 | 149,45 |
| Coste (miles de €) | 1.035,4 | 1.265,0 | 1.210,8 |
| Distancia al plan actual (M) | 0 | 11,16 | 14,61 |

El plan más parecido al contratado cuesta 54,2 miles de euros más que el óptimo. El óptimo exige mover 3,45 M más.

### Módulo del conjunto factible

Mide el peor movimiento necesario para seguir siendo válido, por unidad de cambio y cerca de $`\bar x`$. Con pesos y con $`I`$ el conjunto de índices activos:

$$
\mathrm{lip}\,\mathcal F = \max \lbrace w_I^{\top}y : y \ge 0,\ \Vert A_I^{\top}y \Vert \le 1 \rbrace = \frac{1}{\min \lbrace \Vert A_I^{\top}y \Vert : w_I^{\top}y=1,\ y \ge 0 \rbrace}
$$

Con $`w_i=1`$ es la fórmula del TFG, $`1/d(0,\mathrm{conv}\lbrace a_i : i \in I \rbrace)`$. Cuando hay filas con $`w_i=0`$, la envoltura convexa pasa a ser $`\mathrm{conv}\lbrace a_i/w_i : w_i>0 \rbrace + \mathrm{cone}\lbrace a_i : w_i=0 \rbrace`$.

Resultado: $`\mathrm{lip}\,\mathcal F=112{,}33`$, es decir, **1,12 M de impresiones por punto**. Se alcanza al endurecer a la vez todos los límites activos.

### Módulo de la solución óptima

Mientras la base $`D`$ no cambie, el óptimo es lineal en los límites, $`x(b)=A_D^{-1}b_D`$. Su mayor variación por unidad de cambio es:

$$
\mathrm{lip}\,\mathcal S = \max_{s \in \lbrace -1,1 \rbrace^{8}} \left\Vert A_D^{-1}\left( w_D \circ s \right) \right\Vert
$$

Resultado: $`\mathrm{lip}\,\mathcal S=459{,}23`$, es decir, **4,59 M por punto**, cuatro veces más que para seguir siendo válido. El peor caso combina endurecer los impactos 18-34 y los vídeos, relajar los 35-54, reducir los inventarios de YouTube y redes y ampliar el de exterior.

Este resultado es el teorema del caso en que cambian límites y costes, con pesos. La condición de Nürnberger se cumple porque hay un único conjunto KKT minimal $`D`$ y tiene 8 elementos. No depende de la proposición de la segunda parte que está pendiente de revisión.

**Alcance.** Los dos módulos son valores locales. La fórmula $`x(b)=A_D^{-1}b_D`$ está garantizada para cualquier combinación de cambios de hasta un 1,12 %. La primera condición que puede romperse es que la prensa llegue a cero. El escenario completo es mucho mayor que ese radio, así que hace falta seguirlo tramo a tramo.

## Recorrido del óptimo y regiones críticas

Se sigue $`x(t)`$ de forma exacta, sin rejilla. En una base $`D`$, con $`N`$ las restricciones restantes:

$$
x(t)=A_D^{-1}\left( b_D+t\,\Delta_D \right), \qquad h_e(t)=b_e+t\,\Delta_e-a_e^{\top}x(t) \ge 0, \quad e \in N
$$

El primer $t$ en que una holgura $`h_e`$ llega a cero marca el fin del tramo (test de la razón). La restricción $`e`$ entra en la base. Para decidir cuál sale se escribe $`a_e=A_D^{\top}\alpha`$ y se hace un pivote dual:

$$
k^{\ast}=\arg\min_{\alpha_k>0} \frac{\lambda_k}{\alpha_k}
$$

Resultan cuatro tramos, con cambios en $t=0{,}216$, $`0{,}561`$ y $`0{,}865`$:

| Tramo | $t$ | Entra | Sale | Coste (miles de €) | lip S (M/punto) | lip F (M/punto) | 1 M más de impactos 18-34 (miles de €) | Margen de CPM |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | 0 a 0,216 | | | 1.035,4 a 1.060,0 | 4,59 | 1,12 | 18,4 | 4,96 % |
| 2 | 0,216 a 0,561 | prensa = 0 | impactos 35-54 | 1.060,0 a 1.106,2 | 2,03 | 1,12 | 23,0 | 4,96 % |
| 3 | 0,561 a 0,865 | tope de audio | prensa = 0 | 1.106,2 a 1.158,9 | 6,26 | 1,74 | 30,8 | 4,96 % |
| 4 | 0,865 a 1,379 | tope de prensa | vídeos completos | 1.158,9 a 1.356,9 | 2,00 | 2,00 | 72,4 | 15,11 % |

En cada cambio de base hay 9 restricciones activas y dos conjuntos KKT minimales, los de los dos tramos. Ambos tienen 8 elementos y cada uno se puede aislar perturbando solo límites con $`w_i>0`$. Por eso el módulo de la solución en ese punto es exactamente el máximo de los dos: 4,59, 6,26 y 6,26. El módulo factible con las 9 filas vale 1,12, 1,74 y 2,00.

![Arriba, impresiones de cada canal según avanza el escenario. Abajo, coste de un millón más de impactos jóvenes, que sube en escalones.](figuras/3-recorrido.png)

Cómo leerla: el plan es continuo y lineal a trozos, mientras que el precio sombra salta en cada cambio de base. La prensa desaparece en el tramo 2 y vuelve hasta su tope en el 3.

### Las dos direcciones a la vez

El escenario es una sola recta en el plano de los dos datos que cambian. Con $z_1$ el cambio relativo del objetivo joven y $z_2$ el del inventario de YouTube, la región crítica de una base es:

$$
R_D=\lbrace z : A_N A_D^{-1} b_D(z) \le b_N(z) \rbrace
$$

Los multiplicadores $`\lambda_D=-A_D^{-\top}c \ge 0`$ no dependen de $z$, así que cada región es un polígono. En la ventana dibujada hay 8. Se recorren por vecindad con el mismo pivote dual.

![Plano de cambios en el objetivo joven y en el inventario de YouTube dividido en ocho regiones de colores, una zona sin solución y la recta del escenario.](figuras/4-regiones.png)

Cómo leerla: cualquier punto del plano es un escenario. Dentro de una región actúan las mismas restricciones y el plan se mueve de forma lineal. La flecha es el escenario y los círculos blancos sus cambios de base.

## Infactibilidad

En el tramo 4, al llegar a $t=1{,}379$, la restricción que se va a violar cumple $`\alpha \le 0`$ y no hay pivote posible. Los coeficientes forman un certificado de Farkas:

$$
y \ge 0, \qquad A^{\top}y=0, \qquad b(t)^{\top}y = 21{,}1-15{,}3\,t<0 \quad \text{para } t>1{,}379
$$

| Restricción | Impactos 18-34 | TV conectada | YouTube | Redes | Audio | Exterior | Prensa | Cuota display | Cuota TV |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| $`y_i`$ | 2,50 | 1,00 | 1,20 | 1,50 | 1,25 | 1,05 | 0,65 | 0,90 | 0,55 |

En palabras: con todos los inventarios agotados y las cuotas de display y TV en su máximo, los impactos 18-34 no pueden superar $`43{,}44-1{,}92\,t`$ millones. El objetivo exige $`35+4{,}2\,t`$. Las dos rectas se cruzan en $t=1{,}379$. Para seguir haría falta más inventario, relajar una cuota o bajar el objetivo.

## Cambian los precios

Con los límites fijos el conjunto factible no se mueve. $`\bar x`$ sigue siendo óptimo mientras $`-c \in \mathrm{cone}\lbrace a_i : i \in D \rbrace`$, o de forma equivalente, mientras $`c^{\top}u \ge 0`$ en las 8 aristas $`u_k=-A_D^{-1}e_k`$ que salen del vértice. Si todos los precios cambian a la vez, cada uno como mucho en una proporción $`\rho`$, el margen es:

$$
\rho = \min_k \frac{c^{\top}u_k}{\sum_j \vert c_j u_{jk} \vert} = 4{,}96\,\%
$$

La arista crítica es la que libera los impactos 35-54. Cambiando un solo canal el margen es mayor:

| Canal | CPM (€) | Puede bajar | Puede subir |
| --- | --- | --- | --- |
| TV lineal | 7,5 | 56,3 % | 142,7 % |
| TV conectada | 24 | 49,9 % | 19,7 % |
| YouTube | 9,5 | sin límite | 95,9 % |
| Redes sociales | 6,5 | sin límite | 150,9 % |
| Audio digital | 13 | 19,4 % | 22,2 % |
| Exterior digital | 10 | sin límite | 16,0 % |
| Display | 3,2 | sin límite | 226,7 % |
| Prensa digital | 8,5 | 11,9 % | 48,5 % |

Con la solución única, el módulo respecto a los costes es 0: el plan no se mueve nada. Al superar el margen salta. Con la prensa por debajo de 7,49 € el óptimo se desplaza 8,61 M de golpe, y por encima de 12,63 €, 5,90 M.

## Cambian límites y precios a la vez

Con la condición de Nürnberger, $`x(c,b)=A_D^{-1}b_D`$ para todo $`(c,b)`$ cercano. El módulo conjunto es el mismo, 4,59 M por punto. «Cercano» importa, y se comprueba simulando 1.500 casos con límites de hasta $`\pm 3\,\%`$ y precios de hasta $`\pm p`$:

| Cambio de precios $p$ | 0 % | 4,5 % | 10 % | 15 % | 25 % |
| --- | --- | --- | --- | --- | --- |
| Casos que superan $`\mathrm{lip}\,\mathcal S \cdot t`$ | 0 % | 0 % | 5,4 % | 18,1 % | 35,7 % |

![A la izquierda, impresiones por canal según el precio de la prensa, con dos saltos. A la derecha, movimiento del óptimo frente al tamaño del cambio de límites, con la recta de la cota.](figuras/5-precios.png)

Cómo leerla: a la izquierda el plan es constante entre saltos. A la derecha, con precios dentro del margen (azul) ningún punto pasa de la recta. Con precios fuera del margen (naranja) el plan se mueve millones aunque los límites apenas cambien.

La simulación llega a límites del 3 %, por encima del radio garantizado del 1,12 %. Que ningún caso azul supere la recta en esa franja es una observación, no un teorema.

## Cuánto conviene mover el plan

Rehacer un plan contratado tiene un coste. Entre el plan válido más cercano y el nuevo óptimo hay una familia de soluciones: el plan más barato que se aleja como mucho $r$ del contratado.

$$
\phi(r)=\min_x \lbrace c^{\top}x : Ax \le b(1),\ \Vert x-\bar x \Vert \le r \rbrace, \qquad 11{,}16 \le r \le 14{,}61
$$

La función $`\phi`$ es convexa y decreciente. Se calcula con el programa cuadrático penalizado $`\min c^{\top}x+\tfrac{\mu}{2}\Vert x-\bar x\Vert^2`$, variando $`\mu`$.

![Curva decreciente y convexa del coste mínimo frente a cuánto se mueve el plan, desde el válido más cercano hasta el nuevo óptimo.](figuras/6-frontera.png)

Cómo leerla: cada punto de la curva es el plan más barato para un tamaño de modificación. Por encima hay planes válidos que no convienen. Por debajo no hay ninguno.

| Movimiento $r$ (M) | 11,16 | 11,50 | 12,30 | 13,00 | 14,00 | 14,61 |
| --- | --- | --- | --- | --- | --- | --- |
| Coste (miles de €) | 1.265,0 | 1.244,1 | 1.230,3 | 1.223,0 | 1.214,6 | 1.210,8 |

Ejemplo de lectura: pasar de 11,16 a 12,30 M de modificación ahorra 34,7 miles de euros. Los 2,31 M siguientes, hasta el óptimo, solo ahorran 19,5.

## Comprobaciones

`comprobar.m` se detiene si algo falla. Verifica:

1. El óptimo con dos algoritmos de `linprog`, las condiciones KKT, la holgura complementaria y la igualdad entre primal y dual.
2. La proyección con `quadprog` contra sus condiciones KKT.
3. Que los dos módulos se alcanzan con una perturbación concreta y que 500 casos al azar dentro del radio no los superan.
4. El camino paramétrico contra `linprog` en 200 valores de $t$.
5. Los dos conjuntos KKT minimales de cada cambio de base.
6. El certificado de Farkas.
7. Los vértices en 3D y las regiones críticas, estas últimas en 1.000 puntos al azar.
8. El margen de los precios: justo por debajo el plan no salta y justo por encima sí.
9. La frontera con `quadprog` y con `fmincon`.
10. Que con $`w_i=1`$ en las 23 filas se obtiene lo mismo que con `modulos_solucion.m` de la segunda parte.

## Límites del modelo

- Es lineal. No hay saturación: cada millón de impresiones aporta lo mismo que el anterior.
- No hay solapamiento de audiencias. Un impacto no es una persona: el modelo no mide cobertura ni frecuencia.
- Los coeficientes de $A$ se suponen exactos. No se estudian cambios en $A$.
- Los módulos son locales. Para cambios grandes hay que recalcular la base.
- El módulo es un peor caso. Un cambio concreto puede exigir bastante menos.

## Ejecutar

MATLAB con Optimization Toolbox (probado en R2021a). Desde la carpeta `matlab`:

```matlab
caso        % imprime las cifras de esta página
comprobar   % comprobaciones
figuras     % genera las seis figuras
```

| Archivo | Contenido |
| --- | --- |
| `datos.m` | Datos simulados, pesos y escenario |
| `optimo.m`, `mas_cercano.m` | Programa lineal y proyección |
| `modulo_factible.m`, `modulo_solucion.m`, `radio_base.m` | Módulos con pesos y radio de validez |
| `camino.m`, `regiones.m` | Programación paramétrica y regiones críticas |
| `cara3d.m`, `corte_plano.m`, `plano_tres_puntos.m` | Geometría de las figuras |
| `margen_costes.m`, `simulacion.m` | Cambios en los precios |
| `plan_con_penalizacion.m`, `plan_con_radio.m` | Frontera entre coste y movimiento |

## Referencias

1. D. Bertsimas y J. N. Tsitsiklis. *Introduction to Linear Optimization*. Athena Scientific, 1997.
2. M. J. Cánovas, A. L. Dontchev, M. A. López y J. Parra. Metric regularity of semi-infinite constraint systems. *Mathematical Programming, Series B*, 104, 329-346, 2005.
3. M. J. Cánovas, D. Klatte, M. A. López y J. Parra. Metric regularity in convex semi-infinite optimization under canonical perturbations. *SIAM Journal on Optimization*, 18, 717-732, 2007.
4. M. J. Cánovas, F. J. Gómez-Senent y J. Parra. On the Lipschitz modulus of the argmin mapping in linear semi-infinite optimization. *Set-Valued Analysis*, 16, 511-538, 2008.
5. R. T. Rockafellar. *Convex Analysis*. Princeton University Press, 1970.
