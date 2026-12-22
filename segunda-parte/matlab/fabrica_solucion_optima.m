%% La fábrica de la primera parte: ¿cuánto cambia el mejor plan?
c = [5; 4];
A = [ 2  1        % 1 materia prima
     -1 -1        % 2 demanda mínima
      1  0        % 3 capacidad de P1
      0  1        % 4 capacidad de P2
     -1  0        % 5 P1 >= 0
      0 -1];      % 6 P2 >= 0
b = [100; -30; 40; 60; 0; 0];
op = optimoptions('linprog', 'Display', 'none');
x = linprog(c, A, b, [], [], [], [], op);
r = modulos_solucion(c, A, b, x);
fprintf('Plan óptimo (%.0f, %.0f), coste %.0f, activas: %s\n', x, c'*x, mat2str(r.activas));
fprintf('lip F = %.4f   lip S (b) = %.4f   lip S (c) = %g   lip S (c,b) = %.4f\n', r.lip_F, r.lip_b, r.lip_c, r.lip_cb);
fprintf('Margen de los costes: %.4f\n', r.margen_c);

% Solo cambia la demanda: columna de la inversa que corresponde a esa fila
AD = inv(A(r.activas, :));
fprintf('Movimiento por unidad de demanda: %.4f\n', norm(AD(:, r.activas == 2)));
b35 = b;  b35(2) = -35;
x35 = linprog(c, A, b35, [], [], [], [], op);
fprintf('Demanda 35: plan (%.1f, %.1f), se mueve %.4f, coste %.0f\n', x35, norm(x35 - x), c'*x35);

% Solo cambia el coste de P1
for c1 = [5 4.5 4.01 3.99 3.5]
    y = linprog([c1; 4], A, b, [], [], [], [], op);
    fprintf('Coste de P1 %.2f: plan (%.0f, %.0f), coste %.2f, se mueve %.2f\n', c1, y, [c1 4]*y, norm(y - x));
end

% Costes empatados: hay muchos planes óptimos
e = modulos_solucion([4; 4], A, b, [0; 30]);
fprintf('Costes iguales: lip S (b) = %.4f, lip S (c) = %g, lip S (c,b) = %g\n', e.lip_b, e.lip_c, e.lip_cb);
