function [x, r] = plan_con_penalizacion(p, b, x0, mu)
%PLAN_CON_PENALIZACION  min c'*x + (mu/2)*||x - x0||^2  sujeto a  A*x <= b.
%   Cada mu > 0 da un punto de la frontera coste-movimiento, con r = ||x - x0||.
op = optimoptions('quadprog', 'Display', 'none', 'OptimalityTolerance', 1e-12, ...
    'ConstraintTolerance', 1e-12, 'StepTolerance', 1e-14, 'MaxIterations', 1000);
[x, ~, salida] = quadprog(mu*eye(numel(x0)), p.c - mu*x0, p.A, b, [], [], [], [], [], op);
assert(salida > 0, 'quadprog terminó con el código %d.', salida);
r = norm(x - x0);
end
