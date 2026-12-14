function [J, Fg, Ff] = model_eskalator(N, Jf, P)
% MODEL_ESKALATOR  Inersia ekuivalen (di poros sprocket), gaya gravitasi
% beban, dan gaya hambat. Persamaan (1)-(3) pada makalah.
%   N  : jumlah penumpang di lintasan miring
%   Jf : inersia flywheel pada poros motor [kg m^2]
J  = P.Js + P.i^2*(P.Jm + Jf) + (P.Mb + N*P.mp)*P.r^2;
Fg = N*P.mp*P.g*sin(P.th);
Ff = P.mu*(P.Mb + N*P.mp)*P.g*cos(P.th) + P.Fh;
end
