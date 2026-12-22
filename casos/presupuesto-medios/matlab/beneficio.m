function [f, g, h] = beneficio(x, p, k)
%BENEFICIO  Beneficio de cada canal antes de restar la inversión (miles de euros),
%   rentabilidad del último euro (derivada) y segunda derivada.
    f = k .* log(1 + x./p.S);
    g = k ./ (p.S + x);
    h = -k ./ (p.S + x).^2;
end
