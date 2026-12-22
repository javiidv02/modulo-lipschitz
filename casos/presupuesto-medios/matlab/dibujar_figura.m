%% Figura del caso: curvas de beneficio y conjunto factible, antes y después de un recorte del 10 %
p = cargar_caso(supuestos());
r = mejor_reparto(p, p.total, p.k);  n = mejor_reparto(p, 0.9*p.total, p.k);
azul = [44 82 127]/255;  naranja = [180 83 31]/255;  gris = [138 150 168]/255;  tinta = [70 84 102]/255;
f = figure('Visible', 'off', 'Color', 'w', 'Position', [0 0 1240 560]);
t = tiledlayout(f, 1, 2, 'TileSpacing', 'loose', 'Padding', 'compact');

% Izquierda: lo que puede dar cada canal. Zona válida: bajo la curva y dentro de la banda
ax = nexttile(t);  hold(ax, 'on');
for i = 1:5
    curva = @(x) p.k(i)*log(1 + x/p.S(i));
    x = linspace(0, min(1.45*p.canal(i), 1150), 200);  plot(ax, x, curva(x), ':', 'Color', gris, 'LineWidth', 1.2);
    x = linspace(p.minimo(i), p.maximo(i), 100);
    fill(ax, [x fliplr(x)], [curva(x) zeros(1, 100)], azul, 'FaceAlpha', 0.13, 'EdgeColor', 'none');
    plot(ax, x, curva(x), 'Color', azul, 'LineWidth', 2.2);
    if any(i == [1 4]), lado = 'right';  dx = -14;  dy = 45; else, lado = 'left';  dx = 14;  dy = -20; end
    text(ax, p.maximo(i) + dx, curva(p.maximo(i)) + dy, p.s.canales{i}, 'FontName', 'Segoe UI', 'FontSize', 10.5, ...
        'Color', tinta, 'HorizontalAlignment', lado);
end
h1 = plot(ax, r.x, r.z, 'o', 'MarkerFaceColor', azul, 'MarkerEdgeColor', 'w', 'MarkerSize', 9);
h2 = plot(ax, n.x, n.z, 'o', 'MarkerFaceColor', 'w', 'MarkerEdgeColor', naranja, 'MarkerSize', 7, 'LineWidth', 2);
legend(ax, [h1 h2], {'Mejor reparto', 'Con un recorte del 10 %'}, 'Location', 'northwest', 'Box', 'off');
xlim(ax, [0 1290]);  ylim(ax, [0 2150]);
title(ax, 'Beneficio que genera cada canal');
xlabel(ax, 'Inversión anual (miles de €)');  ylabel(ax, 'Beneficio (miles de €)');

% Derecha: corte del conjunto factible, con los otros tres canales en su límite
ax2 = nexttile(t);  hold(ax2, 'on');
resto = sum(r.x([2 3 5]));
zona = @(B) polyshape([p.minimo(1) p.maximo(1) p.maximo(1) p.minimo(1)], [p.minimo(4) p.minimo(4) p.maximo(4) p.maximo(4)]) ...
    .intersect(polyshape([0 B-resto 0], [0 0 B-resto]));
plot(ax2, zona(p.total), 'FaceColor', azul, 'FaceAlpha', 0.10, 'EdgeColor', azul, 'LineWidth', 1.6);
plot(ax2, zona(0.9*p.total), 'FaceColor', naranja, 'FaceAlpha', 0.10, 'EdgeColor', naranja, 'LineWidth', 1.6);
x = linspace(520, 1130, 200);
for c = {r, azul; n, naranja}'
    C = c{1}.z(1) + c{1}.z(4);
    plot(ax2, x, p.S(4)*(exp((C - p.k(1)*log(1 + x/p.S(1)))/p.k(4)) - 1), '--', 'Color', c{2}, 'LineWidth', 1.3);
end
quiver(ax2, r.x(1), r.x(4), n.x(1)-r.x(1), n.x(4)-r.x(4), 0, 'Color', tinta, 'LineWidth', 1.5, 'MaxHeadSize', 0.4);
plot(ax2, r.x(1), r.x(4), 'o', 'MarkerFaceColor', azul, 'MarkerEdgeColor', 'w', 'MarkerSize', 10);
plot(ax2, n.x(1), n.x(4), 'o', 'MarkerFaceColor', 'w', 'MarkerEdgeColor', naranja, 'MarkerSize', 8, 'LineWidth', 2);
xlim(ax2, [520 1130]);  ylim(ax2, [270 640]);
title(ax2, 'Conjunto factible: televisión y buscadores');
xlabel(ax2, 'Televisión (miles de €)');  ylabel(ax2, 'Buscadores (miles de €)');

for a = [ax ax2]
    set(a, 'FontName', 'Segoe UI', 'FontSize', 11, 'Box', 'off', 'XColor', tinta, 'YColor', tinta, ...
        'XGrid', 'on', 'YGrid', 'on', 'GridAlpha', 0.10, 'TickLength', [0 0]);
    a.Title.FontSize = 13;  a.Title.Color = [21 32 51]/255;
end
exportgraphics(f, fullfile('..', 'figuras', 'caso-presupuesto.png'), 'Resolution', 170);
