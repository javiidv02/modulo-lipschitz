function m = modulos(p, r)
%MODULOS  Sensibilidad del reparto r a los límites de negocio p.b.
%
%   factible: módulo de Lipschitz del conjunto de repartos válidos (TFG),
%             1 / d(0, conv{a_i activas}).
%   optimo:   módulo del mejor reparto. Con curvas estrictamente cóncavas,
%             filas activas independientes y multiplicadores positivos, el
%             óptimo es derivable respecto a b (Fiacco, 1976) y el módulo es
%             la norma de su derivada J (máximo en x, norma del máximo en b).

    a = p.A(r.activas, :);  k = size(a, 1);
    assert(rank(a) == k, 'Las restricciones activas no son independientes');

    op = optimoptions('quadprog', 'Display', 'none', 'OptimalityTolerance', 1e-12);
    [w, ~, salida] = quadprog(2*(a*a'), zeros(k, 1), [], [], ones(1, k), 1, zeros(k, 1), [], [], op);
    assert(salida == 1, 'quadprog no terminó');
    m.factible = 1 / norm(a'*w);
    m.pesos = w;                       % qué límites forman el peor caso

    [~, ~, h] = beneficio(r.x, p, p.k);
    Hi = diag(-1./h);
    m.J = Hi*a' / (a*Hi*a');           % cambio del óptimo por unidad de cada límite
    signos = 2*(dec2bin(0:2^k-1) - '0')' - 1;
    [m.optimo, i] = max(vecnorm(m.J*signos));
    m.peor = signos(:, i);
end
