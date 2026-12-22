function p = cargar_caso(s)
%CARGAR_CASO  Construye el problema: maximizar beneficio con A*x <= b.
%   x: inversión en miles de euros, 5 canales x 4 trimestres, ordenada por
%   trimestres (x(1:5) es el primero).
%
%   s: datos de partida, tal como los devuelve supuestos().
%
%   Respuesta de cada canal en cada trimestre: k * estac * log(1 + x/escala).
%   La escala sale del punto de saturación del estudio y k se ajusta para que
%   el plan del año pasado rinda exactamente la rentabilidad del estudio.

    aqui = fileparts(mfilename('fullpath'));
    T = readtable(fullfile(aqui, '..', 'datos', 'dt_simulated_weekly.csv'));
    assert(issorted(T.DATE), 'Las semanas no están en orden');
    T = T(end-s.semanas+1:end, :);
    gasto = T{:, {'tv_S', 'ooh_S', 'print_S', 'search_S', 'facebook_S'}} / 1000;
    assert(~any(isnan(gasto(:))) && all(gasto(:) >= 0) && all(T.revenue > 0), 'Datos no válidos');

    % De los datos simulados solo se usan el total y la estacionalidad
    trimestre = quarter(T.DATE);
    ventasTrim = accumarray(trimestre, T.revenue, [4 1]);
    peso = ventasTrim / sum(ventasTrim);
    total = sum(gasto(:));

    canal = total * s.cuota(:) / sum(s.cuota);          % reparto medio del estudio
    anterior = canal * peso';                           % 5 x 4, sigue la estacionalidad

    % Inversión semanal media del estudio frente a su punto de saturación
    p.uso = s.mediaMarca * s.cuota(:) / 52 ./ s.saturacion(:);
    escala = (canal/4) ./ p.uso;

    estac = 4*peso';
    forma = sum(estac .* log(1 + anterior ./ escala), 2);
    k = s.roi(:) .* canal ./ forma;

    p.s = s;
    p.anterior = anterior(:);
    p.total = total;
    p.canal = canal;
    p.escala = repmat(escala, 4, 1);
    p.k = reshape(k .* estac, 20, 1);

    porCanal = repmat(eye(5), 1, 4);
    porTrim = kron(eye(4), ones(1, 5));
    minCanal = (1 - s.variacion) * canal;
    minCanal(1) = s.contratoTV * canal(1);              % contrato de televisión

    p.A = [ones(1, 20); porTrim; -porCanal; porCanal; -eye(20)];
    p.b = [total; s.topeTrim*total*ones(4, 1); -minCanal; (1 + s.variacion)*canal; ...
           -s.presencia*anterior(:)];
    p.limites = [{'Presupuesto anual'}, ...
        arrayfun(@(q) sprintf('Tope del trimestre %d', q), 1:4, 'UniformOutput', false), ...
        strcat({'Mínimo de '}, s.canales), strcat({'Máximo de '}, s.canales), ...
        reshape(string(s.canales') + " en el trimestre " + (1:4), 1, [])]';
    p.limites = cellstr(p.limites);
    assert(all(p.A*p.anterior <= p.b + 1e-9), 'El plan del año pasado no cumple los límites');
end
