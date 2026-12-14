# Analisis Dinamika Rotasi Sistem Penggerak Eskalator (Mal Malioboro Yogyakarta)

Kode pendukung makalah **"Analisis Dinamika Rotasi Sistem Penggerak Eskalator di Mal
Malioboro Yogyakarta Berbasis Simulasi MATLAB, GUI, dan GNUplot"**
(Teknik Instrumentasi, ITS, 2026; Heni Ristiana, Aulia Athira Zahra, dan Ahmad Radhy, S.Si., M.Si.).

Eskalator dimodelkan sebagai satu benda tegar berotasi dengan inersia ekuivalen pada poros
sprocket. Simulasi mencakup *soft-start*, penurunan kecepatan akibat penumpang, dan jarak henti
pengereman terhadap batas EN 115 (0,20 - 1,00 m pada 0,5 m/s).

> **Catatan:** seluruh parameter (Tabel I makalah) adalah **asumsi desain**, bukan hasil
> pengukuran eskalator Mal Malioboro. Hasil belum divalidasi di lapangan.

## Struktur repositori

Setiap simulasi berdiri sendiri di foldernya masing-masing.

| Folder | Isi | Dijalankan dengan |
|---|---|---|
| [`matlab/`](matlab) | Simulasi inti (sintaks MATLAB, juga jalan di GNU Octave): model, RK4, pengereman | MATLAB R2016b+ atau GNU Octave 8+ |
| [`python/`](python) | Port Python (NumPy + Matplotlib) dari model yang sama | Python 3.9+ |
| [`gnuplot/`](gnuplot) | Skrip grafik makalah (Gambar 3, 4, 6) + data contoh | GNUplot 5/6 |
| [`gui/`](gui) | GUI interaktif (`figure` + `uicontrol`) untuk pengereman | MATLAB atau GNU Octave (toolkit Qt) |

```
eskalator-dinamika-rotasi/
├── matlab/    parameter.m  model_eskalator.m  torsi_motor.m  percepatan.m
│              simulasi_operasi.m  simulasi_rem.m  hitung_beban.m  simpan_dat.m
│              main_simulasi.m
├── python/    parameter.py  model.py  main_simulasi.py  requirements.txt
├── gnuplot/   plot_grafik.gp  data/{beban,operasi}.dat  gambar/
└── gui/       gui_eskalator.m  hitung_rem.m   (memakai fungsi dari ../matlab)
```

## Cara menjalankan

**1. MATLAB / Octave** (dari folder `matlab/`)
```matlab
>> main_simulasi
```
Mencetak ringkasan angka, menampilkan gambar, dan menulis `gnuplot/data/*.dat`.

**2. Python** (dari folder `python/`)
```bash
pip install -r requirements.txt
python main_simulasi.py            # data + gambar di python/gambar/
python main_simulasi.py --no-plot  # hanya angka dan data GNUplot
```

**3. GNUplot** (dari folder `gnuplot/`; data contoh sudah disertakan)
```bash
gnuplot plot_grafik.gp                  # gambar/*.pdf untuk LaTeX
gnuplot -e "fmt='png'" plot_grafik.gp   # gambar/*.png
```
Untuk memakai data hasil simulasi sendiri, jalankan dulu `main_simulasi` (MATLAB atau Python).

**4. GUI** (dari folder `gui/`)
```matlab
>> gui_eskalator
```
Ubah jumlah/massa penumpang, kecepatan, inersia flywheel, gaya rem, dan arah pengereman,
lalu tekan **Hitung**. Panel hasil menampilkan Jeq, torsi motor, perlambatan, jarak henti,
dan status terhadap batas EN 115.

## Hasil utama (parameter asumsi)

| N | Jeq (kg m²) | τm (N m) | v (m/s) | P (kW) | d turun, dengan flywheel (m) |
|--:|--:|--:|--:|--:|--:|
| 0 | 6040 | 4,07 | 0,498 | 0,61 | 0,362 |
| 5 | 6092 | 10,86 | 0,495 | 1,61 | 0,411 |
| 11 | 6154 | 19,01 | 0,492 | 2,81 | 0,489 |
| 17 | 6217 | 27,16 | 0,489 | 3,98 | 0,601 |
| 22 | 6269 | 33,96 | 0,486 | 4,95 | 0,739 |

- Operasi (40 penumpang naik satu per satu): torsi puncak 35,3 N m, kecepatan minimum 0,485 m/s, daya puncak 5,14 kW.
- Tanpa flywheel jarak henti arah turun hanya 0,069 - 0,162 m (di bawah batas minimum EN 115).
- Dengan flywheel 0,34 kg m²: 0,36 - 0,74 m (turun) dan 0,24 - 0,36 m (naik), semuanya memenuhi batas.

Versi MATLAB/Octave dan Python menghasilkan data yang identik (sampai 6 angka signifikan).

<p align="center">
  <img src="gnuplot/gambar/gp_kecepatan.png" width="48%" alt="Kecepatan anak tangga">
  <img src="gnuplot/gambar/gp_jarak_henti.png" width="48%" alt="Jarak henti terhadap jumlah penumpang">
</p>

## Model singkat

- Inersia ekuivalen: `Jeq = Js + i²(Jm + Jf) + (Mb + N·mp)·r²`
- Gerak naik: `Jeq·dω/dt = η·i·τm − (Fg + Ff)·r`, dengan `τm = ks(ωref − iω)` dan `|τm| ≤ τmax`
- Pengereman: `a = (Fb + Ff ± Fg) / (Jeq/r²)`, `ts = v0/a`, `d = v0²/(2a)`
- Integrasi: Runge-Kutta orde 4, Δt = 5 ms

## Keterbatasan

Model mengabaikan jeda listrik/mekanik rem, pembentukan torsi rem, elastisitas rantai, efek
poligon sprocket, dan tumbukan saat penumpang naik. Jarak henti nyata dapat lebih panjang
daripada hasil model.

## Lisensi

MIT, lihat [LICENSE](LICENSE).
