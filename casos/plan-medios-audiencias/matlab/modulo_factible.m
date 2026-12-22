function [K, y] = modulo_factible(AI, wI)
%MODULO_FACTIBLE  Módulo de Lipschitz del conjunto factible con pesos.
%   AI: filas activas. wI >= 0: cuánto cambia cada límite por unidad de perturbación.
%
%       K = max { wI'*y : y >= 0, ||AI'*y|| <= 1 } = 1 / min { ||AI'*y|| : wI'*y = 1, y >= 0 }
%
%   Con wI = 1 es la fórmula del TFG, 1/d(0, conv{a_i}).
k = size(AI, 1);
op = optimoptions('quadprog', 'Display', 'none', 'OptimalityTolerance', 1e-14, ...
    'ConstraintTolerance', 1e-12, 'StepTolerance', 1e-15, 'MaxIterations', 1000);
[y, ~, salida] = quadprog(AI*AI', zeros(k, 1), [], [], wI(:)', 1, zeros(k, 1), [], [], op);
assert(salida > 0, 'quadprog terminó con el código %d.', salida);
K = 1/norm(AI'*y);
end
