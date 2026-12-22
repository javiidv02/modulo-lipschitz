function q = cara3d(p, b)
%CARA3D  Cara del conjunto factible con YouTube, redes y exterior en su tope y las
%   cuotas de TV (30 %) y display (15 %) activas. Quedan libres z = (TV conectada, audio, prensa):
%   x = q.x0 + q.M*z, y la cara es {z : q.G*z <= q.h}. q.V: sus vértices.
libres = [2 5 8];
x0 = zeros(8, 1);  x0([3 4 6]) = b([7 8 10]);
M = zeros(8, 3);  M(libres, :) = eye(3);
% TV = 0,30*total y display = 0,15*total, luego total = (fijo + libres)/0,55
S = sum(x0);  x0(1) = .30*S/.55;  x0(7) = .15*S/.55;
M(1, :) = .30/.55;  M(7, :) = .15/.55;
G = p.A*M;  h = b - p.A*x0;
usa = vecnorm(G, 2, 2) > 1e-9;
assert(all(h(~usa) >= -1e-7), 'La cara está vacía.');
q.x0 = x0;  q.M = M;  q.G = G(usa, :);  q.h = h(usa);  q.fila = find(usa);
V = zeros(0, 3);
for T = nchoosek(1:numel(q.h), 3)'                 % vértices: tres planos independientes
    if rank(q.G(T, :)) < 3, continue, end
    z = q.G(T, :) \ q.h(T);
    if all(q.G*z <= q.h + 1e-7) && (isempty(V) || min(vecnorm(V - z', 2, 2)) > 1e-6)
        V(end+1, :) = z';                          %#ok<AGROW>
    end
end
q.V = V;
% Caras: vértices de cada plano, ordenados alrededor de su centro
q.caras = {};  q.filaCara = [];
for i = 1:numel(q.h)
    en = find(abs(V*q.G(i, :)' - q.h(i)) < 1e-6);
    if numel(en) < 3, continue, end
    D = V(en, :) - mean(V(en, :), 1);
    base = null(q.G(i, :));
    if rank(D, 1e-6) < 2, continue, end
    [~, o] = sort(atan2(D*base(:, 2), D*base(:, 1)));
    q.caras{end+1} = en(o);  q.filaCara(end+1) = q.fila(i);
end
end
