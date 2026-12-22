%% Contrasta las fórmulas con ejemplos publicados y con simulación
% Se detiene con un error si algo no coincide.
igual = @(a, b) assert(all(abs(a(:) - b(:)) < 1e-5), 'No coincide: %g frente a %g', a(1), b(1));

%% 1. Ejemplos publicados
% Cánovas, Kruger, López, Parra y Théra (2014), ejemplos 1 y 2: raíz de 17
c = [1; 1/3];  A = [-1 0; -1 -1/2; -1 -1; -1 1];
e1 = modulos_solucion(c, A(1:3,:), zeros(3,1), [0;0]);
e2 = modulos_solucion(c, A, zeros(4,1), [0;0]);
igual([e1.lip_cb e1.lip_b e2.lip_cb e2.lip_b], sqrt(17)*[1 1 1 1]);
% Camacho, Cánovas, Gfrerer y Parra, ejemplo 3: raíz de 5 entre 2
e3 = modulos_solucion([1;0], [1 0; 0 1; -2 0; 0 -1], [1;0;0;1], [0;0]);
igual(e3.lip_b, sqrt(5)/2);
fprintf('Ejemplos publicados: coinciden los tres.\n');

%% 2. Problemas al azar
% (a) la perturbación testigo alcanza el módulo; (b) ningún par de límites al
% azar lo supera; (c) con c = 0 se recupera el módulo de la primera parte;
% (d) con la condición de Nürnberger coinciden los casos 1 y 3.
rng(20261222);
casos = 0;  conNC = 0;  peor = 0;  cerca = 0;
while casos < 60
    n = randi([2 3]);  m = n + randi([0 2]);
    A = randi([-3 3], m, n);
    A(:, 1) = -abs(A(:, 1)) - 1;                 % (1,0,...) es estrictamente interior: Slater
    D0 = randperm(m, randi([1 n]));              % -c combinación de pocas filas: casos con y sin NC
    c = -A(D0, :)' * randi([1 3], numel(D0), 1);
    r = modulos_solucion(c, A, zeros(m, 1), zeros(n, 1));
    casos = casos + 1;

    % (a)
    t = r.testigo;  b1 = ones(m, 1)*50;  b1(t.J) = 0;
    b2 = b1;  b2(t.J) = max(A(t.J,:)*t.x, 0);  b2(t.D) = A(t.D,:)*t.x;
    assert(norm(b2 - b1, inf) <= 1 + 1e-6);
    assert(c'*t.x <= valor(c, A, b2) + 1e-6, 'El testigo no es óptimo');
    igual(distancia(t.x, c, A, b1), r.lip_b);

    % (b)
    mayor = 0;
    for k = 1:60
        b1 = 2*rand(m, 1) - 1;
        b2 = b1 + 10^(-rand)*(2*rand(m, 1) - 1);
        x2 = cercano(5*randn(n, 1), c, A, b2);
        mayor = max(mayor, distancia(x2, c, A, b1)/norm(b1 - b2, inf));
    end
    assert(mayor <= r.lip_b*(1 + 1e-4), 'La simulación supera el módulo');
    peor = max(peor, mayor/r.lip_b);  cerca = cerca + (mayor > 0.8*r.lip_b);

    % (c) y (d)
    r0 = modulos_solucion(zeros(n, 1), A, zeros(m, 1), zeros(n, 1));
    igual(r0.lip_b, r0.lip_F);
    if r.nurnberger, conNC = conNC + 1;  igual(r.lip_b, r.lip_cb); end
end
fprintf('%d problemas al azar (%d con Nürnberger): el testigo alcanza el módulo en todos.\n', casos, conNC);
fprintf('%d pares al azar: ninguno lo supera (mayor cociente simulado/fórmula: %.4f).\n', 60*casos, peor);

%% 3. Estable por separado, inestable a la vez
c = [0; -1];  A = [0 1; 1 1; -1 1];
r = modulos_solucion(c, A, zeros(3,1), [0;0]);
igual([r.lip_b r.lip_c], [sqrt(5) 0]);  assert(isinf(r.lip_cb));
disp('Techo plano: tamaño del cambio en c y b, y cociente salto/cambio');
e = 1e-2;
for eta = [1e-2 1e-3 1e-4]
    b = [0; e; e];                                 % aparece un techo plano de anchura 2e
    x1 = linprog([ eta; -1], A, b, [], [], [], [], optimoptions('linprog','Display','none'));
    x2 = linprog([-eta; -1], A, b, [], [], [], [], optimoptions('linprog','Display','none'));
    fprintf('  %.0e   salto %.4f   cociente %.1f\n', 2*eta, norm(x1 - x2), norm(x1 - x2)/(2*eta));
end

function v = valor(c, A, b)
    [~, v, estado] = linprog(c, A, b, [], [], [], [], optimoptions('linprog', 'Display', 'none', ...
        'OptimalityTolerance', 1e-9, 'ConstraintTolerance', 1e-9));
    assert(estado == 1);
end
function y = cercano(x, c, A, b)          % solución óptima más cercana a x
    op = optimoptions('quadprog', 'Display', 'none', 'OptimalityTolerance', 1e-12, 'ConstraintTolerance', 1e-10);
    [y, ~, estado] = quadprog(eye(numel(x)), -x, [A; c'], [b; valor(c, A, b) + 1e-9], [], [], [], [], [], op);
    assert(estado > 0, 'quadprog terminó con el código %d.', estado);
end
function d = distancia(x, c, A, b), d = norm(x - cercano(x, c, A, b)); end
