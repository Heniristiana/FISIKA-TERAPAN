function a = percepatan(t, w, N, P)
% PERCEPATAN  Percepatan sudut sprocket (arah naik), persamaan (4).
[J, Fg, Ff] = model_eskalator(N, P.Jf, P);
Td = torsi_motor(t, w, P)*P.i*P.eta;                 % torsi di poros sprocket
a  = (Td - (Fg + Ff*min(1, max(w,0)/0.05))*P.r)/J;   % hambatan naik halus dari nol
if w <= 0 && a < 0, a = 0; end                       % ditahan rem saat diam
end
