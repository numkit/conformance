% SPDX-License-Identifier: 0BSD
% @bench: true
% @tol: 1e-7
% @tags: workflow, signal, hilbert, stft, istft, iscola, aryule, xcorr, finddelay
% Analytic AM/FM demodulation via Hilbert transform, COLA-verified STFT/iSTFT
% reconstruction, Yule-Walker parametric AR spectrum, and time-delay alignment.

fs = 1000;
N = 512;
t = (0:N-1)' / fs;

% 1. AM signal with known envelope a(t) = 1 + 0.35*cos(2*pi*8*t) on 125 Hz carrier
env_true = 1.0 + 0.35 * cos(2*pi*8*t);
x_am = env_true .* cos(2*pi*125*t + 0.4);
z_an = hilbert(x_am);
env_est = abs(z_an);
ph_unwrapped = unwrap(angle(z_an));
inst_f = diff(ph_unwrapped) * fs / (2*pi);

core_idx = 41:(N - 40);
out_env_max_err = max(abs(env_est(core_idx) - env_true(core_idx)));
out_carrier_hz  = mean(inst_f(core_idx));

% 2. COLA check & perfect-reconstruction STFT -> iSTFT roundtrip
win = hann(64, 'periodic');
noverlap = 48;
nfft = 64;
out_cola_ok = iscola(win, noverlap);

[S, F_stft, T_stft] = stft(x_am, fs, 'Window', win, 'OverlapLength', noverlap, 'FFTLength', nfft);
x_rec = istft(S, fs, 'Window', win, 'OverlapLength', noverlap, 'FFTLength', nfft);
out_stft_shape = size(S);
out_istft_err  = norm(real(x_rec(core_idx)) - x_am(core_idx)) / norm(x_am(core_idx));

% 3. Deterministic AR(2) process filtering & Yule-Walker / Levinson pole recovery
a_true = [1.0, -1.35, 0.72];
exc = sin(2*pi*17*t) + 0.6*cos(2*pi*73*t) + 0.4*sin(2*pi*191*t) + 0.3*cos(2*pi*311*t);
ar_sig = filter(1, a_true, exc);
[a_est, e_var, rc_est] = aryule(ar_sig, 2);
a_lev = levinson(xcorr(ar_sig, 2, 'biased'), 2);
[h_ar, w_ar] = freqz(1, a_est, 64);

out_ar_diff_lev = max(abs(a_est - a_lev));
out_rc_stable   = all(abs(rc_est) < 1);
out_ar_mag_peak = max(abs(h_ar));

% 4. Fractional-free sample delay estimation & signal alignment
d_true = 19;
s1 = [zeros(5, 1); x_am(1:200); zeros(35, 1)];
s2 = [zeros(5 + d_true, 1); x_am(1:200); zeros(35 - d_true, 1)];
out_delay_est = finddelay(s1, s2);
[s1_al, s2_al] = alignsignals(s1, s2);
out_aligned_err = norm(s1_al(1:205) - s2_al(1:205));
