function [y, d, mult] = mas_cercano(A, b, x)
%MAS_CERCANO  Proyección euclídea de x sobre {y : A*y <= b}. Plan válido más cercano.
op = optimoptions('quadprog', 'Display', 'none', 'OptimalityTolerance', 1e-12, ...
    'ConstraintTolerance', 1e-12, 'StepTolerance', 1e-14, 'MaxIterations', 500);
[y, ~, salida, ~, m] = quadprog(eye(numel(x)), -x, A, b, [], [], [], [], [], op);
assert(salida > 0, 'quadprog terminó con el código %d.', salida);
d = norm(y - x);  mult = m.ineqlin;
end
