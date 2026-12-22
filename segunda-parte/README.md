# Segunda parte del TFG: la solución óptima

> **Aviso.** Borrador sin revisión externa. La demostración de la proposición del caso 1 está pendiente de revisión por una persona especialista. Los teoremas de las referencias [2] y [3] se toman de citas en otros artículos.

[Texto completo (PDF)](documento/segunda-parte.pdf) · [Fuente en LaTeX](documento/segunda-parte.tex) · [Volver al TFG](../README.md)

## La pregunta

La [primera parte](../README.md) mide cuánto se mueve el **conjunto factible** cuando cambian los límites. Ese número dice a qué distancia queda *algún* plan válido. No dice dónde queda *el mejor*. Aquí se mide cuánto se mueve la **solución óptima**.

El problema, con $`A`$ fija, es:

$$
\pi(c,b): \quad \min_x \ c^{\top}x \quad \text{sujeto a} \quad Ax \le b
$$

Se usa la norma euclídea en $`x`$ y en $`c`$, y la del máximo en $`b`$. $`I`$ son los índices activos en la solución $`\bar x`$. Se supone la condición de Slater.

## Los tres casos

$`\mathcal M`$ es la familia de conjuntos KKT minimales: los grupos mínimos $`D \subset I`$ tales que $`-\bar c \in \mathrm{cone}\lbrace a_i : i \in D \rbrace`$.

| Caso | Qué cambia | Cuándo es finito | Módulo |
| --- | --- | --- | --- |
| 1 | Solo los límites $`b`$ | Slater | $`\max_{D \in \mathcal M,\, D \subset J \subset I} d\left(0, \mathrm{end}\,\mathrm{conv}\lbrace a_i, i \in J;\ -a_i, i \in D \rbrace\right)^{-1}`$ |
| 2 | Solo los costes $`c`$ | Solución única | $`0`$ |
| 3 | Límites y costes | Condición de Nürnberger | $`\max_{D \in \mathcal M} \Vert A_D^{-1} \Vert`$ |

- $`\mathrm{end}\,C`$ es la parte de un convexo $`C`$ «opuesta» al origen.
- La condición de Nürnberger pide Slater y que todo $`D \in \mathcal M`$ tenga tantos elementos como variables.
- En el caso 2 el plan no se mueve o salta. Por eso se da además el **margen de los costes**: $`\rho(\bar c) = \min_u \bar c^{\top}u / \Vert u \Vert`$, donde $`u`$ recorre las aristas que salen del vértice óptimo.

## El ejemplo de la fábrica

Se minimiza $`5x_1+4x_2`$ con $`2x_1+x_2 \le 100`$, $`x_1+x_2 \ge 30`$, $`0 \le x_1 \le 40`$ y $`0 \le x_2 \le 60`$. El plan óptimo es $`(0,30)`$ y cuesta 120 €. Aquí las cotas también pueden cambiar.

![A la izquierda, la demanda sube de 30 a 35: el plan válido más cercano está a 3,54 unidades y el nuevo óptimo a 5. A la derecha, al abaratarse P1 por debajo de 4 euros el plan salta de (0, 30) a (30, 0).](figuras/fabrica.png)

- **Sube la demanda de 30 a 35.** El plan válido más cercano es $`(2{,}5;\ 32{,}5)`$, a 3,54 unidades. El nuevo óptimo es $`(0,35)`$, a 5 unidades, y cuesta 140 €.
- **Baja el coste de P1.** A 4,01 € conviene $`(0,30)`$. A 3,99 € conviene $`(30,0)`$. El salto es de 42,4 unidades.
- **Módulos.** El del conjunto factible es 1. El de la solución es $`\sqrt5 \approx 2{,}236`$ cuando cambian los límites, y también cuando cambian límites y costes. El margen de los costes es 0,7071.

El valor 1 del conjunto factible difiere del 0,7071 de la primera parte porque allí las cotas eran fijas.

## Estable por separado, inestable a la vez: el «techo plano»

Se maximiza $`x_2`$ con $`x_2 \le 0`$, $`x_1+x_2 \le 0`$ y $`-x_1+x_2 \le 0`$. La solución única es $`(0,0)`$.

| Qué cambia | Módulo |
| --- | --- |
| Solo los costes | 0 |
| Solo los límites | $`\sqrt5`$ |
| Ambos | $`+\infty`$ |

Al relajar en $`\varepsilon`$ los dos últimos límites aparece un techo plano de anchura $`2\varepsilon`$. Una inclinación del objetivo, tan pequeña como se quiera, lleva la solución de un extremo al otro. Falla la condición de Nürnberger, porque $`\lbrace 1 \rbrace`$ es un conjunto KKT minimal con un solo elemento y hay dos variables.

## Qué es conocido y qué es propio

- **Publicado:** la fórmula de la calma y la constante global del caso 1 [1], y el teorema del caso 3 [2, 3].
- **Desarrollado aquí:** las demostraciones de los casos 1 y 2, el paso de la fórmula global a la local, el ejemplo del techo plano y el análisis de la fábrica. Son consecuencias bastante directas de resultados conocidos.
- No se ha encontrado la proposición del caso 1 enunciada así en los textos consultados. Eso no permite afirmar que sea nueva.

Un caso aplicado con 8 variables y 23 restricciones está en [plan de medios por audiencias](../casos/plan-medios-audiencias/README.md). Usa el caso 3, que no depende de la proposición pendiente.

## Ejecutar

MATLAB con Optimization Toolbox (probado en R2021a). Desde la carpeta `matlab`:

```matlab
fabrica_solucion_optima    % resultados de la fábrica
comprobar_segunda_parte    % ejemplos publicados y simulación (alrededor de un minuto)
dibujar_fabrica            % figura de esta página
```

| Archivo | Contenido |
| --- | --- |
| `matlab/modulos_solucion.m` | Calcula los módulos en los tres casos. Enumera subconjuntos, así que sirve para problemas pequeños |
| `matlab/fabrica_solucion_optima.m` | Los aplica a la fábrica |
| `matlab/comprobar_segunda_parte.m` | Contrasta las fórmulas con ejemplos publicados y con simulación |
| `matlab/dibujar_fabrica.m` | Genera la figura |

## Referencias

1. J. Camacho, M. J. Cánovas, H. Gfrerer y J. Parra. *Hoffman constant of the argmin mapping in linear optimization*. arXiv:2307.01034v2.
2. M. J. Cánovas, D. Klatte, M. A. López y J. Parra. Metric regularity in convex semi-infinite optimization under canonical perturbations. *SIAM Journal on Optimization*, 18, 717-732, 2007.
3. M. J. Cánovas, F. J. Gómez-Senent y J. Parra. On the Lipschitz modulus of the argmin mapping in linear semi-infinite optimization. *Set-Valued Analysis*, 16, 511-538, 2008.
