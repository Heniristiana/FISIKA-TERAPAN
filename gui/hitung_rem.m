function R = hitung_rem(N, mp, v0, Jf, Fb, arah, P)
% HITUNG_REM  Perhitungan yang dipakai GUI (dipisah agar bisa diuji tanpa tampilan).
%   N    : jumlah penumpang           mp : massa satu penumpang [kg]
%   v0   : kecepatan nominal [m/s]    Jf : inersia flywheel [kg m^2]
%   Fb   : gaya rem setara [N]        arah : +1 naik, -1 turun
%   P    : struct dari parameter()
% Mengembalikan struct R: J, tau, a, ts, d, status (logical), pesan, rem (dengan
% flywheel) dan rem0 (tanpa flywheel) untuk kurva v(t).
P.mp = mp; P.v0 = v0; P.Fb = Fb; P.Jf = Jf;
[J, Fg, Ff] = model_eskalator(N, Jf, P);
R.J    = J;
R.tau  = (Fg + Ff)*P.r/(P.eta*P.i);          % torsi motor tunak [N m]
R.rem  = simulasi_rem(N, arah, Jf, P);
R.rem0 = simulasi_rem(N, arah, 0,  P);
R.a  = R.rem.a;  R.ts = R.rem.ts;  R.d = R.rem.d;

% Batas EN 115-1 pada 0,5 m/s: 0,20 <= d <= 1,00 m dan a <= 1 m/s^2
alasan = {};
if R.a > 1,      alasan{end+1} = 'perlambatan > 1 m/s^2'; end
if R.d < 0.20,   alasan{end+1} = 'jarak henti < 0,20 m';   end
if R.d > 1.00,   alasan{end+1} = 'jarak henti > 1,00 m';   end
R.status = isempty(alasan);
if R.status
  R.pesan = 'MEMENUHI batas EN 115';
else
  R.pesan = ['TIDAK MEMENUHI: ' strjoin(alasan, ', ')];
end
end
