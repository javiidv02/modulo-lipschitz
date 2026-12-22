# ¿Cuánto aguanta un presupuesto de medios?

Caso técnico que aplica el [módulo de Lipschitz](../../README.md) de mi TFG al reparto anual de un presupuesto de publicidad. Es un desarrollo personal posterior y no forma parte de la memoria.

> **Qué es real y qué no.** La rentabilidad, la saturación y el reparto de partida de cada canal salen de [Profit Ability 2](https://www.thinkbox.tv/research/thinkbox-research/profit-ability-2-the-new-business-case-for-advertising), un estudio con 141 marcas del Reino Unido. El importe total y la estacionalidad son los datos simulados de [Robyn](https://github.com/facebookexperimental/Robyn) (Meta). Los límites de negocio son hipótesis mías. La empresa del ejemplo no existe.

## En un minuto

Una empresa reparte 1,79 millones de euros entre cinco canales y cuatro trimestres. Con el plan aprobado llegan los imprevistos: recortan el presupuesto, un contrato sube su mínimo o tesorería limita un trimestre. Quien lo gestiona necesita saber tres cosas:

1. **¿Cuánto hay que mover para que el plan siga siendo válido?** Con un recorte del 5 % basta con quitar esos 89.000 €.
2. **¿Y para que vuelva a ser el mejor?** Algo más: 105.000 €, porque también conviene recolocar parte de lo que queda.
3. **¿Y si las rentabilidades estimadas están mal?** Con un error típico del 20 % por canal, mantener el plan cuesta un 0,7 % del beneficio generado en el caso mediano y un 2,9 % en el percentil 95. Con un error del 40 %, un 2,3 % y un 6,4 %.

![A la izquierda, inversión por canal con el reparto medio del estudio y con la propuesta. A la derecha, inversión que cambia ante cada imprevisto para que el plan sea válido y para que vuelva a ser el mejor.](figuras/caso-presupuesto.png)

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

## El problema

Se busca el mayor beneficio a corto plazo con estas condiciones:

- **Presupuesto:** 1,79 millones de euros. El reparto medio del estudio hace de plan del año anterior.
- **Canales:** cada uno puede variar un 30 % respecto al año anterior, el margen que [Meridian](https://developers.google.com/meridian/docs/user-guide/budget-optimization-scenarios) (Google) usa por defecto con presupuesto fijo.
- **Contrato de televisión:** al menos el 90 % del año anterior.
- **Tesorería:** ningún trimestre supera el 40 % del total.
- **Presencia:** cada canal mantiene en cada trimestre al menos la mitad del gasto del año anterior.

El plan propuesto genera 2,00 € de beneficio por euro, frente a 1,90 € con el reparto de partida: 177.000 € más.

## La media engaña: importa el último euro

| Canal | Beneficio medio por euro | Beneficio del último euro | Decisión |
| --- | --- | --- | --- |
| Prensa | 2,74 | 2,64 | Sube hasta su máximo |
| Buscadores | 2,29 | 1,61 | Casi igual |
| Televisión | 1,82 | 1,60 | Sube un 12 % |
| Redes sociales | 1,62 | 1,13 | Baja hasta su mínimo |
| Exterior | 1,19 | 1,07 | Baja hasta su mínimo |

Buscadores rinde bastante más que televisión de media, pero está más cerca de saturarse. Por eso el siguiente euro vale casi lo mismo en los dos canales.

## Qué pasa ante cada imprevisto

| Imprevisto | Inversión que cambia para ser válido | Para volver a ser el mejor | Efecto en el beneficio generado |
| --- | --- | --- | --- |
| Presupuesto −5 % | 89.000 € | 105.000 € | −132.000 € |
| Mínimo de exterior: del 70 % al 80 % del año anterior | 24.000 € | 24.000 € | −5.000 € |
| Tope del cuarto trimestre −5 % | 48.000 € | 72.000 € | −15.000 € |
| Todo a la vez | 113.000 € | 116.000 € | −151.000 € |

La inversión que cambia suma lo que sube y lo que baja en cada canal y trimestre. El efecto del recorte no descuenta los 89.000 € que se dejan de gastar.

## ¿Y si cambian los datos menos seguros?

| Datos de partida | Televisión | Exterior | Prensa | Buscadores | Redes | Beneficio perdido por no cambiar el plan |
| --- | --- | --- | --- | --- | --- | --- |
| Los del estudio | 929 | 83 | 102 | 455 | 219 | |
| Los canales se saturan con la mitad de gasto | 954 | 83 | 102 | 430 | 219 | 0,1 % |
| Se saturan con el doble | 857 | 83 | 102 | 527 | 219 | 0,2 % |
| Redes rinde 1,7 veces la televisión (Nielsen) | 747 | 83 | 102 | 583 | 274 | 3,7 % |

Cifras en miles de euros. En la última fila se baja la rentabilidad de la televisión y se mantiene la de redes. El plan depende poco de la saturación y mucho más de la rentabilidad de la televisión: ese es el dato que convendría medir primero, por ejemplo con un experimento geográfico.

## Detalle técnico

- **Variables.** $x \in \mathbb{R}^{20}$, gasto por canal y trimestre. Se maximiza $\sum_j k_j \log(1 + x_j/s_j)$ sujeto a $Ax \le b$. El óptimo es único y se comprueban sus condiciones KKT.
- **Calibración.** La escala $s_j$ hace que el uso medio de cada canal, $x_j/s_j$, sea el gasto semanal medio por marca del estudio dividido entre su punto de saturación. La constante $k_j$ se ajusta para que el reparto de partida rinda lo que indica el estudio. La forma logarítmica es una elección mía.
- **Módulo de los repartos válidos.** Es el del TFG, $1/d(0,\mathrm{conv}\lbrace a_i\rbrace)$ sobre las restricciones activas, y vale **3,63**. Si varios límites cambian a la vez, cada uno 1.000 € como mucho, basta mover el plan 3.630 € en distancia euclídea.
- **Módulo del mejor reparto.** Vale **4,81**. Como la función es estrictamente cóncava, el óptimo es derivable respecto a los límites (Fiacco, 1976) y el módulo es la norma de esa derivada.
- **Error en las rentabilidades.** 1.000 sorteos con error lognormal independiente por canal.
- **Comprobaciones.** El reparto de partida reproduce las rentabilidades del estudio, las derivadas coinciden con diferencias finitas, 500 repartos válidos al azar no mejoran la propuesta, 500 cambios al azar no superan el módulo y un peor caso lo alcanza.

## Límites

- Son promedios de grandes marcas británicas entre 2021 y 2023. Una empresa concreta, o el mercado español, puede ser muy distinta.
- Solo cuenta el beneficio a corto plazo. A dos años el estudio da más peso a la televisión (5,94) y a la prensa (6,36).
- El gasto medio por marca supone que todas usan todos los canales. Si no es así, los canales menos usados estarían más saturados de lo que se supone aquí.
- No se modelan efectos entre canales ni el arrastre de un trimestre a otro.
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
