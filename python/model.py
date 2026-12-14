"""Model rotasi ekuivalen eskalator -- persamaan (1)-(7) pada makalah."""
from math import cos, sin

import numpy as np

from parameter import Parameter


def model_eskalator(N, Jf, P: Parameter):
    """Inersia ekuivalen di poros sprocket J, gaya gravitasi beban Fg,
    dan gaya hambat Ff.  Persamaan (1)-(3)."""
    J = P.Js + P.i**2 * (P.Jm + Jf) + (P.Mb + N * P.mp) * P.r**2
    Fg = N * P.mp * P.g * sin(P.th)
    Ff = P.mu * (P.Mb + N * P.mp) * P.g * cos(P.th) + P.Fh
    return J, Fg, Ff


def torsi_motor(t, w, P: Parameter):
    """Motor induksi + inverter (VFD), pendekatan linear torsi-slip.  Pers. (5)."""
    wsync = (P.v0 / P.r) * P.i * min(t / P.ta, 1.0)
    return max(-P.Tmax, min(P.Tmax, P.ks * (wsync - w * P.i)))


def percepatan(t, w, N, P: Parameter):
    """Percepatan sudut sprocket arah naik.  Pers. (4)."""
    J, Fg, Ff = model_eskalator(N, P.Jf, P)
    Td = torsi_motor(t, w, P) * P.i * P.eta
    a = (Td - (Fg + Ff * min(1.0, max(w, 0.0) / 0.05)) * P.r) / J
    if w <= 0 and a < 0:  # ditahan rem saat diam
        a = 0.0
    return a


def besaran_rotasi(J, w, tau, P: Parameter):
    """Energi kinetik [J], momentum sudut [kg m^2/s], daya motor [W],
    percepatan sentripetal [m/s^2].  Persamaan (7)."""
    return 0.5 * J * w**2, J * w, tau * P.i * w, w**2 * P.r


def simulasi_operasi(Npen, P: Parameter, dt=0.005, T=60.0):
    """Soft-start lalu penumpang naik satu per satu, integrasi RK4."""
    t = np.arange(0.0, T + dt / 2, dt)
    tmasuk = 5 + np.arange(Npen) * 0.4 / P.v0   # satu orang per anak tangga
    Ttr = P.L / P.v0                            # lama di lintasan miring
    n = len(t)
    w = np.zeros(n)
    Tm = np.zeros(n)
    N = np.zeros(n, dtype=int)
    for k in range(n):
        N[k] = np.sum((t[k] >= tmasuk - 1e-9) & (t[k] < tmasuk + Ttr - 1e-9))
        Tm[k] = torsi_motor(t[k], w[k], P)
        if k == n - 1:
            break
        f = lambda tt, ww: percepatan(tt, ww, N[k], P)
        k1 = f(t[k], w[k])
        k2 = f(t[k] + dt / 2, w[k] + dt / 2 * k1)
        k3 = f(t[k] + dt / 2, w[k] + dt / 2 * k2)
        k4 = f(t[k] + dt, w[k] + dt * k3)
        w[k + 1] = w[k] + dt / 6 * (k1 + 2 * k2 + 2 * k3 + k4)
    return dict(t=t, N=N, w=w, v=w * P.r, Tm=Tm, Pm=Tm * w * P.i / 1000)


def simulasi_rem(N, arah, Jf, P: Parameter):
    """Pengereman: motor mati, rem bekerja seketika.  Pers. (6).
    arah = +1 naik, -1 turun."""
    J, Fg, Ff = model_eskalator(N, Jf, P)
    meq = J / P.r**2
    a = (P.Fb + Ff + arah * Fg) / meq
    if a > 0:
        ts, d = P.v0 / a, P.v0**2 / (2 * a)
        t = np.arange(0.0, max(3.0, min(ts, 30.0) + 0.5), 0.005)
    else:
        ts = d = float("inf")
        t = np.arange(0.0, 3.0, 0.005)
    return dict(t=t, v=np.maximum(P.v0 - a * t, 0.0), a=a, ts=ts, d=d)


def hitung_beban(Nmax, P: Parameter):
    """Keadaan tunak dan jarak henti untuk N = 0..Nmax.
    Kolom: N, Jeq, torsi, v, P(kW), d turun tanpa FW, d turun FW, d naik FW."""
    baris = []
    for n in range(Nmax + 1):
        J, Fg, Ff = model_eskalator(n, P.Jf, P)
        tau = (Fg + Ff) * P.r / (P.eta * P.i)
        w = ((P.v0 / P.r) * P.i - tau / P.ks) / P.i
        baris.append([
            n, J, tau, w * P.r, tau * P.i * w / 1000,
            simulasi_rem(n, -1, 0.0, P)["d"],
            simulasi_rem(n, -1, P.Jf, P)["d"],
            simulasi_rem(n, +1, P.Jf, P)["d"],
        ])
    return np.array(baris)
