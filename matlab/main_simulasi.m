% MAIN_SIMULASI  Menjalankan seluruh simulasi, membuat gambar MATLAB/Octave,
% dan mengekspor data teks untuk diplot oleh GNUplot.
%
% Cara pakai (dari folder matlab/):
%   >> main_simulasi
% Lalu, dari folder gnuplot/:
%   $ gnuplot plot_grafik.gp
clear; clc; close all;
P = parameter();

% --- 1. Operasi: soft-start + 40 penumpang naik (Gambar 2 dan 3) ----------
S = simulasi_operasi(40, P);
[Nmax, k] = max(S.N);
[vmin, kv] = min(S.v(S.t > P.ta));
fprintf('Operasi: N maks = %d | torsi maks = %.2f N m | v min = %.4f m/s | P maks = %.2f kW\n', ...
        Nmax, max(S.Tm), vmin, max(S.Pm));

figure('Name', 'Operasi eskalator');
subplot(3,1,1); stairs(S.t, S.N, 'LineWidth', 1.5); grid on;
ylabel('Penumpang N');
subplot(3,1,2); plot(S.t, S.v, 'LineWidth', 1.5); grid on;
ylabel('v (m/s)');
subplot(3,1,3); plot(S.t, S.Tm, 'LineWidth', 1.5); grid on;
ylabel('Torsi motor (N m)'); xlabel('Waktu (s)');

% --- 2. Pengaruh jumlah penumpang (Tabel II, Gambar 4 dan 6) --------------
B = hitung_beban(22, P);
disp('   N    Jeq(kg m2)  torsi(Nm)   v(m/s)   P(kW)   d_turun(m)');
disp(B([1 6 12 18 23], [1 2 3 4 5 7]));

% --- 3. Pengereman arah turun tanpa dan dengan flywheel (Gambar 5) --------
figure('Name', 'Pengereman arah turun'); hold on; grid on;
for n = [0 22]
  a = simulasi_rem(n, -1, 0,    P); plot(a.t, a.v, '--', 'LineWidth', 1.5);
  b = simulasi_rem(n, -1, P.Jf, P); plot(b.t, b.v, '-',  'LineWidth', 1.5);
end
xlabel('Waktu (s)'); ylabel('Kecepatan anak tangga (m/s)');
legend('N=0 tanpa flywheel', 'N=0 dengan flywheel', ...
       'N=22 tanpa flywheel', 'N=22 dengan flywheel');

% --- 4. Ekspor data untuk GNUplot ---------------------------------------
tujuan = fullfile('..', 'gnuplot', 'data');
if ~exist(tujuan, 'dir'), mkdir(tujuan); end

% operasi.dat : t  N  v  Tm  Pm   (dicuplik tiap 0,05 s agar berkas ringkas)
idx = 1:10:numel(S.t);
Dop = [S.t(idx), S.N(idx), S.v(idx), S.Tm(idx), S.Pm(idx)];
simpan_dat(fullfile(tujuan, 'operasi.dat'), Dop, ...
           't(s)  N  v(m/s)  Torsi(Nm)  Daya(kW)');

% beban.dat : N  Jeq  torsi  v  P  d_turun_tanpaFW  d_turun_FW  d_naik_FW
simpan_dat(fullfile(tujuan, 'beban.dat'), B, ...
           'N  Jeq(kg.m2)  Torsi(Nm)  v(m/s)  P(kW)  d_turun_tanpaFW(m)  d_turun_FW(m)  d_naik_FW(m)');
disp(['Data GNUplot ditulis ke: ' tujuan]);
