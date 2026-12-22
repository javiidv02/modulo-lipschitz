%% Ejemplo del capítulo 2 de la memoria
% Problema de cuatro restricciones cuya solución está en un vértice, donde
% se cruzan dos de ellas. No representa un caso de empresa.

c = [-1; -1];
A = [-1.0 -4.0
     -1.0  0.2
     -0.2  1.5
      1.0  0.2];
b = [-30; -5; 20; 20];

r = modulo_lipschitz(c, A, b);

fprintf('Solución: (%.4f, %.4f)\n', r.plan);
fprintf('Restricciones activas: %d y %d\n', r.activas);
fprintf('Distancia: %.4f\n', r.distancia);
fprintf('Módulo de Lipschitz: %.4f\n', r.modulo);
