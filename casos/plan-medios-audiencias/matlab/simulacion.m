function [t, razon] = simulacion(p, cpm, N, semilla)
%SIMULACION  Cambian límites (hasta un 3 %) y CPM (hasta +-cpm) a la vez.
%   razon = movimiento del óptimo / (lip S * t). Por encima de 1 supera la cota local.
r = optimo(p);
K = modulo_solucion(p.A(r.activas, :), p.w(r.activas));
rng(semilla);
t = zeros(N, 1);  razon = zeros(N, 1);
for j = 1:N
    t(j) = 0.001 + 0.029*rand;
    b = p.b + t(j)*p.w.*(2*rand(size(p.b)) - 1);
    c = p.c .* (1 + cpm*(2*rand(size(p.c)) - 1));
    s = optimo(p, b, c);
    razon(j) = norm(s.x - r.x)/(K*t(j));
end
end
