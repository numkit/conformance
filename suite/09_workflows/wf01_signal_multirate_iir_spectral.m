% SPDX-License-Identifier: 0BSD
% @bench: true
% @tol: 1e-7
% @tags: workflow, signal, ellip, tf2sos, filtfilt, resample, pwelch, findpeaks
% End-to-end multirate digital signal processing chain: elliptic IIR synthesis,
% SOS conversion, zero-phase out-of-band interference rejection, rational 3/4
% resampling, Welch PSD peak localization, and bandpower / SNR verification.

fs = 1600;
N = 640;
t = (0:N-1)' / fs;

% Desired 60 Hz & 140 Hz tones + strong 520 Hz out-of-band interferer
sig_clean = 1.2 * sin(2*pi*60*t) + 0.7 * cos(2*pi*140*t + 0.3);
interf    = 1.5 * sin(2*pi*520*t + 0.8);
sig_raw   = sig_clean + interf;

% 1. Minimum-order elliptic lowpass filter (Fp=200 Hz, Fs=340 Hz)
Wp = 200 / (fs / 2);
Ws = 340 / (fs / 2);
[n_ord, Wn] = ellipord(Wp, Ws, 0.5, 55);
[z, p, k]   = ellip(n_ord, 0.5, 55, Wn, 'low');
[sos, g]    = zp2sos(z, p, k);
[b_tf, a_tf] = sos2tf(sos, g);

out_ord      = n_ord;
out_isstable = isstable(b_tf, a_tf);

% 2. Zero-phase filtering & steady-state waveform error (excluding edge transients)
y_filt = filtfilt(sos, g, sig_raw);
mid = 81:(N - 80);
out_stopband_suppression_db = 20 * log10(rms(interf(mid)) / rms(y_filt(mid) - sig_clean(mid)));
out_clean_corr = sum(y_filt(mid) .* sig_clean(mid)) / (norm(y_filt(mid)) * norm(sig_clean(mid)));

% 3. Rational 3/4 polyphase resampling to fs_new = 1200 Hz
y_res = resample(y_filt, 3, 4);
fs_new = fs * 3 / 4;
out_res_len = length(y_res);

% 4. Welch spectral analysis & top-2 peak frequency recovery
win = hamming(120);
[pxx, f_psd] = pwelch(y_res, win, 60, 240, fs_new);
[pks, locs]  = findpeaks(pxx, f_psd, 'MinPeakDistance', 40, 'SortStr', 'descend', 'NPeaks', 2);
out_peak_freqs = sort(locs(:))';
out_inband_pwr = bandpower(pxx, f_psd, [20, 220], 'psd');
out_outband_pwr = bandpower(pxx, f_psd, [380, 580], 'psd');
out_pwr_ratio_db = 10 * log10(out_inband_pwr / max(out_outband_pwr, 1e-18));
