function s = supuestos()
%SUPUESTOS  Todos los datos de partida del caso, con su origen.
%
%   FUENTE: Profit Ability 2 (2024), de Ebiquity, EssenceMediacom, Gain
%   Theory, Mindshare y Wavemaker UK para Thinkbox. 141 marcas del Reino
%   Unido y 1.800 millones de libras de inversión, 2021-2023.
%   HIPÓTESIS: decisión propia para poder plantear el caso.

    s.canales    = {'Televisión', 'Exterior', 'Prensa', 'Buscadores', 'Redes sociales'};

    % FUENTE: beneficio por cada libra invertida, a corto plazo (13 semanas)
    s.roi        = [1.82 1.19 2.74 2.29 1.62];
    % FUENTE: parte de la inversión total del estudio en cada canal
    s.cuota      = [0.350 0.050 0.033 0.189 0.132];
    % FUENTE: inversión semanal a partir de la cual otra libra ya no se
    % recupera en la misma semana (libras)
    s.saturacion = [330000 56000 123000 47000 31000];
    % FUENTE: inversión anual media por marca (libras)
    s.mediaMarca = 1.8e9/141;

    % HIPÓTESIS: límites de negocio, como parte del gasto del año pasado
    s.variacion  = 0.30;    % cada canal, entre -30 % y +30 % anual
    s.contratoTV = 0.90;    % televisión: al menos el 90 %, por contrato
    s.topeTrim   = 0.40;    % ningún trimestre supera el 40 % del total
    s.presencia  = 0.50;    % cada trimestre, al menos la mitad que un año antes

    s.margen     = 0.40;    % HIPÓTESIS: solo para traducir beneficio a ROAS
    s.errorRoi   = [0.20 0.40];  % HIPÓTESIS: error típico de cada rentabilidad
    s.semanas    = 52;
    s.semilla    = 20261222;
end
