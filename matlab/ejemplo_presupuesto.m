%% Ejemplo sencillo: repartir un presupuesto entre dos canales
% Hay 10.000 € para anuncios en buscadores y en redes sociales. Cada 1.000 €
% traen 40 contactos en buscadores y 30 en redes, y a redes van al menos
% 3.000 €. Se busca el mayor número de contactos. Datos inventados.
%
% Variables: miles de euros en buscadores (x1) y en redes (x2).

c  = [-40; -30];          % contactos por cada 1.000 €, en negativo para maximizar
A  = [ 1  1               % presupuesto:     x1 + x2 <= 10
       0 -1];             % mínimo en redes: x2 >= 3, con el signo cambiado
b  = [10; -3];
lb = [0; 0];              % no hay gasto negativo

r = modulo_lipschitz(c, A, b, lb);

fprintf('Mejor reparto: %.0f mil euros en buscadores y %.0f mil en redes\n', r.plan);
fprintf('Contactos: %.0f\n', -r.valor);
fprintf('Módulo de Lipschitz: %.4f\n', r.modulo);

%% ¿Y si cambian los límites en 1.000 €?
casos = {'Baja el presupuesto',               [-1;  0]
         'Sube el mínimo en redes',           [ 0; -1]
         'Las dos cosas a la vez',            [-1; -1]};
opciones = optimoptions('quadprog', 'Display', 'none');
for k = 1:size(casos, 1)
    cercano = quadprog(eye(2), -r.plan, A, b + casos{k, 2}, [], [], lb, [], [], opciones);
    fprintf('%-26s reparto válido más cercano (%.1f, %.1f), a %.4f\n', ...
            [casos{k, 1} ':'], cercano, norm(cercano - r.plan));
end
