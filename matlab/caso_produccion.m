%% Caso de la fábrica (capítulo 3 de la memoria)
% Una empresa fabrica dos productos, P1 (5 €/unidad) y P2 (4 €/unidad), y
% quiere gastar lo mínimo cumpliendo sus límites diarios.

c  = [5; 4];              % coste por unidad de P1 y P2
A  = [ 2  1               % materia prima:  2*P1 + P2 <= 100 kg
      -1 -1];             % demanda mínima: P1 + P2 >= 30, con el signo cambiado
b  = [100; -30];
lb = [0; 0];              % no se fabrican unidades negativas
ub = [40; 60];            % capacidad máxima de cada producto

r = modulo_lipschitz(c, A, b, lb, ub);

fprintf('Plan más barato: %.0f de P1 y %.0f de P2\n', r.plan);
fprintf('Coste: %.0f euros al día\n', r.valor);
fprintf('Restricción sin margen: la número %d (demanda mínima)\n', r.activas);
fprintf('Coste de exigir una unidad más: %.0f euros\n', r.multiplicadores);
fprintf('Módulo de Lipschitz: %.4f\n', r.modulo);

%% ¿Y si la demanda mínima sube de 30 a 35?
% Plan válido más cercano al actual: el que minimiza la distancia a r.plan.
subida  = 5;
b_nuevo = b - [0; subida];
opciones = optimoptions('quadprog', 'Display', 'none');
cercano = quadprog(eye(2), -r.plan, A, b_nuevo, [], [], lb, ub, [], opciones);

fprintf('\nSi la demanda sube %d unidades:\n', subida);
fprintf('  Plan válido más cercano: %.1f de P1 y %.1f de P2\n', cercano);
fprintf('  Distancia al plan actual: %.4f\n', norm(cercano - r.plan));
fprintf('  Lo que anticipa el módulo: %.4f x %d = %.4f\n', r.modulo, subida, r.modulo*subida);
