function S = simulasi_operasi(Npen, P)
% SIMULASI_OPERASI  Soft-start lalu penumpang naik satu per satu (arah naik),
% integrasi Runge-Kutta orde 4 dengan dt = 5 ms selama 60 s.
%   Npen : jumlah penumpang yang naik (makalah: 40 orang)
dt = 0.005; t = (0:dt:60)';
tmasuk = 5 + (0:Npen-1)*0.4/P.v0;  % satu orang per anak tangga (0,4 m) -> selang 0,8 s
Ttr = P.L/P.v0;                    % lama berada di lintasan miring [s]
n = numel(t); w = zeros(n,1); Tm = zeros(n,1); N = zeros(n,1);
for k = 1:n
  N(k) = sum(t(k) >= tmasuk - 1e-9 & t(k) < tmasuk + Ttr - 1e-9);
  wk = w(k);
  Tm(k) = torsi_motor(t(k), wk, P);
  if k == n, break; end
  f  = @(tt, ww) percepatan(tt, ww, N(k), P);
  k1 = f(t(k), wk);          k2 = f(t(k)+dt/2, wk+dt/2*k1);
  k3 = f(t(k)+dt/2, wk+dt/2*k2); k4 = f(t(k)+dt, wk+dt*k3);
  w(k+1) = wk + dt/6*(k1 + 2*k2 + 2*k3 + k4);
end
S.t = t; S.N = N; S.w = w; S.v = w*P.r; S.Tm = Tm;
S.Pm = Tm.*w*P.i/1000;             % daya mekanik motor [kW]
end
