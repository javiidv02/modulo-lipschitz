function [t, fila] = radio_base(p, b, D)
%RADIO_BASE  Mayor t tal que la base D sigue siendo óptima para TODO cambio |db| <= t*w.
x = p.A(D, :) \ b(D);
N = setdiff(1:numel(b), D);
holgura = b(N) - p.A(N, :)*x;
peor = p.w(N) + abs(p.A(N, :)/p.A(D, :))*p.w(D);   % mayor pérdida de holgura por unidad de t
[t, j] = min(holgura ./ peor);
fila = N(j);
end
