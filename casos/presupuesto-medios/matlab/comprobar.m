%% Comprueba los cálculos del caso. Se detiene si algo falla.
p = cargar_caso(supuestos());  r = mejor_reparto(p, p.total, p.k);  m = modulos(p, r);

% 1. El reparto de partida reproduce las rentabilidades y las cuotas del estudio
assert(max(abs(beneficio(p.canal, p, p.k)./p.canal - p.s.roi(:))) < 1e-12);
assert(max(abs(p.canal/p.total - p.s.cuota(:)/sum(p.s.cuota))) < 1e-12);

% 2. Derivadas de las curvas, contra diferencias finitas
[~, g, h] = beneficio(r.x, p, p.k);
[f1, g1] = beneficio(r.x + 1e-3, p, p.k);  [f0, g0] = beneficio(r.x - 1e-3, p, p.k);
assert(max(abs((f1-f0)/2e-3 - g)) < 1e-6 && max(abs((g1-g0)/2e-3 - h)) < 1e-6);

% 3. El problema completo en (x, z), con las curvas como restricciones, da lo mismo
op = optimoptions('fmincon', 'Display', 'none', 'OptimalityTolerance', 1e-10, 'ConstraintTolerance', 1e-10, ...
    'StepTolerance', 1e-14, 'MaxFunctionEvaluations', 1e5, 'MaxIterations', 2000);
for total = p.total*[1 0.95 0.9 0.8]
    a = mejor_reparto(p, total, p.k);
    [v, ~, salida] = fmincon(@(v) -sum(v(6:10)), [p.minimo; zeros(5, 1)], [ones(1, 5) zeros(1, 5)], total, [], [], ...
        [p.minimo; zeros(5, 1)], [p.maximo; inf(5, 1)], @(v) curvas(v, p), op);
    assert(salida > 0 && norm(v - [a.x; a.z]) < 1e-2, 'fmincon no coincide: %.2g', norm(v - [a.x; a.z]));
end

% 4. Ningún reparto válido al azar rinde más
rng(p.s.semilla);
oq = optimoptions('quadprog', 'Display', 'none', 'OptimalityTolerance', 1e-12, 'ConstraintTolerance', 1e-12);
proy = @(x, b) quadprog(eye(5), -x, p.A, b, [], [], [], [], [], oq);
for j = 1:500
    x = proy(r.x + 80*randn(5, 1), p.b);
    assert(sum(beneficio(x, p, p.k)) <= r.beneficio + 1e-6);
end

% 5. Recorte pequeño: cada canal libre baja en proporción a su k
a = mejor_reparto(p, p.total - 1, p.k);
assert(max(abs((r.x - a.x) - r.libre.*p.k/sum(p.k(r.libre)))) < 1e-8);

% 6. Módulo de los repartos válidos: nunca se supera y se alcanza
mayor = 0;
for j = 1:500
    b1 = p.b + (2*rand(11, 1)-1);  b2 = p.b + (2*rand(11, 1)-1);
    x2 = proy(r.x + randn(5, 1), b2);
    mayor = max(mayor, norm(proy(x2, b1) - x2)/norm(b1-b2, inf));
end
d = zeros(11, 1);  d(r.activas) = -1;
alcanza = norm(proy(r.x, p.b + d) - r.x);
assert(mayor <= m.factible + 1e-3 && abs(alcanza - m.factible) < 1e-3);

% 7. Módulo del mejor reparto: coincide con resolver de nuevo en el peor caso
d = zeros(11, 1);  d(r.activas) = m.peor;  t = 0.1;  x = zeros(5, 2);
for j = 1:2
    q = p;  b = p.b + (3-2*j)*t*d;
    q.minimo = -b(2:6);  q.maximo = b(7:11);  c = mejor_reparto(q, b(1), p.k);  x(:, j) = c.x;
end
cociente = norm(x(:, 1) - x(:, 2))/(2*t);
assert(abs(cociente - m.optimo) < 1e-3*m.optimo);
fprintf('Todo coincide. Repartos válidos: %.4f al azar, %.4f en el peor caso, módulo %.4f. Mejor reparto: %.4f, módulo %.4f\n', ...
    mayor, alcanza, m.factible, cociente, m.optimo);

function [c, ceq] = curvas(v, p)
    c = v(6:10) - beneficio(v(1:5), p, p.k);  ceq = [];
end
