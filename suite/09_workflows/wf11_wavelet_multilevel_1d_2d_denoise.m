% SPDX-License-Identifier: 0BSD
% @bench: true
% @tol: 1e-7
% @tags: workflow, wavelet, wavedec, waverec, wthresh, swt, iswt, modwt, imodwt, wavedec2
% Multi-level 1D & 2D orthogonal, stationary, and maximal-overlap discrete wavelet
% decomposition, energy conservation, soft-threshold denoising, and 2D subband coding.

% 1. Piecewise-smooth 1D signal (N = 256) + high-frequency deterministic ripple noise
N = 256;
t = linspace(0, 1, N);
x_clean = sin(2*pi*3*t) + 0.8 * double(t >= 0.42 & t <= 0.71) - 0.5 * t.^2;
noise   = 0.14 * sin(2*pi*97*t + 0.3) + 0.10 * cos(2*pi*113*t);
x_noisy = x_clean + noise;

% 2. 4-level `sym4` orthogonal DWT decomposition, subband energy & exact reconstruction
[C, L] = wavedec(x_noisy, 4, 'sym4');
[Ea, Ed] = wenergy(C, L);
x_exact = waverec(C, L, 'sym4');

out_energy_sum_100 = Ea + sum(Ed);
out_1d_rec_err     = max(abs(x_exact - x_noisy));

% 3. Universal noise estimate (`wnoisest`) & soft wavelet shrinkage (`wthresh`)
sigma_d1 = wnoisest(C, L, 1);
thr = sigma_d1 * sqrt(2 * log(N));
C_den = C;
% Shrink detail levels D1..D3 while preserving A4 & D4
idx_details = (L(1) + L(2) + 1) : length(C);
C_den(idx_details) = wthresh(C(idx_details), 's', 0.65 * thr);
x_den = waverec(C_den, L, 'sym4');

snr_in  = 20 * log10(norm(x_clean) / norm(x_noisy - x_clean));
snr_out = 20 * log10(norm(x_clean) / norm(x_den - x_clean));
out_snr_gain_pos = (snr_out - snr_in) > 3.5;

% 4. Stationary (`swt`/`iswt`) & Maximal-Overlap (`modwt`/`imodwt`) shift-invariant roundtrips
swc = swt(x_clean, 3, 'db2');
x_swt_rec = iswt(swc, 'db2');
w_mod = modwt(x_clean, 'sym4', 4);
x_mod_rec = imodwt(w_mod, 'sym4');

out_swt_err   = max(abs(x_swt_rec - x_clean));
out_modwt_err = max(abs(x_mod_rec - x_clean));
out_modwt_parseval = abs(sum(x_clean.^2) - sum(w_mod(:).^2));

% 5. 2D 2-level `haar` decomposition (`wavedec2`) & reconstruction (`waverec2`)
[xx, yy] = meshgrid(linspace(-1, 1, 32));
img = exp(-2*(xx.^2 + yy.^2)) + 0.5 * double(xx > 0.1 & yy < 0.2);
[C2, S2] = wavedec2(img, 2, 'haar');
A2 = appcoef2(C2, S2, 'haar', 2);
[H1, V1, D1] = detcoef2('all', C2, S2, 1);
img_rec = waverec2(C2, S2, 'haar');

out_2d_parseval = abs(norm(img, 'fro')^2 - norm(C2)^2);
out_2d_rec_err  = max(abs(img(:) - img_rec(:)));
out_subband_sz  = [size(A2), size(H1)];
