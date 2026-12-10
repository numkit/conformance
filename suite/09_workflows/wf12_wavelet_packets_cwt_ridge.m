% SPDX-License-Identifier: 0BSD
% @bench: true
% @tol: 1e-6
% @tags: workflow, wavelet, wpdec, besttree, wpcoef, wprec, cwt, haart, ihaart
% Wavelet packet best-basis entropy selection, exact 1D Haar integer/float
% lifting roundtrip, and analytic Morlet CWT time-frequency ridge tracking.

fs = 512;
N  = 256;
t  = (0:N-1)' / fs;

% 1. Linear chirp sweeping from 32 Hz to 128 Hz -> analytical f_inst(t) = 32 + 192*t
f0 = 32;
f1 = 128;
k_rate = (f1 - f0) / (N / fs); % 192 Hz/s
phase = 2*pi * (f0 * t + 0.5 * k_rate * t.^2);
x_chirp = cos(phase);

% 2. Depth-3 `db4` Wavelet Packet tree -> Shannon best-basis selection & reconstruction
T_wp = wpdec(x_chirp, 3, 'db4');
c_leaf0 = wpcoef(T_wp, [3, 0]);
x_wp_full = wprec(T_wp);

T_best = besttree(T_wp);
x_wp_best = wprec(T_best);

out_wp_leaf0_len = length(c_leaf0);
out_wp_full_err  = max(abs(x_wp_full - x_chirp));
out_wp_best_err  = max(abs(x_wp_best - x_chirp));

% 3. Analytic Morlet CWT (`'amor'`) scalogram ridge tracking at interior instants
[wt, f_cwt] = cwt(x_chirp, 'amor', fs);
sample_pts = [48, 96, 128, 160, 208];
f_true = f0 + k_rate * t(sample_pts)';
f_ridge = zeros(1, length(sample_pts));
for k = 1:length(sample_pts)
    [~, idx_max] = max(abs(wt(:, sample_pts(k))));
    f_ridge(k) = f_cwt(idx_max);
end
out_cwt_ridge_rel_err = max(abs(f_ridge - f_true) ./ f_true) < 0.08;
out_cwt_ridge_hz      = f_ridge;

% 4. Multi-level 1D Haar transform (`haart` / `ihaart`) including integer conservation
[a_h, d_h] = haart(x_chirp, 4);
x_h_rec = ihaart(a_h, d_h);
out_haart_err = max(abs(x_h_rec - x_chirp));

x_int = [4; 6; 10; 12; 8; 8; 14; 2];
[ai, di] = haart(x_int, 'integer');
xi_rec = ihaart(ai, di, 'integer');
out_haart_int_exact = isequal(xi_rec, x_int);
