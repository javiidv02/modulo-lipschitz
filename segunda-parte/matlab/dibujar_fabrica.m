%% Figura del ejemplo de la fábrica: seguir siendo válido no es seguir siendo óptimo
c = [5; 4];
A = [2 1; -1 -1; 1 0; 0 1; -1 0; 0 -1];
b = [100; -30; 40; 60; 0; 0];
op = optimoptions('linprog', 'Display', 'none');
x = linprog(c, A, b, [], [], [], [], op);
b35 = b;  b35(2) = -35;
x35 = linprog(c, A, b35, [], [], [], [], op);
cerca = quadprog(eye(2), -x, A, b35, [], [], [], [], [], optimoptions('quadprog', 'Display', 'none', ...
    'OptimalityTolerance', 1e-12, 'ConstraintTolerance', 1e-12));
salto = linprog([3.99; 4], A, b, [], [], [], [], op);
assert(abs(norm(cerca - x) - 5/sqrt(2)) < 1e-6 && abs(norm(x35 - x) - 5) < 1e-6);
assert(abs(norm(salto - x) - 30*sqrt(2)) < 1e-6);

azul = [44 82 127]/255;  naranja = [180 83 31]/255;  gris = [138 150 168]/255;  tinta = [70 84 102]/255;
coma = @(v, d) strrep(sprintf('%.*f', d, v), '.', ',');
f = figure('Visible', 'off', 'Color', 'w', 'Position', [0 0 1050 500]);
t = tiledlayout(f, 1, 2, 'TileSpacing', 'loose', 'Padding', 'compact');

% Izquierda: la demanda sube de 30 a 35
ax = nexttile(t);  hold(ax, 'on');  axis(ax, 'equal');
fill(ax, [0 6 14 14 0], [30 24 24 40 40], azul, 'FaceAlpha', 0.08, 'EdgeColor', 'none');
fill(ax, [0 11 14 14 0], [35 24 24 40 40], naranja, 'FaceAlpha', 0.12, 'EdgeColor', 'none');
h1 = plot(ax, [0 6], [30 24], 'Color', azul, 'LineWidth', 1.8);
h2 = plot(ax, [0 11], [35 24], '--', 'Color', naranja, 'LineWidth', 1.8);
plot(ax, [x(1) cerca(1)], [x(2) cerca(2)], '-', 'Color', tinta, 'LineWidth', 2.4);
plot(ax, [x(1) x35(1)] - 0.12, [x(2) x35(2)], '-', 'Color', naranja, 'LineWidth', 2.4);
plot(ax, x(1), x(2), 'o', 'MarkerFaceColor', azul, 'MarkerEdgeColor', 'w', 'MarkerSize', 11);
plot(ax, cerca(1), cerca(2), 's', 'MarkerFaceColor', 'w', 'MarkerEdgeColor', tinta, 'MarkerSize', 9, 'LineWidth', 2);
plot(ax, x35(1), x35(2), 'o', 'MarkerFaceColor', naranja, 'MarkerEdgeColor', 'w', 'MarkerSize', 11);
text(ax, 0.6, 29.7, 'plan actual (0, 30)', 'Color', azul, 'FontSize', 11);
text(ax, 3.2, 33.0, {'válido más cercano', ['a ' coma(norm(cerca - x), 2) ' unidades']}, 'FontSize', 11, 'Color', tinta);
text(ax, 0.5, 36.3, {'nuevo óptimo (0, 35)', ['a ' coma(norm(x35 - x), 0) ' unidades']}, 'Color', naranja, 'FontSize', 11);
legend(ax, [h1 h2], {'demanda 30', 'demanda 35'}, 'Location', 'northeast', 'Box', 'off');
xlim(ax, [-0.8 13]);  ylim(ax, [25 40]);
title(ax, 'La demanda sube de 30 a 35');

% Derecha: el coste de P1 baja de 4 euros
ax2 = nexttile(t);  hold(ax2, 'on');  axis(ax2, 'equal');
fill(ax2, [0 30 40 40 20 0], [30 0 0 20 60 60], azul, 'FaceAlpha', 0.10, 'EdgeColor', azul, 'LineWidth', 1.8);
quiver(ax2, 1.5, 28.5, 27, -27, 0, 'Color', naranja, 'LineWidth', 2.4, 'MaxHeadSize', 0.25);
plot(ax2, x(1), x(2), 'o', 'MarkerFaceColor', azul, 'MarkerEdgeColor', 'w', 'MarkerSize', 11);
plot(ax2, salto(1), salto(2), 'o', 'MarkerFaceColor', naranja, 'MarkerEdgeColor', 'w', 'MarkerSize', 11);
text(ax2, 1.5, 34, 'P1 a 4,01 €', 'Color', azul, 'FontSize', 11);
text(ax2, 30, -5, 'P1 a 3,99 €', 'Color', naranja, 'FontSize', 11, 'HorizontalAlignment', 'center');
text(ax2, 17.5, 19, ['salto de ' coma(norm(salto - x), 1)], 'FontSize', 11, 'Color', naranja);
xlim(ax2, [-2 48]);  ylim(ax2, [-9 65]);
title(ax2, 'El coste de P1 baja de 4 €');

for a = [ax ax2]
    set(a, 'FontName', 'Segoe UI', 'FontSize', 11, 'Box', 'off', 'XColor', tinta, 'YColor', tinta, ...
        'XGrid', 'on', 'YGrid', 'on', 'GridAlpha', 0.10, 'TickLength', [0 0], 'Layer', 'top');
    a.Title.FontSize = 13;  a.Title.Color = [21 32 51]/255;
    xlabel(a, 'Unidades de P1');  ylabel(a, 'Unidades de P2');
end
exportgraphics(f, fullfile(fileparts(mfilename('fullpath')), '..', 'figuras', 'fabrica.png'), 'Resolution', 170);
