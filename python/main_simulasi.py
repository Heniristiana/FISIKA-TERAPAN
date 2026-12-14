"""Menjalankan seluruh simulasi, menampilkan gambar Matplotlib (opsional),
dan mengekspor data teks untuk GNUplot ke ../gnuplot/data/.

Pakai:  python main_simulasi.py            # simpan data + gambar PNG (python/gambar/)
        python main_simulasi.py --no-plot  # hanya data dan ringkasan angka
Lalu:   cd ../gnuplot && gnuplot plot_grafik.gp
"""
import argparse
from pathlib import Path

import numpy as np

from model import hitung_beban, simulasi_operasi, simulasi_rem
from parameter import Parameter

HEADER_BEBAN = ("N  Jeq(kg.m2)  Torsi(Nm)  v(m/s)  P(kW)  "
                "d_turun_tanpaFW(m)  d_turun_FW(m)  d_naik_FW(m)")
HEADER_OPERASI = "t(s)  N  v(m/s)  Torsi(Nm)  Daya(kW)"


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--no-plot", action="store_true", help="lewati gambar Matplotlib")
    args = ap.parse_args()

    P = Parameter()
    S = simulasi_operasi(40, P)
    m = S["t"] > P.ta
    print(f"Operasi: N maks = {S['N'].max()} | torsi maks = {S['Tm'].max():.2f} N m | "
          f"v min = {S['v'][m].min():.4f} m/s | P maks = {S['Pm'].max():.2f} kW")

    B = hitung_beban(22, P)
    print("   N  Jeq(kg m2)  torsi(Nm)  v(m/s)  P(kW)  d_turun(m)")
    for n in (0, 5, 11, 17, 22):
        r = B[n]
        print(f"{int(r[0]):4d} {r[1]:11.0f} {r[2]:10.2f} {r[3]:7.3f} {r[4]:6.2f} {r[6]:11.3f}")

    # --- ekspor untuk GNUplot --------------------------------------------
    tujuan = Path(__file__).resolve().parent.parent / "gnuplot" / "data"
    tujuan.mkdir(parents=True, exist_ok=True)
    idx = slice(None, None, 10)  # cuplik tiap 0,05 s
    Dop = np.column_stack([S["t"][idx], S["N"][idx], S["v"][idx], S["Tm"][idx], S["Pm"][idx]])
    np.savetxt(tujuan / "operasi.dat", Dop, fmt="%.6g", header=HEADER_OPERASI)
    np.savetxt(tujuan / "beban.dat", B, fmt="%.6g", header=HEADER_BEBAN)
    print(f"Data GNUplot ditulis ke: {tujuan}")

    if args.no_plot:
        return
    import matplotlib
    matplotlib.use("Agg")
    import matplotlib.pyplot as plt

    gambar = Path(__file__).resolve().parent / "gambar"
    gambar.mkdir(exist_ok=True)
    fig, ax = plt.subplots(3, 1, figsize=(7, 7), sharex=True)
    ax[0].step(S["t"], S["N"]); ax[0].set_ylabel("Penumpang N")
    ax[1].plot(S["t"], S["v"]); ax[1].set_ylabel("v (m/s)")
    ax[2].plot(S["t"], S["Tm"]); ax[2].set_ylabel("Torsi motor (N m)")
    ax[2].set_xlabel("Waktu (s)")
    for a in ax: a.grid(True)
    fig.tight_layout(); fig.savefig(gambar / "operasi.png", dpi=150)

    fig, a = plt.subplots(figsize=(7, 4))
    for n in (0, 22):
        for Jf, gaya, lab in ((0.0, "--", "tanpa flywheel"), (P.Jf, "-", "dengan flywheel")):
            r = simulasi_rem(n, -1, Jf, P)
            a.plot(r["t"], r["v"], gaya, label=f"N={n} {lab}")
    a.set_xlabel("Waktu (s)"); a.set_ylabel("Kecepatan anak tangga (m/s)")
    a.grid(True); a.legend(); fig.tight_layout(); fig.savefig(gambar / "rem_turun.png", dpi=150)
    print(f"Gambar disimpan di: {gambar}")


if __name__ == "__main__":
    main()
