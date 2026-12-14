function S = simulasi_rem(N, arah, Jf, P)
% SIMULASI_REM  Pengereman: motor dimatikan, rem bekerja seketika.
% Persamaan (6) pada makalah.
%   arah : +1 arah naik, -1 arah turun
[J, Fg, Ff] = model_eskalator(N, Jf, P);
meq = J/P.r^2;                          % massa translasi ekuivalen [kg]
a   = (P.Fb + Ff + arah*Fg)/meq;        % perlambatan [m/s^2]
if a > 0
  ts = P.v0/a;                          % waktu henti [s]
  d  = P.v0^2/(2*a);                    % jarak henti [m]
  S.t = (0:0.005:max(3, min(ts,30)+0.5))';
else
  ts = Inf; d = Inf;                    % tidak berhenti (meluncur)
  S.t = (0:0.005:3)';
end
S.v = max(P.v0 - a*S.t, 0);
S.a = a; S.ts = ts; S.d = d;
end
