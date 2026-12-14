# plot_grafik.gp -- grafik makalah (Gambar 3, 4, dan 6) dengan GNUplot 5/6.
#
# Jalankan dari folder gnuplot/ (data sudah disertakan di data/):
#   gnuplot plot_grafik.gp                    -> gambar/*.pdf  (untuk LaTeX)
#   gnuplot -e "fmt='png'" plot_grafik.gp     -> gambar/*.png  (untuk README/slide)
#
# Data dibuat ulang oleh ../matlab/main_simulasi.m atau ../python/main_simulasi.py

if (!exists("fmt")) fmt = 'pdf'
if (fmt eq 'png') {
  set terminal pngcairo enhanced color size 880,600 font "Times,12"
} else {
  set terminal pdfcairo enhanced color size 8.8cm,6cm font "Times,9"
}

set encoding utf8
set grid
set key top left

# ---------------------------------------------------------------- Gambar 4
set output "gambar/gp_torsi_daya.".fmt
set xlabel "Jumlah penumpang N"
set xrange [0:22]
set ylabel "Torsi motor (N m)"
set y2label "Daya mekanik motor (kW)"
set ytics nomirror
set y2tics
set yrange [0:45]
set y2range [0:7]
plot "data/beban.dat" using 1:3 with linespoints lw 2 pt 7 ps 0.4 title "Torsi motor", \
     ""               using 1:5 axes x1y2 with linespoints lw 2 pt 5 ps 0.4 title "Daya"

# ---------------------------------------------------------------- Gambar 6
unset y2label
unset y2tics
set ytics mirror
set output "gambar/gp_jarak_henti.".fmt
set ylabel "Jarak henti (m)"
set yrange [0:1.3]
set key top left font ",8" maxrows 3
plot "data/beban.dat" using 1:6 with lines lw 2 dt 2 title "Turun, tanpa flywheel", \
     ""               using 1:7 with lines lw 2 title "Turun, dengan flywheel", \
     ""               using 1:8 with lines lw 2 title "Naik, dengan flywheel", \
     0.2 with lines lc "black" dt 3 title "Batas min 0,20 m", \
     1.0 with lines lc "black" dt 4 title "Batas maks 1,00 m"

# ---------------------------------------------------------------- Gambar 3
set output "gambar/gp_kecepatan.".fmt
set xlabel "Waktu (s)"
set ylabel "Kecepatan anak tangga (m/s)"
set xrange [0:60]
set yrange [0.47:0.51]
set key top right
plot "data/operasi.dat" using 1:3 with lines lw 2 title "v(t) (diperbesar)"

unset output
