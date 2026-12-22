%% Caso: optimizar el reparto anual de un presupuesto de medios
p = cargar_caso(supuestos());
r = mejor_reparto(p, p.total, p.k);
m = modulos(p, r);
nombres = p.s.canales;

fprintf('Curvas: beneficio = k*log(1 + x/S), en miles de euros\n');
[f0, g0] = beneficio(p.canal, p, p.k);  [~, g1] = beneficio(r.x, p, p.k);
disp(array2table([p.k p.S p.canal f0 g0 r.x r.z r.z./r.x g1], 'RowNames', nombres, 'VariableNames', ...
    {'k', 'S', 'Partida', 'Benef_partida', 'Ultimo_partida', 'Propuesta', 'Benef_propuesta', 'Benef_por_euro', 'Ultimo_propuesta'}));
fprintf('Presupuesto %.1f. Beneficio: partida %.1f (%.3f por euro), propuesta %.1f (%.3f). Diferencia %.1f\n', ...
    p.total, sum(f0), sum(f0)/p.total, r.beneficio, r.beneficio/p.total, r.beneficio - sum(f0));
fprintf('Rentabilidad del último euro (lambda): %.4f\n', r.lambda);
fprintf('Módulo de los repartos válidos %.4f; módulo del mejor reparto %.4f\n', m.factible, m.optimo);

%% Sin la banda del 30 % (solo para ver por qué hace falta)
q = p;  q.minimo = zeros(5, 1);  q.maximo = p.total*ones(5, 1);
libre = mejor_reparto(q, p.total, p.k);
fprintf('\nSin banda: beneficio %.1f, reparto', libre.beneficio);  fprintf(' %.0f', libre.x);
fprintf('\n  veces el gasto de partida:');  fprintf(' %.1f', libre.x./p.canal);  fprintf('\n');

%% Recorte del presupuesto: de dónde se quita cada euro
recortes = [0.05 0.10 0.20 0.25];
fprintf('\nReparto de cada euro recortado entre los canales libres:');
fprintf(' %.3f', p.k(r.libre)/sum(p.k(r.libre)));  fprintf(' (%s)\n', strjoin(nombres(r.libre), ', '));
posible = @(x) all(x >= p.minimo - 1e-9);
for t = recortes
    n = mejor_reparto(p, (1-t)*p.total, p.k);  quita = t*p.total;
    fprintf('Recorte %2.0f %% (%.1f): cambio', 100*t, quita);  fprintf(' %7.1f', n.x - r.x);
    fprintf(' | beneficio %.1f (%.2f %%), lambda %.3f\n', n.beneficio - r.beneficio, 100*(n.beneficio/r.beneficio-1), n.lambda);
    formas = {'todo de televisión', [1 0 0 0 0]'; 'todo de buscadores', [0 0 0 1 0]'; 'a partes iguales entre los dos', [.5 0 0 .5 0]'; ...
              'mismo porcentaje en todos', r.x/p.total};
    for j = 1:size(formas, 1)
        x = r.x - quita*formas{j, 2};
        if any(x < 0), fprintf('    %-32s imposible\n', formas{j, 1}); continue, end
        nota = '';  if ~posible(x), nota = '(incumple algún mínimo)'; end
        fprintf('    %-32s pierde %.1f más %s\n', formas{j, 1}, n.beneficio - sum(beneficio(x, p, p.k)), nota);
    end
end
fprintf('La televisión llega a su mínimo con un recorte del %.1f %%\n', 100*(1 - totalTV(p)/p.total));

%% Un canal rinde un 20 % menos de lo previsto: cómo se recoloca
fprintf('\n%-30s', 'Rinde un 20 % menos');  fprintf('%16s', nombres{:});  fprintf('   se mueve  sin mover  gana\n');
for i = 1:5
    k = p.k;  k(i) = 0.8*k(i);  n = mejor_reparto(p, p.total, k);
    fprintf('%-30s', nombres{i});  fprintf('%16.1f', n.x - r.x);
    igual = sum(beneficio(r.x, p, k));
    fprintf('%10.1f %10.1f %6.1f\n', sum(abs(n.x - r.x))/2, igual - r.beneficio, n.beneficio - igual);
end

%% ¿Y si las rentabilidades estimadas están equivocadas?
N = 1000;  cuantil = @(v) quantile(v, [0.5 0.95]);
for error = p.s.errorRoi
    rng(p.s.semilla);
    sigma = sqrt(log(1 + error^2));  perdida = zeros(N, 1);
    for j = 1:N
        real = p.k .* exp(sigma*randn(5, 1) - sigma^2/2);   % media 1, error típico "error"
        ideal = mejor_reparto(p, p.total, real);
        perdida(j) = 1 - sum(beneficio(r.x, p, real))/ideal.beneficio;
    end
    assert(min(perdida) > -1e-9);
    fprintf('\nError típico del %.0f %%: se pierde un %.2f %% (mediana) y un %.2f %% (percentil 95)', 100*error, 100*cuantil(perdida));
end

%% ¿Y si cambian los datos menos seguros?
variantes = {'Estudio', @(s) s; ...
    'Saturan a la mitad de gasto', @(s) setfield(s, 'saturacion', s.saturacion/2); ...
    'Saturan al doble de gasto', @(s) setfield(s, 'saturacion', s.saturacion*2); ...
    'Redes rinde 1,7 veces la TV', @(s) setfield(s, 'roi', s.roi .* [s.roi(5)/1.7/s.roi(1) 1 1 1 1])};
fprintf('\n\n%-30s', 'Datos de partida');  fprintf('%16s', nombres{:});  fprintf('   pérdida si no se cambia\n');
for j = 1:size(variantes, 1)
    pv = cargar_caso(variantes{j, 2}(supuestos()));  rv = mejor_reparto(pv, pv.total, pv.k);
    fprintf('%-30s', variantes{j, 1});  fprintf('%16.0f', rv.x);
    fprintf('%18.2f %%\n', 100*(1 - sum(beneficio(r.x, pv, pv.k))/rv.beneficio));
end

function t = totalTV(p)
    % Presupuesto con el que la televisión toca su mínimo
    [~, g] = beneficio(p.minimo, p, p.k);
    t = sum(min(max(p.k/g(1) - p.S, p.minimo), p.maximo));
end
