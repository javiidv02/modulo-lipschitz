function [v, g, h] = beneficio(x, p, k)
%BENEFICIO  Beneficio que genera la publicidad antes de restar su coste (miles
%   de euros), con su gradiente y la diagonal de su hessiana.
    v = sum(k .* log(1 + x./p.escala));
    g = k ./ (p.escala + x);
    h = -k ./ (p.escala + x).^2;
end
