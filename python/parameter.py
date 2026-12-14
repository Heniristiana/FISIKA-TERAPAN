"""Parameter eskalator -- NILAI ASUMSI DESAIN, bukan hasil ukur di Mal
Malioboro Yogyakarta (lihat Tabel I pada makalah)."""
from dataclasses import dataclass, field
from math import pi, sin


@dataclass
class Parameter:
    H: float = 4.5            # tinggi angkat [m]
    th: float = 30 * pi / 180 # sudut kemiringan [rad]
    v0: float = 0.5           # kecepatan nominal tanpa beban [m/s]
    r: float = 0.40           # jari-jari sprocket penggerak [m]
    i: float = 120            # rasio transmisi total
    eta: float = 0.85         # efisiensi transmisi
    Mb: float = 1500          # massa anak tangga, rantai, handrail [kg]
    mp: float = 65            # massa rata-rata penumpang [kg]
    Js: float = 40            # inersia poros dan sprocket [kg m^2]
    Jm: float = 0.06          # inersia rotor motor [kg m^2]
    Jf: float = 0.34          # inersia flywheel pada poros motor [kg m^2]
    mu: float = 0.05          # koefisien hambatan gelinding
    Fh: float = 400           # hambatan handrail [N]
    g: float = 9.81           # percepatan gravitasi [m/s^2]
    ks: float = 7.96          # kemiringan kurva torsi-slip [N m s/rad]
    Tmax: float = 110         # torsi motor maksimum [N m]
    Fb: float = 12000         # gaya rem setara pada anak tangga [N]
    ta: float = 3             # waktu soft-start [s]

    @property
    def L(self) -> float:
        """Panjang lintasan miring [m]."""
        return self.H / sin(self.th)
