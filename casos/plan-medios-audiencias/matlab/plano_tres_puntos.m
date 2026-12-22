function s = plano_tres_puntos(p)
%PLANO_TRES_PUNTOS  Plano por el plan actual, el plan válido más cercano y el nuevo óptimo.
%   Base ortonormal s.E: en ese plano las distancias entre los tres puntos son las reales.
b1 = p.b + p.delta;
a = optimo(p);  n = optimo(p, b1);
[s.q, s.dF] = mas_cercano(p.A, b1, a.x);
s.x = a.x;  s.nuevo = n.x;  s.dS = norm(n.x - a.x);
e1 = (s.q - a.x)/s.dF;
v = n.x - a.x - (e1'*(n.x - a.x))*e1;
s.E = [e1 v/norm(v)];
s.puntos = (s.E'*[a.x s.q n.x] - s.E'*a.x)';      % coordenadas: actual, cercano, nuevo
s.c = s.E'*p.c;                                    % gradiente del coste dentro del plano
end
