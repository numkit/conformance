% SPDX-License-Identifier: 0BSD
% @bench: true
% @tol: 1e-7
% @tags: workflow, image, medfilt2, imtophat, imbinarize, imfill, bwdist, watershed, regionprops
% Complete morphological segmentation & watershed separation workflow on a
% synthetic scene with uneven background illumination, impulse outliers, an
% interior hole, and two touching circular particles.

[xx, yy] = meshgrid(1:64, 1:64);

% Two overlapping discs + one isolated square with an interior hole
disc1 = ((xx - 20).^2 + (yy - 24).^2) <= 9^2;
disc2 = ((xx - 33).^2 + (yy - 24).^2) <= 9^2;
box3  = (xx >= 44 & xx <= 57 & yy >= 42 & yy <= 55);
hole3 = (xx >= 48 & xx <= 53 & yy >= 46 & yy <= 51);
fg_true = (disc1 | disc2 | (box3 & ~hole3));

% Uneven illumination ramp + foreground + isolated salt/pepper outliers
bg_ramp = 0.12 + 0.22 * (xx / 64) + 0.14 * (yy / 64);
img_raw = bg_ramp + 0.52 * double(fg_true);
img_raw(5, 5)   = 1.0; % salt outlier
img_raw(20, 24) = 0.0; % pepper outlier inside disc1
img_u8 = im2uint8(min(max(img_raw, 0), 1));

% 1. Impulse denoising + morphological top-hat background leveling
img_med = medfilt2(img_u8, [3, 3], 'symmetric');
se_bg   = strel('disk', 13, 0);
img_th  = imtophat(img_med, se_bg);

% 2. Otsu binarization, border cleanup & interior hole filling
[cnts, ~] = imhist(img_th, 256);
thr = otsuthresh(cnts);
bw0 = imbinarize(img_th, thr);
bw_clean = bwareaopen(imclearborder(bw0), 15);
bw_filled = imfill(bw_clean, 'holes');

% Before watershed: touching discs form 1 component + square forms 1 -> 2 components
cc_before = bwconncomp(bw_filled);
out_comp_before = cc_before.NumObjects;

% 3. Distance-transform + h-minima marker watershed separates the touching discs into 3 objects!
D = -bwdist(~bw_filled);
D_mod = imhmin(D, 1.5);
D_mod(~bw_filled) = -Inf;
L_ws = watershed(D_mod);
bw_seg = bw_filled & (L_ws > 0);

cc_after = bwconncomp(bw_seg);
props = regionprops(cc_after, 'Area', 'Centroid');
areas = sort([props.Area]);

out_comp_after = cc_after.NumObjects;
out_areas      = areas;
out_med_psnr   = psnr(im2double(img_med), min(max(bg_ramp + 0.52 * double(fg_true), 0), 1));
out_med_ssim   = ssim(im2double(img_med), min(max(bg_ramp + 0.52 * double(fg_true), 0), 1));
