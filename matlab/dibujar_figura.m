%% Dibuja la figura del README: figuras/caso-produccion.png

azul = [44 82 127]/255;  naranja = [180 83 31]/255;  gris = [90 104 122]/255;
fig = figure('Visible', 'off', 'Color', 'w', 'Position', [100 100 1150 480]);

% Izquierda: todos los planes posibles
ax = subplot(1, 2, 1);  hold(ax, 'on');
fill([0 30 40 40 20 0], [30 0 0 20 60 60], azul, 'FaceAlpha', .12, 'EdgeColor', azul, 'LineWidth', 1.5);
plot([0 35], [35 0], '--', 'Color', naranja, 'LineWidth', 1.5);
plot(0, 30, 'o', 'MarkerSize', 9, 'MarkerFaceColor', azul, 'MarkerEdgeColor', 'w');
text(1.2, 39, 'Plan más barato: 120 €', 'Color', azul, 'FontWeight', 'bold', 'FontName', 'Segoe UI', 'FontSize', 11);
text(12, 46, 'Planes posibles', 'Color', gris, 'FontName', 'Segoe UI', 'FontSize', 11);
text(20.5, 17, 'Demanda 35', 'Color', naranja, 'FontName', 'Segoe UI', 'FontSize', 11);
title('Todos los planes que cumplen los límites');
axis([-1 45 0 65]);  arreglar(ax, gris);

% Derecha: ampliación alrededor del plan, con la misma escala en los dos ejes
ax = subplot(1, 2, 2);  hold(ax, 'on');
fill([0 10 10 0], [35 25 40 40], azul, 'FaceAlpha', .12, 'EdgeColor', 'none');
plot([0 10], [30 20], '-', 'Color', azul, 'LineWidth', 1.5);
plot([0 10], [35 25], '--', 'Color', naranja, 'LineWidth', 1.5);
quiver(0, 30, 2.5, 2.5, 0, 'Color', naranja, 'LineWidth', 2, 'MaxHeadSize', .5);
plot(0, 30, 'o', 'MarkerSize', 9, 'MarkerFaceColor', azul, 'MarkerEdgeColor', 'w');
plot(2.5, 32.5, 'o', 'MarkerSize', 9, 'MarkerFaceColor', 'w', 'MarkerEdgeColor', naranja, 'LineWidth', 1.8);
text(.1, 27.6, 'Plan actual', 'Color', azul, 'FontWeight', 'bold', 'FontName', 'Segoe UI', 'FontSize', 11);
text(3, 33.1, 'Plan válido más cercano', 'Color', naranja, 'FontWeight', 'bold', 'FontName', 'Segoe UI', 'FontSize', 11);
text(1.7, 30.9, '3,54', 'Color', naranja, 'FontName', 'Segoe UI', 'FontSize', 11);
title('Si la demanda mínima sube de 30 a 35');
axis equal;  axis([-.4 10 27 37]);  arreglar(ax, gris);

exportgraphics(fig, fullfile(fileparts(mfilename('fullpath')), '..', 'figuras', 'caso-produccion.png'), 'Resolution', 180);
close(fig);

function arreglar(ax, gris)
    xlabel(ax, 'Unidades de P1 al día');  ylabel(ax, 'Unidades de P2 al día');
    set(ax, 'FontName', 'Segoe UI', 'FontSize', 11, 'XColor', gris, 'YColor', gris, 'Box', 'off', 'Layer', 'top');
    grid(ax, 'on');  ax.GridAlpha = .08;
    ax.Title.Color = [.13 .18 .25];
end
