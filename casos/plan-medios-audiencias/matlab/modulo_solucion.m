function [K, s] = modulo_solucion(AD, wD)
%MODULO_SOLUCION  Módulo de la solución mientras la base D no cambie: x(b) = AD \ b(D).
%
%       K = max { ||AD \ (wD .* s)|| : s en {-1,1}^n }
n = size(AD, 1);
S = 2*(dec2bin(0:2^n-1, n) - '0')' - 1;
[K, j] = max(vecnorm(AD \ (wD(:) .* S)));
s = S(:, j);
end
