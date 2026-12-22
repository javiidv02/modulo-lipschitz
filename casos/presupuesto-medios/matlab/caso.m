%% Caso: cuánto aguanta un presupuesto anual de medios
p = cargar_caso(supuestos());
r = mejor_reparto(p, p.b, p.k);
m = modulos(p, r);
tabla = @(x) reshape(x, 5, 4);

fprintf('Presupuesto: %.0f mil euros\n\nReparto propuesto (miles de euros)\n', p.total);
disp(array2table(round([tabla(r.x), sum(tabla(r.x), 2), p.canal]), 'RowNames', p.s.canales, ...
    'VariableNames', {'T1', 'T2', 'T3', 'T4', 'Anual', 'AnoPasado'}));
antes = beneficio(p.anterior, p, p.k);
fprintf('Beneficio por euro: %.3f (con el reparto del año pasado: %.3f). Diferencia: %.1f mil euros\n\n', ...
    r.beneficio/p.total, antes/p.total, r.beneficio - antes);

% Rentabilidad media y del último euro con el plan del año pasado
[~, g] = beneficio(p.anterior, p, p.k);
ultimo = sum(tabla(g).*tabla(p.anterior), 2)./p.canal;
[~, g] = beneficio(r.x, p, p.k);
ultimoProp = sum(tabla(g).*tabla(r.x), 2)./sum(tabla(r.x), 2);
disp(array2table([p.s.roi(:), p.s.roi(:)/p.s.margen, p.uso, ultimo, ultimoProp], 'RowNames', p.s.canales, ...
    'VariableNames', {'Beneficio_por_euro', 'ROAS_equivalente', 'Uso_saturacion', 'Ultimo_euro_antes', 'Ultimo_euro_propuesta'}));

fprintf('Límites sin margen y beneficio que da relajarlos en 1 euro\n');
for i = r.activas', fprintf('  %-24s %.2f\n', p.limites{i}, r.mult(i)); end
fprintf('\nMódulo del conjunto de repartos válidos: %.4f\n', m.factible);
for i = 1:numel(r.activas), fprintf('  peso en el peor caso: %-24s %.3f\n', p.limites{r.activas(i)}, m.pesos(i)); end
fprintf('Módulo del mejor reparto:                %.4f\n\n', m.optimo);

%% Cambios concretos en los límites
i = @(nombre) find(strcmp(p.limites, nombre));
e = eye(numel(p.b));
recorte = -0.05*p.total*e(:, i('Presupuesto anual'));
exterior = -0.10*p.canal(2)*e(:, i('Mínimo de Exterior'));     % sube el mínimo
tope = -0.05*p.b(5)*e(:, i('Tope del trimestre 4'));
casos = {'Presupuesto -5 %', recorte; 'Mínimo exterior 70 a 80 %', exterior; ...
         'Tope del trimestre 4 -5 %', tope; 'Todo a la vez', recorte + exterior + tope};
op = optimoptions('quadprog', 'Display', 'none');
fprintf('%-27s %8s %8s %8s %8s | %8s %8s %9s\n', 'Cambio', 'tamaño', 'cercano', 'cota', 'mueve', 'óptimo', 'mueve', 'benef.');
escenarios = zeros(size(casos, 1), 7);
for k = 1:size(casos, 1)
    b = p.b + casos{k, 2};  t = norm(casos{k, 2}, inf);
    [z, ~, salida] = quadprog(eye(20), -r.x, p.A, b, [], [], zeros(20, 1), [], [], op);
    assert(salida == 1);
    n = mejor_reparto(p, b, p.k);
    escenarios(k, :) = [t, norm(z - r.x), m.factible*t, sum(abs(z - r.x)), ...
                        norm(n.x - r.x), sum(abs(n.x - r.x)), n.beneficio - r.beneficio];
    fprintf('%-27s %8.1f %8.1f %8.1f %8.1f | %8.1f %8.1f %9.1f\n', casos{k, 1}, escenarios(k, :));
end

%% ¿Y si las rentabilidades estimadas están equivocadas?
% Se sortea la rentabilidad real de cada canal y se compara mantener el plan
% con el que se habría elegido conociéndola.
N = 1000;
q = @(v) quantile(v, [0.5 0.95]);
for error = p.s.errorRoi
    rng(p.s.semilla);
    sigma = sqrt(log(1 + error^2));
    perdida = zeros(N, 1);  movido = zeros(N, 1);
    for j = 1:N
        f = exp(sigma*randn(5, 1) - sigma^2/2);        % media 1, error típico "error"
        real = p.k .* repmat(f, 4, 1);
        ideal = mejor_reparto(p, p.b, real);
        perdida(j) = 1 - beneficio(r.x, p, real)/ideal.beneficio;
        movido(j) = sum(abs(ideal.x - r.x))/2/p.total;
    end
    assert(min(perdida) > -1e-6);
    fprintf('\nCon un error típico del %.0f %% en cada rentabilidad (%d sorteos):\n', 100*error, N);
    fprintf('  Beneficio que se pierde por mantener el plan: mediana %.2f %%, percentil 95 %.2f %%\n', 100*q(perdida));
    fprintf('  Presupuesto mal colocado: mediana %.1f %%, percentil 95 %.1f %%\n', 100*q(movido));
end

%% ¿Y si cambian los datos menos seguros?
variantes = {'Estudio', @(s) s; ...
    'Saturan a la mitad de gasto', @(s) setfield(s, 'saturacion', s.saturacion/2); ...
    'Saturan al doble de gasto', @(s) setfield(s, 'saturacion', s.saturacion*2); ...
    'Redes rinde 1,7 veces la TV', @(s) setfield(s, 'roi', s.roi .* [s.roi(5)/1.7/s.roi(1) 1 1 1 1])};
fprintf('\nReparto anual según los datos de partida (miles de euros)\n%-30s', '');
fprintf('%16s', p.s.canales{:});  fprintf('%26s\n', 'pérdida si no se cambia');
for j = 1:size(variantes, 1)
    pv = cargar_caso(variantes{j, 2}(supuestos()));
    rv = mejor_reparto(pv, pv.b, pv.k);
    fprintf('%-30s', variantes{j, 1});  fprintf('%16.0f', sum(tabla(rv.x), 2));
    fprintf('%24.2f %%\n', 100*(1 - beneficio(r.x, pv, pv.k)/rv.beneficio));
end
