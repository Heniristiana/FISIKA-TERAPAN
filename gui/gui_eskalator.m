function gui_eskalator()
% GUI_ESKALATOR  Simulator interaktif pengereman eskalator (Gambar 1 makalah).
% Bekerja di MATLAB dan GNU Octave (figure + uicontrol).
%
% Jalankan dari folder gui/:   >> gui_eskalator
% Ubah jumlah/massa penumpang, kecepatan, inersia flywheel, gaya rem, dan arah
% pengereman, lalu tekan "Hitung".

addpath(fullfile(fileparts(mfilename('fullpath')), '..', 'matlab'));
P = parameter();

f = figure('Name', 'Simulator Dinamika Rotasi Eskalator', 'NumberTitle', 'off', ...
           'MenuBar', 'none', 'Units', 'pixels', 'Position', [80 80 940 520], ...
           'Color', [0.94 0.94 0.94]);

% ---------------- panel masukan (kiri) ----------------------------------
uicontrol(f, 'Style', 'text', 'Units', 'pixels', 'Position', [20 480 280 24], ...
          'String', 'Masukan', 'FontWeight', 'bold', 'FontSize', 12, ...
          'HorizontalAlignment', 'left', 'BackgroundColor', get(f, 'Color'));
label = {'Jumlah penumpang N', 'Massa penumpang (kg)', 'Kecepatan v0 (m/s)', ...
         'Inersia flywheel Jf (kg m^2)', 'Gaya rem Fb (N)'};
awal  = {'22', num2str(P.mp), num2str(P.v0), num2str(P.Jf), num2str(P.Fb)};
H.edit = zeros(1, 5);
for k = 1:5
  y = 440 - (k-1)*45;
  uicontrol(f, 'Style', 'text', 'Units', 'pixels', 'Position', [20 y+22 200 18], ...
            'String', label{k}, 'HorizontalAlignment', 'left', ...
            'BackgroundColor', get(f, 'Color'));
  H.edit(k) = uicontrol(f, 'Style', 'edit', 'Units', 'pixels', ...
            'Position', [20 y 120 24], 'String', awal{k}, 'BackgroundColor', 'white');
end
uicontrol(f, 'Style', 'text', 'Units', 'pixels', 'Position', [20 y-23 200 18], ...
          'String', 'Arah pengereman', 'HorizontalAlignment', 'left', ...
          'BackgroundColor', get(f, 'Color'));
H.arah = uicontrol(f, 'Style', 'popupmenu', 'Units', 'pixels', ...
          'Position', [20 y-48 120 24], 'String', {'Turun', 'Naik'}, 'Value', 1, ...
          'BackgroundColor', 'white');
H.btn = uicontrol(f, 'Style', 'pushbutton', 'Units', 'pixels', ...
          'Position', [20 y-95 120 32], 'String', 'Hitung', 'FontWeight', 'bold');

% ---------------- panel hasil (tengah) ----------------------------------
uicontrol(f, 'Style', 'text', 'Units', 'pixels', 'Position', [190 480 250 24], ...
          'String', 'Hasil', 'FontWeight', 'bold', 'FontSize', 12, ...
          'HorizontalAlignment', 'left', 'BackgroundColor', get(f, 'Color'));
H.hasil = uicontrol(f, 'Style', 'text', 'Units', 'pixels', ...
          'Position', [190 260 250 215], 'HorizontalAlignment', 'left', ...
          'FontName', 'FixedWidth', 'BackgroundColor', [1 1 1]);
H.status = uicontrol(f, 'Style', 'text', 'Units', 'pixels', ...
          'Position', [190 190 250 60], 'FontWeight', 'bold', 'FontSize', 11, ...
          'BackgroundColor', get(f, 'Color'));
uicontrol(f, 'Style', 'text', 'Units', 'pixels', 'Position', [190 20 250 60], ...
          'String', {'Parameter lain: Tabel I makalah (asumsi desain).', ...
                     'Batas EN 115 berlaku pada v0 = 0,5 m/s.'}, ...
          'HorizontalAlignment', 'left', 'BackgroundColor', get(f, 'Color'));

% ---------------- grafik (kanan) -----------------------------------------
H.ax = axes('Parent', f, 'Units', 'pixels', 'Position', [500 70 410 400]);

H.P = P;
set(H.btn, 'Callback', {@hitung, H});
hitung([], [], H);                    % tampilkan hasil awal (N = 22, turun)
end

% =========================================================================
function hitung(~, ~, H)
nilai = zeros(1, 5);
for k = 1:5
  nilai(k) = str2double(get(H.edit(k), 'String'));
end
if any(isnan(nilai)) || any(nilai < 0) || nilai(3) <= 0
  set(H.status, 'String', 'Masukan tidak valid (harus angka >= 0, v0 > 0).', ...
                'ForegroundColor', [0.8 0 0]);
  return;
end
arah = 1 - 2*(get(H.arah, 'Value') == 1);   % pilihan 1 = Turun -> -1, 2 = Naik -> +1
R = hitung_rem(round(nilai(1)), nilai(2), nilai(3), nilai(4), nilai(5), arah, H.P);

teks = {sprintf('Jeq        : %9.0f kg m^2', R.J), ...
        sprintf('Torsi motor: %9.2f N m', R.tau), ...
        sprintf('Perlambatan: %9.3f m/s^2', R.a), ...
        sprintf('Waktu henti: %9.2f s', R.ts), ...
        sprintf('Jarak henti: %9.3f m', R.d), ...
        sprintf('Tanpa flywheel: %.3f m', R.rem0.d)};
set(H.hasil, 'String', teks);
if R.status, warna = [0 0.5 0]; else, warna = [0.8 0 0]; end
set(H.status, 'String', R.pesan, 'ForegroundColor', warna);

cla(H.ax); hold(H.ax, 'on');
plot(H.ax, R.rem0.t, R.rem0.v, '--', 'LineWidth', 1.5);
plot(H.ax, R.rem.t,  R.rem.v,  '-',  'LineWidth', 1.5);
hold(H.ax, 'off'); grid(H.ax, 'on');
xlabel(H.ax, 'Waktu (s)'); ylabel(H.ax, 'Kecepatan anak tangga (m/s)');
legend(H.ax, 'Tanpa flywheel', 'Dengan flywheel');
title(H.ax, sprintf('Pengereman N = %d', round(nilai(1))));
end
