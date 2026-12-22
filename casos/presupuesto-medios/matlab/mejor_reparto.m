function r = mejor_reparto(p, b, k)
%MEJOR_REPARTO  Reparto con más beneficio para unos límites b y una respuesta k.
%   El problema es cóncavo: el óptimo es único y se comprueba con las
%   condiciones KKT, no solo con el aviso del optimizador.

    op = optimoptions('fmincon', 'Algorithm', 'interior-point', 'Display', 'none', ...
        'SpecifyObjectiveGradient', true, 'HessianFcn', @(x, ~) hess(x, p, k), ...
        'OptimalityTolerance', 1e-10, 'ConstraintTolerance', 1e-10, 'StepTolerance', 1e-14, ...
        'MaxIterations', 1000);
    x0 = p.anterior;
    [x, ~, salida, ~, mult] = fmincon(@(x) objetivo(x, p, k), x0, p.A, b, [], [], zeros(20, 1), [], [], op);
    assert(salida > 0, 'Sin solución (código %d)', salida);

    [v, g] = beneficio(x, p, k);
    residuo = norm(-g + p.A'*mult.ineqlin - mult.lower, inf);
    assert(residuo < 1e-4 && max(p.A*x - b) < 1e-5, 'No se cumplen las condiciones KKT');

    assert(min(x) > 1e-2, 'Un gasto llega a cero: ese límite tendría que estar en A');
    r.x = x;  r.beneficio = v;  r.mult = mult.ineqlin;
    r.activas = find(mult.ineqlin > 1e-3 & b - p.A*x < 1e-2);
    r.holgura = b - p.A*x;
end

function [f, g] = objetivo(x, p, k)
    [v, dv] = beneficio(x, p, k);  f = -v;  g = -dv;
end

function H = hess(x, p, k)
    [~, ~, h] = beneficio(x, p, k);  H = diag(-h);
end
