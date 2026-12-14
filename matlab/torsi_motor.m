function T = torsi_motor(t, w, P)
% TORSI_MOTOR  Motor induksi + inverter (VFD), pendekatan linear torsi-slip.
% Persamaan (5) pada makalah. w = kecepatan sudut sprocket [rad/s].
wsync = (P.v0/P.r)*P.i*min(t/P.ta, 1);   % referensi inverter (soft-start)
T = max(-P.Tmax, min(P.Tmax, P.ks*(wsync - w*P.i)));
end
