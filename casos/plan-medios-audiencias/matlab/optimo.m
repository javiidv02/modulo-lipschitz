function r = optimo(p, b, c, algoritmo)
%OPTIMO  Plan de coste mínimo, restricciones activas y precios sombra.
if nargin < 2 || isempty(b), b = p.b; end
if nargin < 3 || isempty(c), c = p.c; end
if nargin < 4, algoritmo = 'dual-simplex'; end
op = optimoptions('linprog', 'Display', 'none', 'Algorithm', algoritmo);
[x, coste, salida, ~, mult] = linprog(c, p.A, b, [], [], [], [], op);
r.factible = salida == 1;
assert(salida == 1 || salida == -2, 'linprog terminó con el código %d.', salida);
if ~r.factible, r.x = nan(size(c));  r.coste = NaN;  r.activas = [];  r.lambda = [];  return, end
r.activas = find(abs(p.A*x - b) < 1e-6)';
if numel(r.activas) == numel(x) && rank(p.A(r.activas, :)) == numel(x)
    x = p.A(r.activas, :) \ b(r.activas);        % vértice sin degenerar: se recalcula exacto
    coste = c'*x;
end
r.x = x;  r.coste = coste;  r.lambda = mult.ineqlin;
end
