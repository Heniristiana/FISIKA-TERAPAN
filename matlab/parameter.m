function P = parameter()
% PARAMETER  Parameter eskalator. NILAI ASUMSI DESAIN, bukan hasil ukur
% di Mal Malioboro Yogyakarta (lihat Tabel I pada makalah).
P.H    = 4.5;          % tinggi angkat [m]
P.th   = 30*pi/180;    % sudut kemiringan [rad]
P.L    = P.H/sin(P.th);% panjang lintasan miring [m]
P.v0   = 0.5;          % kecepatan nominal tanpa beban [m/s]
P.r    = 0.40;         % jari-jari sprocket penggerak [m]
P.i    = 120;          % rasio transmisi total
P.eta  = 0.85;         % efisiensi transmisi
P.Mb   = 1500;         % massa anak tangga, rantai, handrail [kg]
P.mp   = 65;           % massa rata-rata penumpang [kg]
P.Js   = 40;           % inersia poros dan sprocket [kg m^2]
P.Jm   = 0.06;         % inersia rotor motor [kg m^2]
P.Jf   = 0.34;         % inersia flywheel pada poros motor [kg m^2]
P.mu   = 0.05;         % koefisien hambatan gelinding
P.Fh   = 400;          % hambatan handrail [N]
P.g    = 9.81;         % percepatan gravitasi [m/s^2]
P.ks   = 7.96;         % kemiringan kurva torsi-slip motor [N m s/rad]
P.Tmax = 110;          % torsi motor maksimum [N m]
P.Fb   = 12000;        % gaya rem setara pada anak tangga [N]
P.ta   = 3;            % waktu soft-start [s]
end
