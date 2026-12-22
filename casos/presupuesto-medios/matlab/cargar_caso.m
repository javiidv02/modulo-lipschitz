function p = cargar_caso(s)
%CARGAR_CASO  Construye la curva de beneficio de cada canal y los límites.
%   s: datos de partida, tal como los devuelve supuestos().
%
%   Beneficio anual del canal i si invierte x (miles de euros):
%       f_i(x) = k_i * log(1 + x/S_i)
%   S_i sale del punto de saturación del estudio y k_i se ajusta para que el
%   reparto de partida rinda exactamente lo que indica el estudio.

    aqui = fileparts(mfilename('fullpath'));
    T = readtable(fullfile(aqui, '..', 'datos', 'dt_simulated_weekly.csv'));
    assert(issorted(T.DATE), 'Las semanas no están en orden');
    T = T(end-s.semanas+1:end, :);
    gasto = T{:, {'tv_S', 'ooh_S', 'print_S', 'search_S', 'facebook_S'}} / 1000;
    assert(~any(isnan(gasto(:))) && all(gasto(:) >= 0), 'Datos no válidos');

    p.s = s;
    p.total = sum(gasto(:));                            % lo único que se toma de Robyn
    p.canal = p.total * s.cuota(:) / sum(s.cuota);      % reparto medio del estudio

    % Inversión semanal media del estudio frente a su punto de saturación
    p.uso = s.mediaMarca * s.cuota(:) / 52 ./ s.saturacion(:);
    p.S = p.canal ./ p.uso;
    p.k = s.roi(:) .* p.canal ./ log(1 + p.uso);

    p.minimo = (1 - s.variacion) * p.canal;
    p.maximo = (1 + s.variacion) * p.canal;

    % Los mismos límites como A*x <= b, para el módulo de Lipschitz
    p.A = [ones(1, 5); -eye(5); eye(5)];
    p.b = [p.total; -p.minimo; p.maximo];
    p.limites = [{'Presupuesto'}, strcat({'Mínimo de '}, s.canales), strcat({'Máximo de '}, s.canales)]';
end
