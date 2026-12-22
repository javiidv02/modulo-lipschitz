# Optimizar un presupuesto de medios

Esta es la versión sencilla, la que acompaña a la web. Para un problema con más variables y restricciones está el [caso técnico](../plan-medios-audiencias/README.md).

Caso de optimización: repartir un presupuesto anual de publicidad entre cinco canales para obtener el mayor beneficio, y calcular qué hacer si lo recortan. Aplica el [módulo de Lipschitz](../../README.md) de mi TFG. Es un desarrollo personal posterior y no forma parte de la memoria.

> **Qué es real y qué no.** La rentabilidad, la saturación y el reparto de partida de cada canal salen de [Profit Ability 2](https://www.thinkbox.tv/research/thinkbox-research/profit-ability-2-the-new-business-case-for-advertising), un estudio con 141 marcas del Reino Unido. El importe total sale de los datos simulados de [Robyn](https://github.com/facebookexperimental/Robyn) (Meta). La forma de las curvas y la banda del 30 % son decisiones mías. La empresa del ejemplo no existe.

## En un minuto

1. **El mejor reparto.** Con 1,79 millones de euros, conviene subir televisión, buscadores y prensa, y bajar exterior y redes. Genera 3,47 millones de beneficio, 75.000 € más que el reparto de partida.
2. **Si recortan el presupuesto.** De cada euro recortado, 81 céntimos salen de televisión y 19 de buscadores. La regla vale hasta un recorte del 22 %.
3. **El coste de recortar.** Un 10 % menos de presupuesto quita un 8,4 % del beneficio, porque se eliminan los euros que menos rendían.

![A la izquierda, curva de beneficio de cada canal con su zona válida. A la derecha, conjunto factible en el plano de televisión y buscadores, antes y después de un recorte del 10 %.](figuras/caso-presupuesto.png)

## Datos por canal

| Canal | Beneficio por euro invertido | ROAS equivalente | Parte del gasto | Saturación semanal |
| --- | --- | --- | --- | --- |
| Prensa | 2,74 | 6,9 | 3,3 % | 123.000 £ |
| Buscadores (sin marca) | 2,29 | 5,7 | 18,9 % | 47.000 £ |
| Televisión | 1,82 | 4,6 | 35,0 % | 330.000 £ |
| Redes sociales | 1,62 | 4,1 | 13,2 % | 31.000 £ |
| Exterior | 1,19 | 3,0 | 5,0 % | 56.000 £ |

- **Beneficio por euro:** a corto plazo (13 semanas) y antes de restar la inversión. Con 1 se recupera lo gastado. El estudio mide beneficio, no ventas ([tabla por canal](https://www.abc.org.uk/news/abc-data/print-beats-other-media-channels-to-deliver-largest-roi)).
- **ROAS equivalente:** ventas por euro si el margen de la empresa fuera del 40 %. Ese margen es un ejemplo mío y no influye en el reparto.
- **Parte del gasto:** es del total del estudio, que incluye más canales. Aquí se reescala para que los cinco sumen el 100 %.
- **Saturación semanal:** gasto a partir del cual una libra más ya no se recupera en la misma semana ([informe completo](https://assets.ctfassets.net/ptzdhtf6t0jg/KkqtmmsDkxlGl0wlE72TF/6595b96459a635c607fbe2187d3d3762/Profit_Ability_2_The_new_business_case_for_advertising_report.pdf), figura 15).

**Contraste con otras fuentes.** [Google](https://economicimpact.google.com/methodology/) supone unos 2 $ de beneficio por dólar en sus anuncios, cerca del 2,29 de buscadores. [Nielsen](https://www.nielsen.com/news-center/2022/nielsen-report-finds-underspending-in-50-of-media-plans-jeopardizing-maximum-roi) discrepa en la televisión: atribuye a las redes sociales 1,7 veces su rentabilidad. Conviene recordar que Profit Ability 2 lo encargó Thinkbox, la asociación comercial de la televisión británica. Más abajo se mide cuánto cambia el plan si acierta Nielsen.

## El problema de optimización

**Función objetivo.** El beneficio total es lo que se invierte en cada canal por lo que rinde cada euro en ese canal:

$$\max_{x}\ \sum_{i=1}^{5} x_i\, r_i(x_i)$$

La rentabilidad $r_i$ no es fija: baja a medida que se invierte más. Por eso se trabaja con la curva de beneficio $f_i(x_i) = x_i\, r_i(x_i)$.

**Restricciones.** Las curvas entran como restricciones: el beneficio $z_i$ de un canal no puede superar lo que permite su curva.

$$\begin{aligned}
\max_{x,z}\ & z_1 + z_2 + z_3 + z_4 + z_5 \\
\text{sujeto a}\ & z_i \le f_i(x_i) \\
& x_1 + x_2 + x_3 + x_4 + x_5 \le 1788 \\
& 0{,}7\, x_i^0 \le x_i \le 1{,}3\, x_i^0
\end{aligned}$$

Las cifras van en miles de euros y $x_i^0$ es el reparto de partida. La banda del 30 % es el margen que [Meridian](https://developers.google.com/meridian/docs/user-guide/budget-optimization-scenarios) (Google) usa por defecto con presupuesto fijo.

**Por qué hace falta la banda.** Sin ella, el modelo multiplicaría por nueve la inversión en prensa y dejaría exterior a cero. Tan lejos del gasto observado, la curva es una suposición.

## La curva de cada canal

$$f_i(x) = k_i \log\left(1 + \frac{x}{S_i}\right)$$

- **$S_i$, la saturación:** cuanto menor es, antes se aplana la curva. Se fija para que $x_i^0/S_i$ sea el gasto semanal medio por marca del estudio dividido entre su punto de saturación.
- **$k_i$, la altura:** se ajusta para que el reparto de partida rinda exactamente lo que indica el estudio.
- **Rendimientos decrecientes:** el último euro rinde $f_i'(x) = k_i/(S_i + x)$, que baja siempre.

| Canal | $k_i$ | $S_i$ | Partida | Mejor reparto | Beneficio | Rinde el último euro | Situación |
| --- | --- | --- | --- | --- | --- | --- | --- |
| Televisión | 6.526 | 3.187 | 830 | **902** | 1.626 | 1,60 € | Libre |
| Buscadores | 1.494 | 454 | 448 | **482** | 1.082 | 1,60 € | Libre |
| Redes sociales | 709 | 299 | 313 | **219** | 389 | 1,37 € | En su mínimo |
| Prensa | 3.361 | 1.188 | 78 | **102** | 276 | 2,61 € | En su máximo |
| Exterior | 712 | 541 | 119 | **83** | 102 | 1,14 € | En su mínimo |

## Cómo se justifica el reparto

Si el último euro rindiera más en un canal que en otro, convendría moverlo. En el óptimo ya no queda nada que ganar: los canales libres rinden lo mismo en su último euro, $\lambda = 1{,}60$ €. Exterior y redes rinden menos, y por eso están en su mínimo. Prensa rinde más, y está en su máximo.

Despejando sale una fórmula directa, recortada a la banda de cada canal:

$$x_i = \frac{k_i}{\lambda} - S_i$$

## El conjunto factible, en dos dimensiones

- **Por canal** (gráfico izquierdo): los puntos válidos son los que quedan bajo la curva y dentro de la banda. El óptimo siempre está sobre la curva.
- **Entre canales** (gráfico derecho): con prensa, exterior y redes en su límite, queda un plano de televisión y buscadores. La banda forma un rectángulo y el presupuesto lo corta en diagonal. La línea discontinua une repartos con el mismo beneficio y toca el conjunto en un solo punto: el óptimo.

## Si recortan el presupuesto

La diagonal se desplaza hacia dentro y el óptimo se mueve con ella. Cada canal libre baja en proporción a su $k_i$:

$$\frac{dx_i}{dB} = \frac{k_i}{\sum_{j\ \text{libre}} k_j}$$

Son **0,81** para televisión y **0,19** para buscadores.

| Recorte | Televisión | Buscadores | Resto | Beneficio | Rinde el último euro |
| --- | --- | --- | --- | --- | --- |
| 5 % (89) | −73 | −17 | 0 | −144 (−4,1 %) | 1,63 € |
| 10 % (179) | −145 | −33 | 0 | −291 (−8,4 %) | 1,66 € |
| 20 % (358) | −291 | −67 | 0 | −592 (−17,0 %) | 1,72 € |
| 25 % (447) | −321 | −126 | 0 | −750 (−21,6 %) | 1,85 € |

En miles de euros. El beneficio no descuenta lo que se deja de gastar.

- **¿Por qué más de televisión?** Su curva se aplana más despacio: al quitarle dinero, su último euro apenas se encarece. El de buscadores sube enseguida.
- **¿Por qué no de exterior y redes, que rinden menos?** Ya están en su mínimo. Si ese mínimo se pudiera negociar, sería lo primero que recortar.
- **¿Y a partir del 22 %?** La televisión llega a su mínimo y el resto sale solo de buscadores. Cada euro recortado pasa a costar más.
- **¿Cuánto importa acertar?** Con un recorte del 10 %, quitarlo todo de televisión solo pierde 1.200 € más. Quitarlo todo de buscadores pierde 26.000 € más y además incumple su mínimo.

## Si un canal rinde menos de lo previsto

| Rinde un 20 % menos | Cómo se recoloca | Beneficio que se recupera |
| --- | --- | --- |
| Televisión | −120 en televisión, +100 en buscadores, +20 en redes | 23 |
| Buscadores | −158 en buscadores, +158 en televisión | 26 |
| Prensa, exterior o redes | No se mueve nada | 0 |

En miles de euros. En los tres últimos no cambia el reparto: exterior y redes ya están en su mínimo, y prensa sigue siendo el canal más rentable.

## ¿Y si los datos de partida fallan?

| Datos de partida | Televisión | Exterior | Prensa | Buscadores | Redes | Beneficio perdido por no cambiar el plan |
| --- | --- | --- | --- | --- | --- | --- |
| Los del estudio | 902 | 83 | 102 | 482 | 219 | |
| Los canales se saturan con la mitad de gasto | 947 | 83 | 102 | 437 | 219 | 0,1 % |
| Se saturan con el doble | 804 | 83 | 102 | 580 | 219 | 0,2 % |
| Redes rinde 1,7 veces la televisión (Nielsen) | 581 | 142 | 102 | 583 | 380 | 4,6 % |

En la última fila se baja la rentabilidad de la televisión y se mantiene la de redes. Con un error típico del 20 % en todas las rentabilidades, mantener el plan cuesta un 0,8 % del beneficio en el caso mediano y un 3,3 % en el percentil 95. Con un 40 %, un 2,5 % y un 7,5 %.

El dato que convendría medir primero es la rentabilidad de la televisión, por ejemplo con un experimento geográfico.

## Relación con el TFG

- **Módulo de los repartos válidos: 2,24.** Es el del TFG, $1/d(0,\mathrm{conv}\lbrace a_i\rbrace)$ sobre las restricciones activas. Si los límites cambian 1.000 € como mucho, basta mover el plan 2.240 € en distancia euclídea para que siga siendo válido.
- **Módulo del mejor reparto: 3,76.** Es lo que hay que moverlo para que vuelva a ser el mejor. Como las curvas son estrictamente cóncavas, el óptimo es derivable respecto a los límites (Fiacco, 1976) y el módulo es la norma de esa derivada.

## Comprobaciones

`comprobar.m` se detiene si algo falla:

- El reparto de partida reproduce las rentabilidades del estudio.
- La fórmula directa coincide con `fmincon` sobre el problema completo, con las curvas como restricciones, para cuatro presupuestos.
- Se cumplen las condiciones KKT y 500 repartos válidos al azar no mejoran el óptimo.
- Las derivadas coinciden con diferencias finitas y los dos módulos se alcanzan en su peor caso.

## Límites

- Son promedios de grandes marcas británicas entre 2021 y 2023. Una empresa concreta, o el mercado español, puede ser muy distinta.
- Solo cuenta el beneficio a corto plazo. A dos años el estudio da más peso a la televisión (5,94) y a la prensa (6,36).
- El gasto medio por marca supone que todas usan todos los canales. Si no es así, los canales menos usados estarían más saturados de lo que se supone aquí.
- No se modelan efectos entre canales ni el reparto dentro del año.
- Los módulos son medidas locales: valen cerca del plan estudiado.

## Ejecutar

MATLAB con Optimization Toolbox y Statistics and Machine Learning Toolbox (probado en R2021a). Desde `matlab`:

```matlab
caso             % resultados
comprobar        % comprobaciones
dibujar_figura   % figura de esta página
```

Los datos de partida están en `supuestos.m`, cada uno marcado como fuente o hipótesis. Los datos de Robyn se distribuyen con su licencia MIT (`datos/LICENCIA-ROBYN.txt`).

## Referencias

1. Ebiquity, EssenceMediacom, Gain Theory, Mindshare y Wavemaker UK. *Profit Ability 2: The new business case for advertising*. Thinkbox, 2024.
2. M. J. Cánovas, A. L. Dontchev, M. A. López y J. Parra. Metric regularity of semi-infinite constraint systems. *Mathematical Programming*, 104, 329-346, 2005.
3. A. V. Fiacco. Sensitivity analysis for nonlinear programming using penalty methods. *Mathematical Programming*, 10, 287-311, 1976.
