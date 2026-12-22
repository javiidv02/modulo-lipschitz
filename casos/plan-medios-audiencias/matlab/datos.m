function p = datos()
%DATOS  Datos simulados de la campaña. Ninguna cifra procede de una empresa ni de una fuente.
%   x(j): millones de impresiones en el canal j. Problema: min c'x  sujeto a  A*x <= b.
%   El coste c(j) es el CPM en euros, es decir, miles de euros por millón de impresiones.

p.canales = {'TV lineal', 'TV conectada', 'YouTube', 'Redes sociales', ...
             'Audio digital', 'Exterior digital', 'Display', 'Prensa digital'};
p.c = [7.5; 24; 9.5; 6.5; 13; 10; 3.2; 8.5];

% Aportación de un millón de impresiones de cada canal
p.joven  = [.10 .28 .36 .48 .38 .30 .24 .14];   % millones de impactos en 18-34 años
p.adulto = [.32 .42 .38 .36 .40 .42 .40 .38];   % millones de impactos en 35-54 años
p.senior = 1 - p.joven - p.adulto;              % millones de impactos en 55 años o más
p.video  = [.85 .95 .45 .12 0 0 0 0];           % millones de vídeos vistos completos
p.clics  = [0 0 .8 6 .3 0 1.2 2.5];             % miles de clics

I = eye(8);  uno = ones(1, 8);
filas = {
    'Impactos 18-34',      -p.joven,                 -35
    'Impactos 35-54',      -p.adulto,                -47
    'Impactos 55+',        -p.senior,                -40
    'Vídeos completos',    -p.video,                 -50
    'Clics',               -p.clics,                -170
    'Tope TV conectada',   I(2,:),                    10
    'Tope YouTube',        I(3,:),                    20
    'Tope redes',          I(4,:),                    26
    'Tope audio',          I(5,:),                    13
    'Tope exterior',       I(6,:),                    11
    'Tope prensa',         I(8,:),                    12
    'Contrato TV',         -I(1,:),                  -16
    'Cuota display 15 %',  I(7,:) - .15*uno,           0
    'Cuota redes+YT 40 %', I(3,:) + I(4,:) - .40*uno,  0
    'Cuota TV 30 %',       I(1,:) - .30*uno,           0 };
nombres = filas(:, 1);
A = vertcat(filas{:, 2});  b = vertcat(filas{:, 3});
p.A = [A; -I];
p.b = [b; zeros(8, 1)];
p.nombres = [nombres; strcat({'No negativo: '}, p.canales')];

% Pesos de las perturbaciones: cada límite cambia como mucho t*w(i).
% Los 12 límites que son datos usan w = |b|. Las tres cuotas y x >= 0 son reglas fijas: w = 0.
p.w = abs(p.b);

% Escenario en t = 1: el objetivo 18-34 sube un 12 % y el inventario de YouTube cae un 20 %
p.delta = zeros(numel(p.b), 1);
p.delta(1) = -0.12*35;
p.delta(7) = -0.20*20;
end
