%% Comprueba los cálculos del caso. Se detiene si algo falla.
p = cargar_caso(supuestos());  r = mejor_reparto(p, p.b, p.k);  m = modulos(p, r);

% 1. El plan del año pasado reproduce las rentabilidades y el reparto del estudio
X = reshape(p.anterior, 5, 4);
B = reshape(p.k .* log(1 + p.anterior./p.escala), 5, 4);
assert(max(abs(sum(B, 2)./sum(X, 2) - p.s.roi(:))) < 1e-10);
assert(max(abs(sum(X, 2)/p.total - p.s.cuota(:)/sum(p.s.cuota))) < 1e-12);

% 2. Gradiente y hessiana de la curva, contra diferencias finitas
[~, g, h] = beneficio(r.x, p, p.k);
for j = 1:20
    e = zeros(20, 1);  e(j) = 1e-3;
    [v1, g1] = beneficio(r.x + e, p, p.k);  [v0, g0] = beneficio(r.x - e, p, p.k);
    assert(abs((v1-v0)/2e-3 - g(j)) < 1e-6 && abs((g1(j)-g0(j))/2e-3 - h(j)) < 1e-6);
end

% 3. Ningún reparto válido al azar rinde más que el propuesto
rng(p.s.semilla);
op = optimoptions('quadprog', 'Display', 'none', 'OptimalityTolerance', 1e-12, 'ConstraintTolerance', 1e-12);
proy = @(x, b) quadprog(eye(20), -x, p.A, b, [], [], zeros(20, 1), [], [], op);
for k = 1:500
    x = proy(r.x + 30*randn(20, 1), p.b);
    assert(beneficio(x, p, p.k) <= r.beneficio + 1e-4);
end

% 4. Módulo de los repartos válidos: nunca se supera y se alcanza
mayor = 0;
for k = 1:500
    b1 = p.b + (2*rand(numel(p.b), 1)-1);  b2 = p.b + (2*rand(numel(p.b), 1)-1);
    x2 = proy(r.x + randn(20, 1), b2);
    mayor = max(mayor, norm(proy(x2, b1) - x2)/norm(b1-b2, inf));
end
assert(mayor <= m.factible + 1e-3);
d = zeros(numel(p.b), 1);  d(r.activas) = -1;                  % todos se endurecen
alcanza = norm(proy(r.x, p.b + d) - r.x);
assert(abs(alcanza - m.factible) < 1e-3, 'No se alcanza: %.4f', alcanza);

% 5. Módulo del óptimo: la derivada coincide con resolver de nuevo
d = zeros(numel(p.b), 1);  d(r.activas) = m.peor;
for t = [1 0.1]
    a = mejor_reparto(p, p.b + t*d, p.k);  c = mejor_reparto(p, p.b - t*d, p.k);
    cociente = norm(a.x - c.x)/(2*t);
    fprintf('Cambio de %.1f: cociente %.4f (módulo %.4f)\n', t, cociente, m.optimo);
end
assert(abs(cociente - m.optimo) < 5e-3*m.optimo);
fprintf('Todo coincide. Mayor ajuste al azar: %.4f; en el peor caso: %.4f; módulo: %.4f\n', mayor, alcanza, m.factible);
