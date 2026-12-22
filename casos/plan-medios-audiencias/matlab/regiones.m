function [reg, B, caja] = regiones(p, caja)
%REGIONES  Regiones críticas en el plano z = (cambio relativo de impactos 18-34,
%   cambio relativo del inventario de YouTube). En cada una la base D no cambia y
%   x(z) = AD \ (b(D) + B(D,:)*z). Cada región es el polígono {z : AD^-1 factible}.
%   Se recorren por vecindad: cada arista se cruza con un pivote dual.
if nargin < 2, caja = [-0.05 0.25; -0.40 0.10]; end
B = zeros(numel(p.b), 2);
B(1, 1) = p.b(1);                  % b(1) = -35, así que b(1)*(1 + z1)
B(7, 2) = p.b(7);                  % b(7) =  20, así que b(7)*(1 + z2)
G0 = [-1 0; 1 0; 0 -1; 0 1];  h0 = [-caja(1,1); caja(1,2); -caja(2,1); caja(2,2)];

r = optimo(p);  cola = {r.activas};  vistas = {r.activas};  reg = [];
while ~isempty(cola)
    D = cola{1};  cola(1) = [];
    AD = p.A(D, :);  N = setdiff(1:numel(p.b), D);
    G = p.A(N, :)*(AD \ B(D, :)) - B(N, :);
    h = p.b(N) - p.A(N, :)*(AD \ p.b(D));
    [P, f] = corte_plano([G0; G], [h0; h], [0; 0], eye(2));
    if isempty(P) || polyarea(P(:, 1), P(:, 2)) < 1e-9, continue, end
    reg = [reg struct('D', D, 'P', P)];                      %#ok<AGROW>
    lambda = AD' \ (-p.c);
    for e = N(unique(f(f > 4)) - 4)                          % aristas que no son de la caja
        alfa = AD' \ p.A(e, :)';
        if all(alfa <= 1e-10), continue, end                 % al otro lado no hay plan factible
        razon = inf(size(alfa));
        razon(alfa > 1e-10) = lambda(alfa > 1e-10) ./ alfa(alfa > 1e-10);
        for i = find(razon <= min(razon) + 1e-9)'
            E = D;  E(i) = e;  E = sort(E);
            if ~any(cellfun(@(V) isequal(V, E), vistas))
                vistas{end+1} = E;  cola{end+1} = E;         %#ok<AGROW>
            end
        end
    end
end
% Orden de lectura: primero la base actual, luego de izquierda a derecha
c = arrayfun(@(q) mean(q.P, 1), reg, 'UniformOutput', false);  c = vertcat(c{:});
[~, o] = sortrows(c(2:end, :));
reg = reg([1; o + 1]);
end
