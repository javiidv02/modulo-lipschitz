function r = mejor_reparto(p, total, k)
%MEJOR_REPARTO  Reparto de "total" con más beneficio, para unas curvas k.
%
%   maximizar  z_1 + ... + z_5
%   sujeto a   z_i <= f_i(x_i),  suma de x_i <= total,  minimo <= x <= maximo
%
%   En el óptimo todos los canales sin límite rinden lo mismo en su último
%   euro (lambda). Despejando: x_i = k_i/lambda - S_i, recortado a sus límites.

    assert(total > sum(p.minimo) && total < sum(p.maximo), 'El total no cabe entre los límites');
    x = @(l) min(max(k/l - p.S, p.minimo), p.maximo);
    [~, gmin] = beneficio(p.maximo, p, k);  [~, gmax] = beneficio(p.minimo, p, k);
    r.lambda = fzero(@(l) sum(x(l)) - total, [min(gmin) max(gmax)], optimset('TolX', 1e-14));
    r.x = x(r.lambda);

    % Condiciones KKT: el problema es cóncavo, así que garantizan el óptimo
    [f, g] = beneficio(r.x, p, k);
    enMin = r.x <= p.minimo + 1e-9;  enMax = r.x >= p.maximo - 1e-9;  libre = ~enMin & ~enMax;
    assert(abs(sum(r.x) - total) < 1e-8 && r.lambda > 0);
    assert(all(abs(g(libre) - r.lambda) < 1e-9) && all(g(enMin) <= r.lambda + 1e-9) ...
        && all(g(enMax) >= r.lambda - 1e-9), 'No se cumplen las condiciones KKT');

    r.z = f;  r.beneficio = sum(f);  r.libre = libre;
    r.mult = [r.lambda; (r.lambda - g).*enMin; (g - r.lambda).*enMax];
    r.activas = find(r.mult > 1e-6);
end
