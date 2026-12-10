% SPDX-License-Identifier: 0BSD
% @bench: true
% @tol: 1e-7
% @tags: workflow, image, rgb2lab, imgaussfilt, edge, hough, radon, dct2
% Color space roundtrip, spatial gradient & Canny edge detection, Hough & Radon
% line orientation recovery, and 2D DCT transform coding compaction workflow.

N = 48;
[xx, yy] = meshgrid(1:N, 1:N);

% Synthetic RGB target containing a sharp diagonal bar (x - y = 0 => 45 deg)
bar_mask = double(abs(xx - yy) <= 2.2 & xx >= 8 & xx <= 40);
R = min(max(0.15 + 0.70 * bar_mask + 0.10 * (xx / N), 0), 1);
G = min(max(0.10 + 0.55 * bar_mask + 0.08 * (yy / N), 0), 1);
B = min(max(0.20 + 0.25 * bar_mask, 0), 1);
rgb = cat(3, R, G, B);

% 1. CIE L*a*b* and HSV lossless roundtrips
lab = rgb2lab(rgb);
rgb_from_lab = lab2rgb(lab);
hsv_im = rgb2hsv(rgb);
rgb_from_hsv = hsv2rgb(hsv_im);

out_lab_rt_err = max(abs(rgb(:) - rgb_from_lab(:)));
out_hsv_rt_err = max(abs(rgb(:) - rgb_from_hsv(:)));

% 2. Grayscale conversion, Gaussian smoothing, Sobel gradients & Canny edges
gray = rgb2gray(rgb);
smooth = imgaussfilt(gray, 0.8);
[Gmag, Gdir] = imgradient(smooth, 'sobel');
bw_edge = edge(smooth, 'canny', [0.1, 0.3]);

out_edge_pixels = nnz(bw_edge);
out_max_gmag    = max(Gmag(:));

% 3. Hough & Radon orientation recovery of the 45-degree diagonal bar
% Note: normal to line x - y = 0 is at theta = -45 deg!
[H, theta, rho] = hough(bw_edge);
P = houghpeaks(H, 2, 'Threshold', ceil(0.4 * max(H(:))));
peak_thetas = sort(abs(theta(P(:, 2))));

[R_sino, xp] = radon(bar_mask, 0:5:175);
[~, idx_ang] = max(max(R_sino, [], 1));
angles = 0:5:175;

out_hough_abs_theta = peak_thetas(1);
out_radon_peak_deg  = angles(idx_ang);

% 4. 2D DCT energy compaction (keep top 16x16 low-frequency block of 48x48)
C = dct2(smooth);
C_trunc = zeros(size(C));
C_trunc(1:16, 1:16) = C(1:16, 1:16);
rec_dct = idct2(C_trunc);

out_parseval_diff = abs(norm(smooth, 'fro')^2 - norm(C, 'fro')^2);
out_dct_energy_frac = norm(C_trunc, 'fro')^2 / norm(C, 'fro')^2;
out_dct_psnr = psnr(rec_dct, smooth);
