function r = margen_costes(c, AD)
%MARGEN_COSTES  Cuánto pueden cambiar los CPM sin que el plan deje de ser el óptimo.
%   El vértice es óptimo si c'*u >= 0 en las aristas u = -inv(AD)*e_k que salen de él.
U = -inv(AD);                                      % una arista por columna
coste = U'*c;                                      % c'*u, positivo en el óptimo
peso = abs(U)'*c;                                  % sum |c_j u_j|
[r.todos, r.arista] = min(coste ./ peso);          % cambio relativo simultáneo admisible
n = numel(c);  r.baja = -inf(n, 1);  r.sube = inf(n, 1);
for j = 1:n                                        % rango de cada canal por separado
    for k = 1:n
        g = c(j)*U(j, k);
        if g > 1e-9, r.baja(j) = max(r.baja(j), -coste(k)/g); end
        if g < -1e-9, r.sube(j) = min(r.sube(j), -coste(k)/g); end
    end
end
end
