%% Ejemplo sencillo: una campaña con un alcance mínimo
% Cada día de anuncios llega a 3.000 personas en redes y a 4.000 en vídeo, y
% cuesta 100 € y 200 €. Hay que sumar al menos 60.000 impactos y ya hay
% 3 días de vídeo contratados. Se busca gastar lo mínimo. Datos inventados.
%
% Variables: días de anuncios en redes (x1) y en vídeo (x2).

c  = [100; 200];          % coste por día
A  = [-3 -4];             % alcance: 3*x1 + 4*x2 >= 60 (miles), con el signo cambiado
b  = -60;
lb = [0; 3];              % los 3 días de vídeo contratados no cambian

r = modulo_lipschitz(c, A, b, lb);

fprintf('Plan más barato: %.0f días en redes y %.0f en vídeo\n', r.plan);
fprintf('Coste: %.0f euros\n', r.valor);
fprintf('Módulo de Lipschitz: %.4f\n', r.modulo);

%% ¿Y si se piden 5.000 impactos más?
subida = 5;               % en miles
opciones = optimoptions('quadprog', 'Display', 'none');
cercano = quadprog(eye(2), -r.plan, A, b - subida, [], [], lb, [], [], opciones);
[barato, coste] = linprog(c, A, b - subida, [], [], lb, [], ...
                          optimoptions('linprog', 'Display', 'none'));

fprintf('\nCon %d mil impactos más:\n', subida);
fprintf('  Plan válido más cercano: %.1f y %.1f días, a %.4f\n', cercano, norm(cercano - r.plan));
fprintf('  Lo que anticipa el módulo: %.4f x %d = %.4f\n', r.modulo, subida, r.modulo*subida);
fprintf('  Nuevo plan más barato: %.2f y %.2f días, %.0f euros\n', barato, coste);
