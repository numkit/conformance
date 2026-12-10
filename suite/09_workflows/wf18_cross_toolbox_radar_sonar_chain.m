% SPDX-License-Identifier: 0BSD
% @bench: true
% @tol: 1e-6
% @tags: workflow, signal, comm, wavelet, stats, chirp, pskmod, xcorr, modwt, findpeaks, raylfit
% Cross-toolbox Radar/Sonar pulse-compression & CFAR detection pipeline:
% synthesize BPSK Barker-13 + LFM hybrid pulse, simulate two target range echoes,
% matched-filter pulse compression (`xcorr`), MODWT wavelet clutter suppression,
% target range localization (`findpeaks`), and Rayleigh envelope threshold check.

fs = 2000;
N_pulse = 130; % 13 chips x 10 samples/chip
t_p = (0:N_pulse-1)' / fs;

% 1. Barker-13 BPSK sequence (`pskmod`) modulated onto an LFM `chirp`
barker_bits = [0; 0; 0; 0; 0; 1; 1; 0; 0; 1; 0; 1; 0]; % +1 +1 +1 +1 +1 -1 -1 +1 +1 -1 +1 -1 +1
barker_sym  = real(pskmod(barker_bits, 2));
code_up     = rectpulse(barker_sym, 10);
lfm_base    = chirp(t_p, 40, t_p(end), 360, 'linear') .* tukeywin(N_pulse, 0.25);
tx_pulse    = code_up .* lfm_base;
tx_pulse    = tx_pulse / norm(tx_pulse);

% 2. Range profile of 1024 samples with two targets at delays d1 = 240, d2 = 580
N_rx = 1024;
rx = zeros(N_rx, 1);
d1 = 240; a1 = 1.00;
d2 = 580; a2 = 0.55;
rx(d1 + 1 : d1 + N_pulse) = rx(d1 + 1 : d1 + N_pulse) + a1 * tx_pulse;
rx(d2 + 1 : d2 + N_pulse) = rx(d2 + 1 : d2 + N_pulse) + a2 * tx_pulse;

% Add deterministic high-frequency interference clutter
k_idx = (0:N_rx-1)';
rx_noisy = rx + 0.06 * sin(2*pi*0.44 * k_idx) + 0.04 * cos(2*pi*0.39 * k_idx + 0.7);

% 3. MODWT clutter suppression (attenuate finest scale D1 near Nyquist)
W = modwt(rx_noisy, 'sym4', 3);
W(1, :) = 0.15 * W(1, :);
rx_clean = imodwt(W, 'sym4')';

% 4. Matched-filter pulse compression via cross-correlation (`xcorr`)
[xc, lags] = xcorr(rx_clean, tx_pulse);
pos_mask = lags >= 0;
lags_pos = lags(pos_mask);
env_mf   = abs(hilbert(xc(pos_mask)));

% 5. Rayleigh background parameter estimation (`raylfit` / `raylinv`) on target-free guard cells
guard_cells = env_mf([20:180, 340:500, 700:950]);
b_rayl = raylfit(guard_cells);
cfar_thresh = raylinv(1 - 1e-5, b_rayl);

[pks, pk_lags] = findpeaks(env_mf, lags_pos, ...
    'MinPeakHeight', max(cfar_thresh, 0.25), 'MinPeakDistance', 80, 'SortStr', 'descend');

out_num_targets   = length(pk_lags);
out_detected_lags = sort(pk_lags(:))';
out_peak_ratio    = pks(1) / pks(2);
out_cfar_below_t2 = cfar_thresh < pks(2);
