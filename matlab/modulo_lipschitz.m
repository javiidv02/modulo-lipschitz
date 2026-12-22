function r = modulo_lipschitz(c, A, b, lb, ub)
%MODULO_LIPSCHITZ  Cuánto hay que mover un plan cuando cambian sus límites.
%
%   r = modulo_lipschitz(c, A, b, lb, ub) resuelve
%
%       minimizar  c'*x   sujeto a   A*x <= b,   lb <= x <= ub
%
%   y calcula, en la solución óptima, el módulo de Lipschitz del conjunto
%   factible respecto a cambios en b (capítulo 2 de la memoria):
%
%       lip = 1 / d(0, conv{a_i : i activa})
%
%   donde a_i son las filas de A que se cumplen con igualdad.
%
%   Las cotas lb y ub se consideran fijas y, como en la memoria, no entran
%   en la fórmula. Si una cota activa influye en el resultado, hay que
%   escribirla como una fila más de A.
%
%   Devuelve una estructura con:
%       plan             solución óptima
%       valor            valor óptimo de la función objetivo
%       activas          restricciones que el plan cumple sin margen
%       multiplicadores  cuánto cambia el valor óptimo por unidad de b
%       distancia        distancia del origen a la envoltura convexa
%       modulo           módulo de Lipschitz

    if nargin < 4, lb = []; end
    if nargin < 5, ub = []; end
    TOLERANCIA = 1e-6;   % margen por debajo del cual una restricción es activa

    % 1. Mejor plan y restricciones que cumple justo
    opciones = optimoptions('linprog', 'Display', 'none');
    [x, valor, salida, ~, mult] = linprog(c, A, b, [], [], lb, ub, opciones);
    if salida ~= 1
        error('modulo_lipschitz:sinSolucion', ...
              'linprog no encontró una solución óptima (código %d).', salida);
    end
    activas = find(b - A*x < TOLERANCIA);

    r.plan = x;
    r.valor = valor;
    r.activas = activas;
    r.multiplicadores = mult.ineqlin(activas);

    if isempty(activas)   % hay margen en todas: un cambio pequeño no afecta
        r.distancia = Inf;
        r.modulo = 0;
        return
    end

    % 2. Distancia del origen a la envoltura convexa de las filas activas.
    %    Variables: z = [punto; pesos], con punto = suma de pesos por filas.
    filas = A(activas, :);
    n = size(A, 2);
    k = numel(activas);
    H   = blkdiag(eye(n), zeros(k));
    Aeq = [-eye(n), filas'; zeros(1, n), ones(1, k)];
    beq = [zeros(n, 1); 1];
    cotas = [-inf(n, 1); zeros(k, 1)];

    opciones = optimoptions('quadprog', 'Display', 'none');
    [z, ~, salida] = quadprog(H, zeros(n+k, 1), [], [], Aeq, beq, cotas, [], [], opciones);
    if salida ~= 1
        error('modulo_lipschitz:sinDistancia', ...
              'quadprog no pudo calcular la distancia (código %d).', salida);
    end

    % 3. El módulo es el inverso de esa distancia
    r.distancia = norm(z(1:n));
    r.modulo = 1 / r.distancia;
end
