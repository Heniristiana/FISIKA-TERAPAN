function B = hitung_beban(Nmax, P)
% HITUNG_BEBAN  Keadaan tunak dan jarak henti untuk N = 0..Nmax penumpang.
% Kolom B (sesuai Tabel II makalah dan berkas gnuplot/data/beban.dat):
%   1:N  2:Jeq  3:torsi  4:v  5:daya  6:d turun tanpa flywheel
%   7:d turun dengan flywheel  8:d naik dengan flywheel
N = (0:Nmax)';
B = zeros(numel(N), 8);
for k = 1:numel(N)
  n = N(k);
  [J, Fg, Ff] = model_eskalator(n, P.Jf, P);
  tau = (Fg + Ff)*P.r/(P.eta*P.i);                  % torsi motor tunak [N m]
  w   = ((P.v0/P.r)*P.i - tau/P.ks)/P.i;            % kecepatan sudut tunak [rad/s]
  Pm  = tau*P.i*w/1000;                             % daya mekanik [kW]
  r1  = simulasi_rem(n, -1, 0,    P);               % turun, tanpa flywheel
  r2  = simulasi_rem(n, -1, P.Jf, P);               % turun, dengan flywheel
  r3  = simulasi_rem(n, +1, P.Jf, P);               % naik, dengan flywheel
  B(k,:) = [n, J, tau, w*P.r, Pm, r1.d, r2.d, r3.d];
end
end
