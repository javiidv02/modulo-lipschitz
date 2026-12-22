%% Figura del caso: reparto propuesto y ajuste ante cada cambio
caso
azul = [44 82 127]/255;  naranja = [180 83 31]/255;  gris = [160 172 188]/255;  tinta = [90 104 122]/255;
f = figure('Visible', 'off', 'Color', 'w', 'Position', [0 0 1240 470]);
t = tiledlayout(f, 1, 2, 'TileSpacing', 'loose', 'Padding', 'compact');

ax = nexttile(t);
h = bar(ax, [p.canal, sum(tabla(r.x), 2)], 0.8, 'EdgeColor', 'none');
h(1).FaceColor = gris;  h(2).FaceColor = azul;
for j = 1:2
    text(ax, h(j).XEndPoints, h(j).YEndPoints, compose('%.0f', h(j).YEndPoints'), 'FontName', 'Segoe UI', ...
        'FontSize', 10, 'Color', tinta, 'HorizontalAlignment', 'center', 'VerticalAlignment', 'bottom');
end
set(ax, 'XTickLabel', p.s.canales);  ylim(ax, [0 1150]);
title(ax, 'Inversión anual por canal (miles de €)');
set(ax, 'XTickLabelRotation', 0);
legend(ax, {'Reparto medio del estudio', 'Propuesta'}, 'Location', 'northwest', 'Box', 'off');

ax2 = nexttile(t);
h = bar(ax2, escenarios(:, [4 6]), 0.8, 'EdgeColor', 'none');
h(1).FaceColor = azul;  h(2).FaceColor = naranja;
for j = 1:2
    text(ax2, h(j).XEndPoints, h(j).YEndPoints, compose('%.0f', h(j).YEndPoints'), 'FontName', 'Segoe UI', ...
        'FontSize', 10, 'Color', tinta, 'HorizontalAlignment', 'center', 'VerticalAlignment', 'bottom');
end
set(ax2, 'XTickLabel', {'Recorte del 5 %', 'Más exterior', 'Tope del T4', 'Todo a la vez'}, 'XTickLabelRotation', 0);  ylim(ax2, [0 155]);
title(ax2, 'Inversión que cambia ante cada imprevisto (miles de €)');
legend(ax2, {'Para seguir siendo válido', 'Para volver a ser el mejor'}, 'Location', 'northwest', 'Box', 'off');

for x = [ax ax2]
    set(x, 'FontName', 'Segoe UI', 'FontSize', 11, 'Box', 'off', 'XColor', tinta, 'YColor', tinta, ...
        'YGrid', 'on', 'GridAlpha', 0.12, 'TickLength', [0 0]);
    x.Title.FontSize = 13;  x.Title.Color = [21 32 51]/255;
end
exportgraphics(f, fullfile('..', 'figuras', 'caso-presupuesto.png'), 'Resolution', 170);
