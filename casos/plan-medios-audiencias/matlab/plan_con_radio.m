function [x, mu] = plan_con_radio(p, b, x0, radio)
%PLAN_CON_RADIO  Plan más barato a distancia como mucho "radio" de x0, por bisección en mu.
bajo = -6;  alto = 8;                              % log10(mu): a más mu, menos movimiento
for k = 1:60
    medio = (bajo + alto)/2;
    [x, r] = plan_con_penalizacion(p, b, x0, 10^medio);
    if r > radio, bajo = medio; else, alto = medio; end
    if abs(r - radio) < 1e-8, break, end
end
mu = 10^medio;
end
