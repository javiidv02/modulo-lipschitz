function [P, filas] = corte_plano(A, b, o, E)
%CORTE_PLANO  Polígono {z en R2 : A*(o + E*z) <= b}. E tiene dos columnas ortonormales.
%   filas(k): restricción que contiene la arista de P(k,:) a P(k+1,:).
P = [-99 -99; 99 -99; 99 99; -99 99];  filas = zeros(4, 1);
for i = 1:size(A, 1)
    g = A(i, :)*E;  h = b(i) - A(i, :)*o;
    if norm(g) < 1e-9
        if h < -1e-7, P = [];  filas = [];  return, end
        continue
    end
    s = h - P*g';  n = size(P, 1);  Q = zeros(0, 2);  f = zeros(0, 1);
    for k = 1:n
        k2 = mod(k, n) + 1;
        if s(k) >= -1e-9
            Q(end+1, :) = P(k, :);                                    %#ok<AGROW>
            if s(k) <= 1e-9 && s(k2) < -1e-9, f(end+1, 1) = i; else, f(end+1, 1) = filas(k); end  %#ok<AGROW>
        end
        if (s(k) > 1e-9 && s(k2) < -1e-9) || (s(k) < -1e-9 && s(k2) > 1e-9)
            Q(end+1, :) = P(k, :) + (P(k2, :) - P(k, :))*s(k)/(s(k) - s(k2));  %#ok<AGROW>
            if s(k) > 0, f(end+1, 1) = i; else, f(end+1, 1) = filas(k); end     %#ok<AGROW>
        end
    end
    P = Q;  filas = f;
    if isempty(P), return, end
end
end
