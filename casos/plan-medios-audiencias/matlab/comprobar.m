%% Comprueba los cálculos del caso. Se detiene si algo falla.
p = datos();  n = numel(p.c);  m = numel(p.b);
igual = @(a, b, tol) assert(max(abs(a(:) - b(:))) <= tol, 'No coincide: diferencia %.3g', max(abs(a(:) - b(:))));
r = optimo(p);  x = r.x;  D = r.activas;  AD = p.A(D, :);

%% 1. Óptimo: dos algoritmos, KKT, holgura complementaria y dualidad
otro = optimo(p, p.b, p.c, 'interior-point');
igual(otro.x, x, 1e-5);  igual(otro.coste, r.coste, 1e-4);
assert(numel(D) == n && rank(AD) == n, 'El vértice está degenerado.');
lambda = r.lambda;                                   % multiplicadores de linprog
assert(all(p.A*x - p.b <= 1e-9) && all(lambda >= -1e-10));
igual(p.c + p.A'*lambda, zeros(n, 1), 1e-8);
igual(lambda.*(p.A*x - p.b), zeros(m, 1), 1e-8);
igual(-p.b'*lambda, r.coste, 1e-7);
assert(all(-AD' \ p.c > 0), 'Con algún multiplicador nulo la solución podría no ser única.');
disp('1. Óptimo, KKT y dualidad: correcto.');

%% 2. Proyección por quadprog contra sus condiciones KKT
b1 = p.b + p.delta;
[q, dF, mu] = mas_cercano(p.A, b1, x);
assert(all(p.A*q - b1 <= 1e-8) && all(mu >= -1e-8));
igual(q - x + p.A'*mu, zeros(n, 1), 1e-6);
igual(mu.*(p.A*q - b1), zeros(m, 1), 1e-6);
disp('2. Plan válido más cercano (KKT de la proyección): correcto.');

%% 3. Los dos módulos se alcanzan y la simulación no los supera mientras la base no cambia
KF = modulo_factible(AD, p.w(D));  [KS, s] = modulo_solucion(AD, p.w(D));
t = 0.005;
[~, d] = mas_cercano(p.A, p.b - t*p.w.*ismember((1:m)', D), x);
igual(d, t*KF, 1e-6);
db = zeros(m, 1);  db(D) = t*p.w(D).*s;  v = optimo(p, p.b + db);
assert(isequal(v.activas, D));  igual(norm(v.x - x), t*KS, 1e-6);
radio = radio_base(p, p.b, D);
rng(2);  mayorF = 0;  mayorS = 0;
for j = 1:500
    db = 0.999*radio*p.w.*(2*rand(m, 1) - 1);
    v = optimo(p, p.b + db);
    assert(isequal(v.activas, D), 'La base cambió dentro del radio.');
    mayorS = max(mayorS, norm(v.x - x)/max(abs(db(p.w > 0))./p.w(p.w > 0)));
    [~, d] = mas_cercano(p.A, p.b + db, x);
    mayorF = max(mayorF, d/max(abs(db(p.w > 0))./p.w(p.w > 0)));
end
assert(mayorF <= KF + 1e-5 && mayorS <= KS + 1e-5);
fprintf('3. Módulos: se alcanzan; en 500 casos dentro del radio %.4f, máximos %.2f de %.2f y %.2f de %.2f.\n', ...
    radio, mayorF, KF, mayorS, KS);

%% 4. Camino paramétrico contra linprog en 200 valores de t
[tramo, fin] = camino(p, p.delta, 2);
for t = linspace(0, fin.t - 1e-4, 200)
    k = find([tramo.t0] <= t, 1, 'last');
    v = optimo(p, p.b + t*p.delta);
    assert(v.factible);  igual(v.x, tramo(k).x0 + t*tramo(k).dx, 1e-5);
end
v = optimo(p, p.b + (fin.t + 1e-4)*p.delta);  assert(~v.factible);
fprintf('4. Camino paramétrico: coincide en 200 puntos; %d tramos; infactible desde t = %.4f.\n', numel(tramo), fin.t);

%% 5. En cada cambio de base: dos conjuntos KKT minimales, ambos con una vecindad propia
for k = 2:numel(tramo)
    t = tramo(k).t0;  b = p.b + t*p.delta;  y = tramo(k).x0 + t*tramo(k).dx;
    I = find(abs(p.A*y - b) < 1e-7)';
    assert(numel(I) == n + 1);
    minimales = 0;
    for E = nchoosek(I, n)'
        AE = p.A(E, :);
        if rank(AE) < n, continue, end
        pesos = AE' \ (-p.c);
        if all(pesos > 1e-9)
            minimales = minimales + 1;
            assert(isequal(E', tramo(k-1).D) || isequal(E', tramo(k).D));
            % perturbando solo límites con w > 0 queda activa exactamente la base E
            fuera = setdiff(I, E');
            g = zeros(m, 1);  g(E) = -(p.A(fuera, :)/AE)';  g(fuera) = 1;   % gradiente de la holgura
            assert(any(abs(g.*p.w) > 1e-9));
            db = 1e-6*p.w.*sign(g);
            v = optimo(p, b + db);
            assert(isequal(v.activas, E'), 'No se aísla la base.');
        end
    end
    assert(minimales == 2);
    KFt = modulo_factible(p.A(I, :), p.w(I));
    assert(KFt >= max(modulo_factible(p.A(tramo(k-1).D, :), p.w(tramo(k-1).D)), ...
                      modulo_factible(p.A(tramo(k).D, :), p.w(tramo(k).D))) - 1e-5);
end
disp('5. Cambios de base: dos conjuntos KKT minimales y vecindad propia en los tres.');

%% 6. Certificado de Farkas de la infactibilidad
y = fin.y;
assert(all(y >= 0));  igual(p.A'*y, zeros(n, 1), 1e-10);
assert((p.b + (fin.t + 1e-3)*p.delta)'*y < 0 && (p.b + (fin.t - 1e-3)*p.delta)'*y > 0);
disp('6. Certificado de Farkas: correcto.');

%% 7. Vértices de la cara en 3D por enumeración, y regiones críticas contra linprog
for t = [0 1]
    b = p.b + t*p.delta;  c3 = cara3d(p, b);
    for j = 1:size(c3.V, 1)
        y = c3.x0 + c3.M*c3.V(j, :)';
        assert(all(p.A*y - b <= 1e-7) && rank(p.A(abs(p.A*y - b) < 1e-6, :)) == n, 'No es un vértice de F.');
    end
    if t == 0, assert(size(c3.V, 1) == 14); else, assert(size(c3.V, 1) == 4); end
    % toda dirección lineal tiene su máximo en uno de los vértices listados
    rng(3);  op = optimoptions('linprog', 'Display', 'none');
    for j = 1:100
        g = randn(3, 1);  [~, val] = linprog(-g, c3.G, c3.h, [], [], [], [], op);
        igual(-val, max(c3.V*g), 1e-5);
    end
end
[reg, B, caja] = regiones(p);
rng(4);  nf = 0;
for j = 1:1000
    z = caja(:, 1) + diff(caja, 1, 2).*rand(2, 1);  b = p.b + B*z;
    v = optimo(p, b);
    dentro = find(arrayfun(@(q) inpolygon(z(1), z(2), q.P(:,1), q.P(:,2)), reg));
    if v.factible
        assert(~isempty(dentro), 'Punto factible sin región.');
        E = reg(dentro(1)).D;  igual(v.x, p.A(E, :) \ b(E), 1e-5);
    else
        assert(isempty(dentro), 'Punto infactible dentro de una región.');  nf = nf + 1;
    end
end
fprintf('7. Cara 3D y %d regiones críticas: coinciden en 1000 puntos (%d infactibles).\n', numel(reg), nf);

%% 8. Margen de los costes: por debajo no salta, por encima sí
mg = margen_costes(p.c, AD);
u = -AD \ ((1:n)' == mg.arista);                    % peor dirección relativa: contra la arista
for f = [0.999 1.001]
    c = p.c.*(1 - f*mg.todos*sign(u));
    v = optimo(p, p.b, c);
    if f < 1, igual(v.x, x, 1e-6); else, assert(norm(v.x - x) > 1); end
end
for j = 1:n
    for lado = [mg.baja(j) mg.sube(j)]
        if ~isfinite(lado) || lado <= -1, continue, end
        for f = [0.999 1.001]
            c = p.c;  c(j) = c(j)*(1 + f*lado);  v = optimo(p, p.b, c);
            if f < 1, igual(v.x, x, 1e-6); else, assert(norm(v.x - x) > 0.1); end
        end
    end
end
fprintf('8. Margen de costes %.4f %% y rangos por canal: correctos.\n', 100*mg.todos);

%% 9. Frontera coste-movimiento por dos métodos, y convexidad
v = optimo(p, b1);  dS = norm(v.x - x);
op = optimoptions('fmincon', 'Display', 'none', 'Algorithm', 'sqp', 'OptimalityTolerance', 1e-10, ...
    'ConstraintTolerance', 1e-10, 'StepTolerance', 1e-12, 'MaxIterations', 1000, ...
    'SpecifyObjectiveGradient', true, 'SpecifyConstraintGradient', true);
radios = linspace(dF + 0.02, dS - 0.02, 9);  coste = zeros(size(radios));
for i = 1:numel(radios)
    y = plan_con_radio(p, b1, x, radios(i));  coste(i) = p.c'*y;
    [z, f, salida] = fmincon(@(z) lineal(z, p.c), (q + v.x)/2, p.A, b1, [], [], [], [], ...
        @(z) bola(z, x, radios(i)), op);
    assert(salida > 0);  igual(f, coste(i), 1e-3);  igual(z, y, 1e-2);
end
assert(all(diff(coste) < 0) && all(diff(coste, 2) > -1e-4));
disp('9. Frontera: quadprog penalizado y fmincon coinciden; decreciente y convexa.');

%% 10. Con w = 1 y las cotas escritas como filas, coincide con modulos_solucion.m (segunda parte)
addpath(fullfile(fileparts(mfilename('fullpath')), '..', '..', '..', 'segunda-parte', 'matlab'));
ref = modulos_solucion(p.c, p.A, p.b, x);
assert(ref.nurnberger && numel(ref.minimales) == 1);
igual(ref.lip_F, modulo_factible(AD, ones(n, 1)), 1e-5);
igual(ref.lip_cb, modulo_solucion(AD, ones(n, 1)), 1e-8);
igual(ref.lip_b, ref.lip_cb, 1e-5);
igual(ref.margen_c, min(margen_dist(p.c, AD)), 1e-8);
fprintf('10. Coincide con modulos_solucion.m: lip F = %.4f, lip S = %.4f (w = 1).\n', ref.lip_F, ref.lip_cb);
disp('TODO CORRECTO');

function [f, g] = lineal(z, c), f = c'*z;  g = c; end
function [c, ceq, gc, gceq] = bola(z, x0, radio)
    c = sum((z - x0).^2) - radio^2;  ceq = [];  gc = 2*(z - x0);  gceq = [];
end
function d = margen_dist(c, AD)                     % c'u/||u|| en las aristas del vértice
    U = -inv(AD);  d = (U'*c)./vecnorm(U)';
end
