%% Comprueba que el código reproduce los resultados de la memoria
% Se detiene con un error si alguno no coincide.

igual = @(a, b) assert(all(abs(a(:) - b(:)) < 1e-4), 'No coincide con la memoria');

% Capítulo 3: la fábrica
A = [2 1; -1 -1];  b = [100; -30];  lb = [0; 0];  ub = [40; 60];
fabrica = modulo_lipschitz([5; 4], A, b, lb, ub);
igual(fabrica.plan, [0; 30]);
igual(fabrica.valor, 120);
igual(fabrica.activas, 2);
igual(fabrica.multiplicadores, 4);
igual(fabrica.distancia, 1.4142);
igual(fabrica.modulo, 0.7071);

% Capítulo 2: el ejemplo teórico
teorico = modulo_lipschitz([-1; -1], [-1 -4; -1 0.2; -0.2 1.5; 1 0.2], [-30; -5; 20; 20]);
igual(teorico.plan, [16.8831; 15.5844]);
igual(teorico.activas, [3; 4]);
igual(teorico.distancia, 0.8705);
igual(teorico.modulo, 1.1488);

% El módulo es un máximo: con cambios pequeños al azar en los límites, el
% ajuste necesario nunca lo supera, y en algún caso se queda muy cerca.
rng(1);
opciones = optimoptions('quadprog', 'Display', 'none', ...
                        'OptimalityTolerance', 1e-12, 'ConstraintTolerance', 1e-12);
proyectar = @(punto, limites) quadprog(eye(2), -punto, A, limites, [], [], lb, ub, [], opciones);
mayor = 0;
for k = 1:300
    b1 = b + 0.5*(2*rand(2, 1) - 1);
    b2 = b + 0.5*(2*rand(2, 1) - 1);
    x2 = proyectar(fabrica.plan + randn(2, 1), b2);   % plan válido con b2
    ajuste = norm(proyectar(x2, b1) - x2);            % lo que hay que moverlo con b1
    mayor = max(mayor, ajuste / norm(b1 - b2, inf));
end
assert(mayor <= fabrica.modulo + 1e-3, 'Un ajuste supera el módulo');
assert(mayor >= 0.99*fabrica.modulo, 'El módulo no llega a alcanzarse');

fprintf('Todo coincide. Mayor ajuste observado: %.4f (módulo: %.4f)\n', mayor, fabrica.modulo);
