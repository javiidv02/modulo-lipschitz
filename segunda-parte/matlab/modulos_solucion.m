function r = modulos_solucion(c, A, b, x)
%MODULOS_SOLUCION  Cuánto se mueve la solución óptima cuando cambian los datos.
%
%   r = modulos_solucion(c, A, b, x) estudia, en una solución óptima x de
%
%       minimizar  c'*x   sujeto a   A*x <= b,
%
%   el módulo de Lipschitz del conjunto de soluciones óptimas en tres casos:
%
%       r.lip_b     objetivo fijo: solo cambian los límites b
%       r.lip_c     conjunto factible fijo: solo cambian los costes c
%       r.lip_cb    cambian los dos a la vez
%
%   y además devuelve
%       r.lip_F     módulo del conjunto factible (primera parte del TFG)
%       r.margen_c  cuánto puede cambiar c (norma euclídea) sin que x deje
%                   de ser la única solución óptima; 0 si no es única
%       r.activas   restricciones activas en x
%       r.minimales conjuntos KKT minimales (cada uno, un vector de índices)
%       r.nurnberger  true si se cumple la condición de Nürnberger
%       r.testigo   perturbación con la que se alcanza lip_b
%
%   Normas: euclídea en x y en c, máximo en b. Todas las filas de A se
%   consideran perturbables, incluidas las cotas, que van escritas como filas.
%   Enumera subconjuntos de restricciones activas: pensado para ejemplos
%   pequeños, no para problemas de gran tamaño.

    TOL = 1e-8;
    [m, n] = size(A);
    c = c(:);  b = b(:);  x = x(:);
    assert(numel(c) == n && numel(b) == m && numel(x) == n, 'Dimensiones incompatibles.');
    assert(all(A*x - b <= TOL), 'El punto x no es factible.');

    I = find(abs(A*x - b) <= TOL)';
    r.activas = I;
    r.minimales = conjuntos_minimales(c, A, I, TOL);
    assert(~isempty(r.minimales), 'El punto x no es óptimo: no cumple las condiciones KKT.');

    % Conjunto factible: 1 / d(0, conv{a_i activas}). Si el origen está en la
    % envoltura convexa falla la condición de Slater y ningún módulo en b es finito.
    if isempty(I), r.lip_F = 0; else, r.lip_F = 1 / norm(punto_minimo(A(I,:))); end
    slater = isempty(I) || norm(punto_minimo(A(I,:))) > 1e-6;
    if ~slater, r.lip_F = Inf; end

    % Caso 1: objetivo fijo
    if slater, [r.lip_b, r.testigo] = modulo_objetivo_fijo(A, I, r.minimales, TOL);
    else,      r.lip_b = Inf;  r.testigo = []; end

    % Caso 2: conjunto factible fijo
    r.margen_c = margen_costes(c, A(I,:), TOL);
    if r.margen_c > TOL, r.lip_c = 0; else, r.lip_c = Inf; end

    % Caso 3: cambian los dos
    r.nurnberger = slater && all(cellfun(@numel, r.minimales) == n);
    if r.nurnberger
        r.lip_cb = max(cellfun(@(D) norma_inversa(A(D,:)), r.minimales));
    else
        r.lip_cb = Inf;
    end
end

function M = conjuntos_minimales(c, A, I, TOL)
% D es minimal si y solo si sus filas son independientes y -c es combinación
% de ellas con todos los pesos estrictamente positivos.
    M = {};
    if norm(c) <= TOL, M = {zeros(1, 0)}; return, end
    for k = 1:min(size(A, 2), numel(I))
        for D = subconjuntos(I, k)'
            B = A(D, :)';
            if rank(B) < k, continue, end
            pesos = B \ (-c);
            if norm(B*pesos + c) <= TOL && all(pesos > TOL), M{end+1} = D'; end %#ok<AGROW>
        end
    end
end

function [valor, testigo] = modulo_objetivo_fijo(A, I, M, TOL)
% max 1/d(0, conv G) sobre los D minimales y los conjuntos G independientes
% de filas a_i (i activa) y -a_i (i en D) para los que existe u con
%     g'*u = 1 para g en G,    |a_i'*u| <= 1 para i en D.
    n = size(A, 2);
    op = optimoptions('linprog', 'Display', 'none');
    valor = 0;  testigo = [];
    for q = 1:numel(M)
        D = M{q};
        filas  = [A(I,:); -A(D,:)];
        indice = [I, D];
        for k = 1:min(n, size(filas, 1))
            for g = subconjuntos(1:size(filas, 1), k)'
                G = filas(g, :);
                if rank(G) < k, continue, end
                p = punto_minimo(G);
                if 1/norm(p) <= valor + TOL, continue, end      % no mejora
                [~, ~, estado] = linprog(zeros(n, 1), [A(D,:); -A(D,:)], ones(2*numel(D), 1), ...
                                         G, ones(k, 1), [], [], op);
                assert(estado == 1 || estado == -2, 'linprog terminó con el código %d.', estado);
                if estado == 1
                    valor = 1/norm(p);
                    testigo = struct('D', D, 'J', union(D, indice(g)), 'x', p/norm(p)^2);
                end
            end
        end
    end
end

function r = margen_costes(c, AI, TOL)
% Distancia de -c a la frontera del cono de las filas activas: el menor coste
% por unidad de longitud entre las aristas que salen del vértice.
    n = size(AI, 2);
    if isempty(AI) || rank(AI) < n, r = 0; return, end
    r = Inf;
    for f = subconjuntos(1:size(AI, 1), n-1)'
        N = null(AI(f, :));
        if size(N, 2) ~= 1, continue, end
        for u = [N, -N]
            if all(AI*u <= TOL), r = min(r, c'*u); end
        end
    end
    r = max(r, 0);
end

function v = norma_inversa(B)
% Norma de inv(B) con el máximo en la entrada y la euclídea en la salida:
% se alcanza en un vector de signos.
    n = size(B, 1);
    signos = 2*(dec2bin(0:2^n-1, n) - '0')' - 1;
    v = max(vecnorm(B \ signos));
end

function p = punto_minimo(G)
% Punto de conv{filas de G} más cercano al origen.
    k = size(G, 1);
    if k == 1, p = G'; return, end
    op = optimoptions('quadprog', 'Display', 'none', 'OptimalityTolerance', 1e-13, ...
                      'ConstraintTolerance', 1e-13, 'StepTolerance', 1e-14);
    [w, ~, estado] = quadprog(G*G', zeros(k, 1), [], [], ones(1, k), 1, zeros(k, 1), [], [], op);
    assert(estado > 0, 'quadprog terminó con el código %d.', estado);
    p = G' * w;
end

function S = subconjuntos(v, k)
    if k == 0, S = zeros(1, 0); elseif numel(v) == 1, S = v(ones(k <= 1, 1), 1); else, S = nchoosek(v, k); end
end
