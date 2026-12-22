function [tramo, fin] = camino(p, delta, tmax)
%CAMINO  Solución óptima exacta de b(t) = b + t*delta, para t entre 0 y tmax.
%   Programación paramétrica: test de la razón en el primal y pivote dual.
%   tramo(k): base D, intervalo [t0, t1], x(t) = x0 + t*dx, precios lambda, entra y sale.
%   fin: si el problema deja de ser factible, el instante y el certificado de Farkas y.
tol = 1e-10;
r = optimo(p);  D = r.activas;
assert(numel(D) == size(p.A, 2), 'El vértice de partida está degenerado.');
t = 0;  entra = [];  sale = [];  tramo = [];  fin = [];
for k = 1:50
    AD = p.A(D, :);
    q.D = D;  q.t0 = t;  q.x0 = AD \ p.b(D);  q.dx = AD \ delta(D);
    q.lambda = AD' \ (-p.c);  q.entra = entra;  q.sale = sale;
    N = setdiff(1:numel(p.b), D);
    h0 = p.b(N) - p.A(N, :)*q.x0;                  % holgura en t: h0 + t*h1 >= 0
    h1 = delta(N) - p.A(N, :)*q.dx;
    cruces = inf(size(h0));
    cruces(h1 < -tol) = -h0(h1 < -tol) ./ h1(h1 < -tol);
    [t1, j] = min(cruces);
    q.t1 = min(t1, tmax);
    tramo = [tramo q];                             %#ok<AGROW>
    if t1 >= tmax, return, end
    e = N(j);                                      % la restricción e está a punto de violarse
    alfa = AD' \ p.A(e, :)';
    if all(alfa <= tol)                            % ningún pivote posible: infactible
        y = zeros(numel(p.b), 1);  y(e) = 1;  y(D) = max(-alfa, 0);
        fin = struct('t', t1, 'y', y, 'fila', e);
        return
    end
    razon = inf(size(alfa));
    razon(alfa > tol) = q.lambda(alfa > tol) ./ alfa(alfa > tol);
    [~, i] = min(razon);
    entra = e;  sale = D(i);  D(i) = e;  D = sort(D);  t = t1;
end
error('Demasiados cambios de base.');
end
