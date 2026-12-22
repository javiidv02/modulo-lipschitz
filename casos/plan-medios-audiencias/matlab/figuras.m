%% Genera las seis figuras del caso en ../figuras (PNG)
p = datos();  r = optimo(p);  x = r.x;  b1 = p.b + p.delta;
s = plano_tres_puntos(p);  [tramo, fin] = camino(p, p.delta, 2);
salida = fullfile(fileparts(mfilename('fullpath')), '..', 'figuras');
azul = [44 82 127]/255;  naranja = [180 83 31]/255;  gris = [138 150 168]/255;
tinta = [70 84 102]/255;  verde = [46 125 92]/255;  morado = [112 78 150]/255;
set(groot, 'defaultAxesFontName', 'Segoe UI', 'defaultTextFontName', 'Segoe UI', ...
    'defaultAxesFontSize', 11, 'defaultAxesXColor', tinta, 'defaultAxesYColor', tinta, ...
    'defaultAxesZColor', tinta, 'defaultTextColor', tinta);
nueva = @(w, h) figure('Visible', 'off', 'Color', 'w', 'Position', [0 0 w h]);
guardar = @(f, n) exportgraphics(f, fullfile(salida, n), 'Resolution', 170);

%% 1. Cara del conjunto factible en tres dimensiones, antes y después
f = nueva(1100, 540);
tl = tiledlayout(f, 1, 2, 'TileSpacing', 'compact', 'Padding', 'compact');
antes = cara3d(p, p.b);  despues = cara3d(p, b1);
ruta = [tramo(1).x0, ...
        cell2mat(arrayfun(@(q) q.x0 + q.t0*q.dx, tramo(2:end), 'UniformOutput', false))];
ruta = [ruta(:, [tramo.t0] < 1), optimo(p, b1).x];
ruta = ruta([2 5 8], :);
titulos = {'Antes (t = 0): 14 vértices', 'Después (t = 1): tetraedro'};
colores = {azul, naranja};  caras = {antes, despues};
for k = 1:2
    ax = nexttile(tl);  hold(ax, 'on');  q = caras{k};
    for i = 1:numel(q.caras)
        V = q.V(q.caras{i}, :);
        patch(ax, V(:,1), V(:,2), V(:,3), colores{k}, 'FaceAlpha', 0.11, 'EdgeColor', colores{k}, 'LineWidth', 1.3);
    end
    scatter3(ax, q.V(:,1), q.V(:,2), q.V(:,3), 16, colores{k}, 'filled');
    if k == 1
        h = x([2 5 8]);
        plot3(ax, h(1), h(2), h(3), 'o', 'MarkerFaceColor', azul, 'MarkerEdgeColor', 'w', 'MarkerSize', 11);
        text(ax, 0.02, 0.93, {'plan actual (punto grueso)', 'coste 1.035 mil €'}, 'Units', 'normalized', ...
            'FontSize', 11.5, 'Color', azul, 'FontWeight', 'bold');
    else
        for i = 1:numel(antes.caras)
            V = antes.V(antes.caras{i}([1:end 1]), :);
            plot3(ax, V(:,1), V(:,2), V(:,3), ':', 'Color', gris, 'LineWidth', 0.9);
        end
        plot3(ax, ruta(1,:), ruta(2,:), ruta(3,:), '-', 'Color', tinta, 'LineWidth', 2.2);
        plot3(ax, ruta(1,2:end-1), ruta(2,2:end-1), ruta(3,2:end-1), 's', 'MarkerFaceColor', 'w', 'MarkerEdgeColor', tinta, 'MarkerSize', 7);
        plot3(ax, ruta(1,1), ruta(2,1), ruta(3,1), 'o', 'MarkerFaceColor', azul, 'MarkerEdgeColor', 'w', 'MarkerSize', 11);
        plot3(ax, ruta(1,end), ruta(2,end), ruta(3,end), 'o', 'MarkerFaceColor', naranja, 'MarkerEdgeColor', 'w', 'MarkerSize', 11);
        text(ax, ruta(1,1)+0.3, ruta(2,1)-0.3, ruta(3,1)+1.1, 'plan actual', 'FontSize', 11, 'Color', azul, 'FontWeight', 'bold');
        text(ax, ruta(1,end), ruta(2,end), ruta(3,end)+4.4, 'nuevo óptimo: 1.211 mil €', 'FontSize', 11.5, ...
            'Color', naranja, 'FontWeight', 'bold', 'HorizontalAlignment', 'center');
    end
    view(ax, -52, 20);  grid(ax, 'on');  set(ax, 'GridAlpha', 0.10, 'TickLength', [0 0]);
    xlim(ax, [0 10]);  ylim(ax, [0 13]);  zlim(ax, [0 15]);
    xlabel(ax, 'TV conectada (M)');  ylabel(ax, 'Audio (M)');  zlabel(ax, 'Prensa (M)');
    title(ax, titulos{k}, 'FontSize', 13);
end
guardar(f, '1-politopo.png');

%% 2. El plano de los tres puntos, a escala real
f = nueva(980, 760);  ax = axes(f);  hold(ax, 'on');  axis(ax, 'equal');
xl = [-4.2 17.2];  yl = [-7.2 11.2];
[P0, ~] = corte_plano(p.A, p.b, x, s.E);  [P1, ~] = corte_plano(p.A, b1, x, s.E);
patch(ax, P0(:,1), P0(:,2), azul, 'FaceAlpha', 0.10, 'EdgeColor', azul, 'LineWidth', 1.8);
patch(ax, P1(:,1), P1(:,2), naranja, 'FaceAlpha', 0.20, 'EdgeColor', naranja, 'LineWidth', 2.2);
% Rectas de coste constante: s.c'*z = coste - coste actual
tang = [-s.c(2); s.c(1)]/norm(s.c);  if tang(2) < 0, tang = -tang; end
niveles = [r.coste, p.c'*optimo(p, b1).x, p.c'*s.q];
rotulos = {'coste 1.035', 'coste 1.211', 'coste 1.265'};
alturas = [-6 6.6; -3.6 8.4; -6.5 3];             % altura inicial y final de cada recta dibujada
for k = 1:3
    z0 = s.c*(niveles(k) - r.coste)/(s.c'*s.c);
    L = z0 + tang*((alturas(k, :) - z0(2))/tang(2));
    plot(ax, L(1,:), L(2,:), '--', 'Color', gris, 'LineWidth', 1.1);
    text(ax, L(1,1), L(2,1) - 0.35, rotulos{k}, 'FontSize', 10.5, 'Color', gris*0.8, 'HorizontalAlignment', 'center');
end
% Límites originales que cambian (pasan por el plan actual)
for i = [1 7]
    g = p.A(i, :)*s.E;  d = [-g(2); g(1)]/norm(g);  if d(2) < 0, d = -d; end
    L = d*[-4 9.6];  plot(ax, L(1,:), L(2,:), ':', 'Color', azul, 'LineWidth', 1.5);
end
text(ax, -0.55, 4.6, {'límites de antes:', 'jóvenes 35 M y', 'YouTube 20 M'}, 'FontSize', 10.5, 'Color', azul, 'HorizontalAlignment', 'right');
% Distancias
q = s.puntos(2, :);  n = s.puntos(3, :);
plot(ax, [0 q(1)], [0 q(2)], '-', 'Color', tinta, 'LineWidth', 2.4);
plot(ax, [0 n(1)], [0 n(2)], '-', 'Color', naranja*0.75, 'LineWidth', 2.4);
text(ax, q(1)*0.45, -0.55, sprintf('al válido más cercano: %s', coma(s.dF, 2)), 'FontSize', 11.5, ...
    'HorizontalAlignment', 'center', 'FontWeight', 'bold');
ang = atan2d(n(2), n(1));
text(ax, n(1)*0.5 - 0.3, n(2)*0.5 + 0.45, sprintf('al nuevo óptimo: %s', coma(s.dS, 2)), 'FontSize', 11.5, ...
    'HorizontalAlignment', 'center', 'FontWeight', 'bold', 'Rotation', ang, 'Color', naranja*0.75);
plot(ax, 0, 0, 'o', 'MarkerFaceColor', azul, 'MarkerEdgeColor', 'w', 'MarkerSize', 12);
plot(ax, q(1), q(2), 's', 'MarkerFaceColor', 'w', 'MarkerEdgeColor', tinta, 'MarkerSize', 10, 'LineWidth', 2);
plot(ax, n(1), n(2), 'o', 'MarkerFaceColor', naranja, 'MarkerEdgeColor', 'w', 'MarkerSize', 12);
text(ax, -0.4, -0.35, 'plan actual', 'FontSize', 11.5, 'HorizontalAlignment', 'right', 'Color', azul, 'FontWeight', 'bold');
text(ax, q(1)+0.3, q(2)-0.45, 'válido más cercano', 'FontSize', 11.5);
text(ax, n(1), n(2)+0.75, 'nuevo óptimo', 'FontSize', 11.5, 'HorizontalAlignment', 'center', 'Color', naranja);
% Nombre de la restricción en cada lado de los polígonos
rot = @(i, j, t, dx, dy, c, a) text(ax, (i(1)+j(1))/2 + dx, (i(2)+j(2))/2 + dy, t, 'FontSize', 10.5, ...
    'Color', c, 'HorizontalAlignment', a);
rot(P0(1,:), P0(2,:), 'impactos 35-54', 0.3, -0.5, azul, 'left');
text(ax, 4.4, -4.6, 'tope TV conectada', 'FontSize', 10.5, 'Color', azul);
rot(P0(3,:), P0(4,:), 'tope audio', 0.25, 0, azul, 'left');
rot(P0(4,:), P0(1,:), 'cuota TV 30 %', -0.55, 1.25, azul, 'right');
text(ax, 6.2, 8.9, {'F(b'') queda limitado por:', 'jóvenes 39,2 M y YouTube 16 M (misma recta),', ...
    'tope TV conectada y tope audio'}, 'FontSize', 10.5, 'Color', naranja, 'HorizontalAlignment', 'center');
plot(ax, [7.8 11.45], [8.0 3.7], '-', 'Color', naranja, 'LineWidth', 0.7);
text(ax, 4.0, -1.8, 'F(b): planes válidos antes', 'FontSize', 11.5, 'Color', azul, 'HorizontalAlignment', 'center');
xlim(ax, xl);  ylim(ax, yl);  box(ax, 'off');  set(ax, 'TickLength', [0 0], 'XGrid', 'on', 'YGrid', 'on', 'GridAlpha', 0.08);
xlabel(ax, 'Dirección hacia el válido más cercano (M impresiones)');  ylabel(ax, 'Dirección perpendicular (M impresiones)');
title(ax, 'Plano que contiene los tres planes: distancias a escala real', 'FontSize', 13);
guardar(f, '2-distancias.png');

%% 3. Recorrido del óptimo al avanzar el escenario
f = nueva(1000, 720);
tl = tiledlayout(f, 2, 1, 'TileSpacing', 'compact', 'Padding', 'compact');
cortes = [tramo.t0 fin.t];  T = 1.68;
ax1 = nexttile(tl);  hold(ax1, 'on');  ax2 = nexttile(tl);  hold(ax2, 'on');
for ax = [ax1 ax2]
    patch(ax, [fin.t T T fin.t], [0 0 100 100], gris, 'FaceAlpha', 0.14, 'EdgeColor', 'none');
    for t = cortes(2:end), plot(ax, [t t], [0 100], ':', 'Color', gris, 'LineWidth', 1.1); end
    xlim(ax, [0 T]);  set(ax, 'TickLength', [0 0], 'YGrid', 'on', 'GridAlpha', 0.08, 'Layer', 'top', ...
        'XTick', 0:0.2:1.4);
end
canal = [1 7 3 5 8 2];  col = [azul; gris*0.85; naranja; verde; morado; [20 20 30]/255];
alto = [47.2 23.6 16.0 13.6 10.9 8.3];
for i = 1:numel(canal)
    j = canal(i);  tt = [];  v = [];
    for k = 1:numel(tramo)
        tt = [tt tramo(k).t0 tramo(k).t1];  v = [v tramo(k).x0(j)+tramo(k).dx(j)*[tramo(k).t0 tramo(k).t1]]; %#ok<AGROW>
    end
    plot(ax1, tt, v, 'Color', col(i,:), 'LineWidth', 2.2);
    text(ax1, fin.t + 0.015, alto(i), p.canales{j}, 'FontSize', 10.5, 'Color', col(i,:), 'FontWeight', 'bold');
end
comas(ax1);  comas(ax2);
ylim(ax1, [-1 52]);  ylabel(ax1, 'M de impresiones');
title(ax1, 'Impresiones por canal (redes y exterior no se mueven)', 'FontSize', 13);
medio = (cortes(1:end-1) + cortes(2:end))/2;
for k = 1:4, text(ax1, medio(k), 30.5 + 0*k, sprintf('tramo %d', k), 'HorizontalAlignment', 'center', 'FontSize', 10.5); end
for k = 1:numel(tramo)
    y = tramo(k).lambda(tramo(k).D == 1);
    plot(ax2, [tramo(k).t0 tramo(k).t1], [y y], 'Color', naranja, 'LineWidth', 3);
    text(ax2, medio(k), y + 6, [coma(y, 1) ' mil €'], 'HorizontalAlignment', 'center', 'FontSize', 11, 'FontWeight', 'bold');
end
text(ax2, (fin.t + T)/2, 45, {'sin plan', 'factible'}, 'HorizontalAlignment', 'center', 'FontSize', 11);
ylim(ax2, [0 90]);  ylabel(ax2, 'miles de € por millón');
title(ax2, 'Coste de un millón más de impactos 18-34', 'FontSize', 13);
xlabel(ax2, 't   (t = 1: objetivo 18-34 un 12 % mayor e inventario de YouTube un 20 % menor)');
guardar(f, '3-recorrido.png');

%% 4. Regiones críticas
[reg, ~, caja] = regiones(p);
f = nueva(1100, 620);  ax = axes(f, 'Position', [0.07 0.10 0.56 0.83]);  hold(ax, 'on');
paleta = [197 214 236; 180 222 205; 248 214 180; 221 207 236; 245 233 170; 240 190 200; 196 196 222; 201 226 160]/255;
patch(ax, 100*caja(1,[1 2 2 1]), 100*caja(2,[1 1 2 2]), [215 219 226]/255, 'EdgeColor', 'none');
h = gobjects(numel(reg), 1);  textos = cell(numel(reg), 1);
cortos = {'Base del plan actual', ...
    'Entran audio = 0 y tope prensa; salen 18-34 y tope exterior', ...
    'Entra audio = 0; sale tope exterior', ...
    'Entra prensa = 0; sale impactos 35-54', ...
    'Entra tope audio; sale impactos 35-54', ...
    'Entran tope audio y TV conectada = 0; salen 35-54 y cuota TV', ...
    'Entran topes audio y prensa y TV conectada = 0; salen 35-54, vídeos y cuota TV', ...
    'Entran topes audio y prensa; salen 35-54 y vídeos'};
for k = 1:numel(reg)
    h(k) = patch(ax, 100*reg(k).P(:,1), 100*reg(k).P(:,2), paleta(k,:), 'EdgeColor', 'w', 'LineWidth', 1.6);
    K = modulo_solucion(p.A(reg(k).D, :), p.w(reg(k).D))/100;
    textos{k} = sprintf('%d. %s (lip%cS%c%s)', k, cortos{k}, 160, 160, coma(K, 2));
end
% números: dentro de la región, o con una línea si es pequeña
fuera = containers.Map({6, 7}, {[10.3 8.3], [16.6 8.3]});
for k = 1:numel(reg)
    [cx, cy] = centroid(polyshape(100*reg(k).P));
    if isKey(fuera, k)
        z = fuera(k);  plot(ax, [cx z(1)], [cy z(2)], '-', 'Color', tinta, 'LineWidth', 0.8);
        plot(ax, cx, cy, '.', 'Color', tinta, 'MarkerSize', 10);
    else
        z = [cx cy];
    end
    if k == 2, z = [-4.4 7]; end
    text(ax, z(1), z(2), sprintf('%d', k), 'FontSize', 13, 'FontWeight', 'bold', 'HorizontalAlignment', 'center', ...
        'BackgroundColor', 'w', 'Margin', 2);
end
ex = 12;  ey = -20;                    % escenario en t = 1, en porcentaje
plot(ax, ex*[1 fin.t], ey*[1 fin.t], '--', 'Color', tinta, 'LineWidth', 1.8);
quiver(ax, 0, 0, ex, ey, 0, 'Color', tinta, 'LineWidth', 2.4, 'MaxHeadSize', 0.12);
for k = 2:numel(tramo)
    plot(ax, ex*tramo(k).t0, ey*tramo(k).t0, 'o', 'MarkerFaceColor', 'w', 'MarkerEdgeColor', tinta, 'MarkerSize', 8, 'LineWidth', 1.8);
    text(ax, ex*tramo(k).t0 - 0.35, ey*tramo(k).t0 - 1.1, ['t = ' coma(tramo(k).t0, 2)], 'FontSize', 10.5, 'HorizontalAlignment', 'right');
end
plot(ax, 0, 0, 'o', 'MarkerFaceColor', azul, 'MarkerEdgeColor', 'w', 'MarkerSize', 11);
plot(ax, ex, ey, 'o', 'MarkerFaceColor', naranja, 'MarkerEdgeColor', 'w', 'MarkerSize', 11);
text(ax, ex + 0.5, ey + 0.4, 't = 1', 'FontSize', 11, 'FontWeight', 'bold');
text(ax, ex*fin.t + 0.4, ey*fin.t - 0.6, ['t = ' coma(fin.t, 2)], 'FontSize', 10.5);
text(ax, 21, -34, {'sin plan', 'factible'}, 'FontSize', 12, 'HorizontalAlignment', 'center');
xlim(ax, 100*caja(1,:));  ylim(ax, 100*caja(2,:));
set(ax, 'TickLength', [0 0], 'Layer', 'top', 'Box', 'off');
xlabel(ax, 'Cambio en el objetivo de impactos 18-34 (%)');  ylabel(ax, 'Cambio en el inventario de YouTube (%)');
title(ax, 'Regiones críticas: dentro de cada una no cambia la base', 'FontSize', 13);
annotation(f, 'textbox', [0.645 0.905 0.35 0.075], 'String', {'Cambios en las activas del plan actual', '(lip S en millones por punto)'}, ...
    'EdgeColor', 'none', 'FontName', 'Segoe UI', 'FontSize', 10.5, 'FontWeight', 'bold', 'Color', tinta);
for k = 1:numel(reg)
    y = 0.84 - 0.085*(k-1);
    annotation(f, 'rectangle', [0.652 y+0.012 0.017 0.030], 'FaceColor', paleta(k,:), 'Color', paleta(k,:));
    palabras = textos{k};  corte = find(palabras == ' ' & (1:numel(palabras)) <= 50, 1, 'last');
    if numel(palabras) > 50, palabras = {palabras(1:corte-1), ['    ' palabras(corte+1:end)]}; end
    annotation(f, 'textbox', [0.672 y-0.022 0.325 0.085], 'String', palabras, 'EdgeColor', 'none', ...
        'FontName', 'Segoe UI', 'FontSize', 10.5, 'Color', tinta, 'VerticalAlignment', 'middle', 'Interpreter', 'none');
end
guardar(f, '4-regiones.png');

%% 5. Cambian los precios: salto del plan y simulación conjunta
m = margen_costes(p.c, p.A(r.activas, :));
f = nueva(1120, 500);
tl = tiledlayout(f, 1, 2, 'TileSpacing', 'loose', 'Padding', 'compact');
ax = nexttile(tl);  hold(ax, 'on');
precio = linspace(6, 14, 321);  X = zeros(8, numel(precio));
for i = 1:numel(precio), c = p.c;  c(8) = precio(i);  X(:, i) = optimo(p, p.b, c).x; end
salto = find(max(abs(diff(X, 1, 2))) > 0.5);
canal = [1 7 8 2 5];  col = [azul; gris*0.85; morado; [20 20 30]/255; verde];
nombre = {'TV lineal', 'Display', 'Prensa', 'TV conectada', 'Audio'};
alto = [39.0 21.0 -1.0 7.2 9.4];
ini = [1 salto+1];  fn = [salto numel(precio)];
for i = 1:numel(canal)
    for k = 1:numel(ini)
        plot(ax, precio(ini(k):fn(k)), X(canal(i), ini(k):fn(k)), 'Color', col(i,:), 'LineWidth', 2.4);
    end
    if i == 3, yy = X(8, end) + 1.6; else, yy = X(canal(i), end) + 0; end
    text(ax, 14.15, yy, nombre{i}, 'FontSize', 10.5, 'Color', col(i,:), 'FontWeight', 'bold');
end
limites = 8.5*(1 + [m.baja(8) m.sube(8)]);
for v = limites, plot(ax, [v v], [-2 48], ':', 'Color', tinta); end
plot(ax, [8.5 8.5], [-2 48], '-', 'Color', gris);
text(ax, limites(1)-0.1, 46, coma(limites(1), 2), 'HorizontalAlignment', 'right', 'FontSize', 10.5);
text(ax, limites(2)+0.1, 46, coma(limites(2), 2), 'FontSize', 10.5);
text(ax, 8.62, 46, 'actual 8,50', 'FontSize', 10.5);
xlim(ax, [6 16.4]);  ylim(ax, [-2 49]);  set(ax, 'XTick', 6:2:14, 'TickLength', [0 0], 'YGrid', 'on', 'GridAlpha', 0.08);
xlabel(ax, 'CPM de prensa digital (€)');  ylabel(ax, 'M de impresiones');
title(ax, 'Solo cambia un precio: quieto o salta', 'FontSize', 13);
ax = nexttile(tl);  hold(ax, 'on');
K = modulo_solucion(p.A(r.activas, :), p.w(r.activas));
[t2, z2] = simulacion(p, 0.15, 1500, 1);  [t1, z1] = simulacion(p, 0.045, 1500, 1);
h2 = plot(ax, 100*t2, z2.*t2*K, '.', 'Color', naranja, 'MarkerSize', 8);
h1 = plot(ax, 100*t1, z1.*t1*K, '.', 'Color', azul, 'MarkerSize', 8);
h3 = plot(ax, [0 3], [0 0.03*K], 'k-', 'LineWidth', 1.8);
xlim(ax, [0 3]);  ylim(ax, [0 22]);  set(ax, 'TickLength', [0 0], 'YGrid', 'on', 'GridAlpha', 0.08);
legend(ax, [h3 h1 h2], {'cota lip S \cdot t', 'CPM \pm4,5 %', 'CPM \pm15 %'}, 'Location', 'northwest', 'Box', 'off');
comas(ax);
xlabel(ax, 'Tamaño del cambio de límites t (%)');  ylabel(ax, 'Movimiento del óptimo (M)');
title(ax, 'Cambian límites y precios a la vez', 'FontSize', 13);
guardar(f, '5-precios.png');

%% 6. Frontera coste-movimiento
radios = linspace(s.dF, s.dS, 60);  coste = zeros(size(radios));
radios(1) = s.dF + 1e-6;
for i = 1:numel(radios), coste(i) = p.c'*plan_con_radio(p, b1, x, radios(i)); end
f = nueva(900, 500);  ax = axes(f);  hold(ax, 'on');
fill(ax, [radios s.dS+0.6 s.dS+0.6 radios(1)], [coste coste(end) 1285 1285], naranja, 'FaceAlpha', 0.07, 'EdgeColor', 'none');
plot(ax, radios, coste, 'Color', naranja, 'LineWidth', 2.6);
plot(ax, s.dF, p.c'*s.q, 's', 'MarkerFaceColor', 'w', 'MarkerEdgeColor', tinta, 'MarkerSize', 10, 'LineWidth', 2);
plot(ax, s.dS, coste(end), 'o', 'MarkerFaceColor', naranja, 'MarkerEdgeColor', 'w', 'MarkerSize', 11);
ej = p.c'*plan_con_radio(p, b1, x, 12.3);
plot(ax, [12.3 12.3], [1195 ej], ':', 'Color', tinta);  plot(ax, [10.6 12.3], [ej ej], ':', 'Color', tinta);
plot(ax, 12.3, ej, 'o', 'MarkerFaceColor', azul, 'MarkerEdgeColor', 'w', 'MarkerSize', 11);
text(ax, s.dF + 0.12, p.c'*s.q + 1.5, {'válido más cercano', ['mueve ' coma(s.dF, 2) ' M, coste ' miles(p.c'*s.q)]}, 'FontSize', 11, 'VerticalAlignment', 'middle');
text(ax, 12.45, ej + 6, {'ejemplo', ['mueve 12,30 M, coste ' miles(ej)]}, 'FontSize', 11, 'Color', azul);
text(ax, s.dS, coste(end) - 7, {'nuevo óptimo', ['mueve ' coma(s.dS, 2) ' M, coste ' miles(coste(end))]}, 'FontSize', 11, 'HorizontalAlignment', 'right', 'Color', naranja);
text(ax, 13.6, 1262, {'planes válidos', 'que no convienen'}, 'FontSize', 10.5, 'HorizontalAlignment', 'center', 'Color', gris*0.8);
xlim(ax, [10.6 15.2]);  ylim(ax, [1195 1285]);
set(ax, 'TickLength', [0 0], 'XGrid', 'on', 'YGrid', 'on', 'GridAlpha', 0.08);
ax.YAxis.TickLabelFormat = '%.0f';  ax.YAxis.Exponent = 0;
comas(ax);
xlabel(ax, 'Cuánto se mueve el plan respecto al contratado (M impresiones)');  ylabel(ax, 'Coste (miles de €)');
title(ax, 'Coste mínimo para cada tamaño de la modificación', 'FontSize', 13);
guardar(f, '6-frontera.png');
disp('Figuras guardadas.');

function t = coma(v, d)
    t = strrep(sprintf('%.*f', d, v), '.', ',');
end
function comas(ax)
    % Coma decimal en las marcas del eje horizontal
    v = get(ax, 'XTick');
    set(ax, 'XTick', v, 'XTickLabel', arrayfun(@(a) strrep(sprintf('%g', a), '.', ','), v, 'UniformOutput', false));
end
function t = miles(v)
    n = round(v);  t = sprintf('%d.%03d', floor(n/1000), mod(n, 1000));
end
