%% Caso técnico: plan de medios por audiencias (datos simulados). Imprime las cifras del README.
p = datos();  n = numel(p.c);  nom = p.nombres;
filas = @(D) strjoin(nom(D)', ', ');

%% 1. Plan óptimo, restricciones activas y precios sombra
r = optimo(p);  x = r.x;  D = r.activas;  AD = p.A(D, :);
fprintf('1. PLAN ÓPTIMO (millones de impresiones; coste en miles de euros)\n');
for j = 1:n, fprintf('   %-18s CPM %5.1f   x = %8.3f\n', p.canales{j}, p.c(j), x(j)); end
fprintf('   Total %.3f   Coste %.3f   Activas %d de %d, rango %d\n', sum(x), r.coste, numel(D), numel(p.b), rank(AD));
lambda = AD' \ (-p.c);
for k = 1:n, fprintf('   activa %-24s lambda = %8.4f   lambda*w = %8.2f\n', nom{D(k)}, lambda(k), lambda(k)*p.w(D(k))); end
h = p.b - p.A*x;
for i = setdiff(1:15, D), fprintf('   holgura %-23s %8.3f\n', nom{i}, h(i)); end
[tr, fila] = radio_base(p, p.b, D);
fprintf('   La base se mantiene para todo cambio de límites de hasta t = %.4f (primera en ceder: %s)\n', tr, nom{fila});

%% 2. Plan válido más cercano: módulo del conjunto factible
[KF, yF] = modulo_factible(AD, p.w(D));
fprintf('\n2. lip F = %.4f (%.3f M por punto)\n', KF, KF/100);
for k = 1:n, fprintf('   peso y de %-24s %.5f\n', nom{D(k)}, yF(k)); end
[~, d] = mas_cercano(p.A, p.b - 0.01*p.w.*ismember((1:numel(p.b))', D), x);
fprintf('   apretando un 1 %% todas las activas con w>0, el plan válido más cercano está a %.4f\n', d);

%% 3. Nuevo óptimo: módulo de la solución
[KS, s] = modulo_solucion(AD, p.w(D));
fprintf('\n3. lip S = %.4f (%.3f M por punto). Peor combinación de signos:\n', KS, KS/100);
for k = 1:n, if p.w(D(k)) > 0, fprintf('   %-24s %+d\n', nom{D(k)}, s(k)); end, end
db = zeros(size(p.b));  db(D) = 0.01*p.w(D).*s;  v = optimo(p, p.b + db);
fprintf('   con ese cambio del 1 %% el óptimo se mueve %.4f\n', norm(v.x - x));

%% 4. Escenario: camino paramétrico
[tramo, fin] = camino(p, p.delta, 2);
fprintf('\n4. ESCENARIO b + t*delta. Cambios de base:');  fprintf(' %.5f', [tramo(2:end).t0]);
fprintf('   infactible desde t = %.5f\n', fin.t);
for k = 1:numel(tramo)
    q = tramo(k);  Dk = q.D;  w = p.w(Dk);
    fprintf('   tramo %d: t en [%.4f, %.4f]  coste %.2f -> %.2f\n', k, q.t0, q.t1, ...
        p.c'*(q.x0 + q.t0*q.dx), p.c'*(q.x0 + q.t1*q.dx));
    if k > 1, fprintf('      entra %s | sale %s\n', nom{q.entra}, nom{q.sale}); end
    m = margen_costes(p.c, p.A(Dk, :));
    fprintf('      lip S %.4f  lip F %.4f  precio joven %.3f  precio YouTube %.3f  margen CPM %.3f %%\n', ...
        modulo_solucion(p.A(Dk, :), w), modulo_factible(p.A(Dk, :), w), q.lambda(Dk == 1), ...
        sum(q.lambda(Dk == 7)), 100*m.todos);
    fprintf('      x en t0:');  fprintf(' %7.3f', q.x0 + q.t0*q.dx);  fprintf('\n');
    fprintf('      dx/dt  :');  fprintf(' %7.3f', q.dx);  fprintf('\n');
end
fprintf('   en los cambios de base (9 activas):\n');
for k = 2:numel(tramo)
    t = tramo(k).t0;  b = p.b + t*p.delta;  y = tramo(k).x0 + t*tramo(k).dx;
    I = find(abs(p.A*y - b) < 1e-7)';
    a = tramo(k-1).D;  z = tramo(k).D;
    fprintf('      t = %.4f: activas %d; lip S = max(%.4f, %.4f); lip F con las 9 filas %.4f; rango %d\n', t, numel(I), ...
        modulo_solucion(p.A(a, :), p.w(a)), modulo_solucion(p.A(z, :), p.w(z)), modulo_factible(p.A(I, :), p.w(I)), rank(p.A(I, :)));
end
y = fin.y;  b = p.b + fin.t*p.delta;
fprintf('   Farkas: ||A''y|| = %.2g, b(t)''y en t = %.4f: %.2g; pendiente %.4f\n', norm(p.A'*y), fin.t, b'*y, p.delta'*y);
for i = find(y > 1e-9)', fprintf('      y = %8.4f   %-24s b = %8.3f   delta = %6.2f\n', y(i), nom{i}, p.b(i), p.delta(i)); end

fprintf('   b(t)''y = %.2f %+.2f t\n', p.b'*y, p.delta'*y);
fprintf('   cota de impactos 18-34 con topes y cuotas: %.2f %+.2f t\n', (p.b'*y - p.b(1)*y(1))/y(1), ...
    (p.delta'*y - p.delta(1)*y(1))/y(1));

%% 5. Cara en tres dimensiones
for t = [0 1]
    q = cara3d(p, p.b + t*p.delta);
    fprintf('\n5. t = %d: %d vértices, %d caras', t, size(q.V, 1), numel(q.caras));
    fprintf(' (%s)\n', filas(q.filaCara));
end
fprintf('   activas en los cuatro tramos: %s\n', filas(intersect(intersect(tramo(1).D, tramo(2).D), intersect(tramo(3).D, tramo(4).D))));

%% 6. Tres puntos y su plano
s = plano_tres_puntos(p);  b1 = p.b + p.delta;  v = optimo(p, b1);
fprintf('\n6. ESCENARIO t = 1\n   %-18s %9s %9s %9s\n', 'canal', 'actual', 'cercano', 'óptimo');
for j = 1:n, fprintf('   %-18s %9.3f %9.3f %9.3f\n', p.canales{j}, x(j), s.q(j), v.x(j)); end
fprintf('   total %.3f %.3f %.3f\n', sum(x), sum(s.q), sum(v.x));
fprintf('   coste %.2f %.2f %.2f\n', r.coste, p.c'*s.q, v.coste);
fprintf('   distancia al válido más cercano %.4f, al nuevo óptimo %.4f, entre ambos %.4f\n', s.dF, s.dS, norm(s.q - v.x));
fprintf('   máximo de TV lineal permitido por la cuota en el plan cercano: %.2f\n', .30*sum(s.q));
fprintf('   límites que incumple el plan actual: %s\n', filas(find(p.A*x - b1 > 1e-7)'));
fprintf('   activas en el válido más cercano: %s\n', filas(find(abs(p.A*s.q - b1) < 1e-6)'));
fprintf('   activas en el nuevo óptimo: %s\n', filas(v.activas));
fprintf('   coordenadas en el plano:');  fprintf(' (%.3f, %.3f)', s.puntos');  fprintf('\n');
for t = [0 1]
    [P, f] = corte_plano(p.A, p.b + t*p.delta, x, s.E);
    fprintf('   corte de F, t = %d:\n', t);
    for k = 1:size(P, 1), fprintf('      (%7.3f, %7.3f) coste %.1f  arista: %s\n', P(k, :), r.coste + s.c'*P(k, :)', nom{f(k)}); end
end

%% 7. Cambian los CPM
m = margen_costes(p.c, AD);
fprintf('\n7. Margen simultáneo %.4f %% (arista que libera: %s)\n', 100*m.todos, nom{D(m.arista)});
for j = 1:n, fprintf('   %-18s baja %9.2f %%   sube %9.2f %%\n', p.canales{j}, 100*m.baja(j), 100*m.sube(j)); end
for f = [1+m.baja(8)-1e-3, 1+m.sube(8)+1e-3]
    c = p.c;  c(8) = f*c(8);  v = optimo(p, p.b, c);
    fprintf('   prensa a %.3f euros: el óptimo salta %.3f:', c(8), norm(v.x - x));  fprintf(' %.2f', v.x);  fprintf('\n');
end

%% 8. Cambian límites y CPM a la vez
fprintf('\n8. SIMULACIÓN (1500 casos, límites hasta 3 %%, semilla 1)\n');
for cpm = [0 .045 .10 .15 .25]
    [~, razon] = simulacion(p, cpm, 1500, 1);
    fprintf('   CPM +-%4.1f %%: superan lip S*t el %5.2f %%, razón máxima %.3f\n', 100*cpm, 100*mean(razon > 1 + 1e-7), max(razon));
end

%% 9. Cuánto mover: frontera coste-movimiento
fprintf('\n9. DECISIÓN\n');
for radio = [s.dF 11.5 12.3 13 14 s.dS]
    z = plan_con_radio(p, b1, x, max(radio, s.dF + 1e-6));
    fprintf('   r = %6.3f   coste %8.2f   x =', radio, p.c'*z);  fprintf(' %.2f', z);  fprintf('\n');
end

%% 10. Regiones críticas
reg = regiones(p);  D0 = reg(1).D;
fprintf('\n10. REGIONES (cambio en jóvenes, cambio en YouTube): %d\n', numel(reg));
for k = 1:numel(reg)
    q = reg(k);
    fprintf('   %d: lip S %.3f | ya no activas: %s | pasan a activas: %s | centro (%.3f, %.3f) área %.5f\n', k, ...
        modulo_solucion(p.A(q.D, :), p.w(q.D)), filas(setdiff(D0, q.D)), filas(setdiff(q.D, D0)), ...
        mean(q.P, 1), polyarea(q.P(:, 1), q.P(:, 2)));
end
