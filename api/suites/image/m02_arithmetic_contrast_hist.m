% SPDX-License-Identifier: 0BSD
% Clean-room 5-Axis MATLAB R2025b API conformance probes:
% Image 02 — Image Arithmetic, Contrast Enhancement, Histograms, Thresholding & Tone/Haze Filtering (26 functions).

F = nk_api_fixtures(); %#ok<NASGU>

% Compact deterministic 8x8, 16x16, 32x32, 64x64 and 4x4x4 3D fixtures
[X8, Y8]   = meshgrid(0:7, 0:7);
A8_u8      = uint8(mod(29 * X8 + 17 * Y8 + 15, 256));
B8_u8      = uint8(mod(11 * X8 + 31 * Y8 + 80, 256));
A8_u16     = uint16(A8_u8) * uint16(257);
B8_u16     = uint16(B8_u8) * uint16(257);
A8_i16     = int16(double(A8_u8) * 100 - 12800);
B8_i16     = int16(double(B8_u8) * 100 - 12800);
A8_dbl     = double(A8_u8) / 255.0;
B8_dbl     = double(B8_u8) / 255.0;
A8_sng     = single(A8_dbl);
B8_sng     = single(B8_dbl);
BW8        = A8_u8 > uint8(120);
BW8_b      = B8_u8 > uint8(100);

[X16, Y16] = meshgrid(0:15, 0:15);
I16_u8     = uint8(mod(15 * X16 + 19 * Y16 + 10, 256));
I16b_u8    = uint8(mod(23 * X16 +  7 * Y16 + 40, 256));
I16_u16    = uint16(I16_u8) * uint16(257);
I16_dbl    = double(I16_u8) / 255.0;
I16b_dbl   = double(I16b_u8) / 255.0;
I16_sng    = single(I16_dbl);
RGB8_u8    = cat(3, A8_u8, B8_u8, uint8(255) - A8_u8);
RGB8_dbl   = double(RGB8_u8) / 255.0;
RGB8_sng   = single(RGB8_dbl);

% Indexed 8x8 fixture + 8-color map
cmap8 = [0.05, 0.05, 0.10; 0.80, 0.20, 0.15; 0.15, 0.75, 0.25; 0.20, 0.30, 0.85; ...
         0.85, 0.75, 0.15; 0.75, 0.20, 0.75; 0.20, 0.80, 0.80; 0.95, 0.95, 0.90];
Xind8_u8 = uint8(mod(X8 + 2 * Y8, 8));

% 4x4x4 3D volume fixtures for N-D contrast & thresholding
V4_u8  = uint8(reshape(round(linspace(10, 245, 64)), 4, 4, 4));
V4b_u8 = uint8(reshape(mod((1:64) * 37 + 19, 256), 4, 4, 4));
V4_dbl = double(V4_u8) / 255.0;
V4b_dbl = double(V4b_u8) / 255.0;

% 32x32 & 64x64 multi-scale fixtures (adapthisteq, tonemap, locallapfilt, imreducehaze)
[X32, Y32] = meshgrid(linspace(0, 1, 32), linspace(0, 1, 32));
I32_dbl    = 0.55 * X32 + 0.35 * Y32 + 0.10 * (sin(6 * X32) .* cos(6 * Y32) * 0.5 + 0.5);
I32_sng    = single(I32_dbl);
I32_u8     = im2uint8(I32_dbl);
I32_u16    = im2uint16(I32_dbl);
RGB32_sng  = single(cat(3, I32_dbl, 0.8 * Y32 + 0.2 * X32, 0.5 * (1 - X32) + 0.5 * Y32));
RGB32_u8   = im2uint8(RGB32_sng);
HDR32_sng  = single(cat(3, exp(2.2 * X32) - 0.9, exp(1.8 * Y32) - 0.8, 0.4 + 2.5 * X32 .* Y32));
HDR32_dbl  = double(HDR32_sng);

[X64, Y64] = meshgrid(linspace(0, 1, 64), linspace(0, 1, 64));
RGB64_dbl  = cat(3, 0.35 + 0.50 * X64, 0.40 + 0.45 * Y64, 0.45 + 0.40 * (0.5 * X64 + 0.5 * Y64));
RGB64_u8   = im2uint8(RGB64_dbl);
I64_u8     = im2uint8(0.35 + 0.55 * (0.6 * X64 + 0.4 * Y64));

sub4_2d = @(A) {class(A), size(A), A(1:4:end, 1:4:end)};
sub8_3d = @(A) {class(A), size(A), A(1:8:end, 1:8:end, :)};

%% ========================================================================
%% imadd, imsubtract, immultiply, imdivide, imabsdiff, imcomplement
%% ========================================================================
nk_probe('imadd', 'A', 'u8_sat',           1, @() imadd(A8_u8(1:4, 1:4), B8_u8(1:4, 1:4)));
nk_probe('imadd', 'A', 'u8_scalar',        1, @() imadd(A8_u8(1:4, 1:4), 60));
nk_probe('imadd', 'B', 'out_uint16',       1, @() imadd(A8_u8(1:4, 1:4), B8_u8(1:4, 1:4), 'uint16'));
nk_probe('imadd', 'B', 'out_dbl_str',      1, @() imadd(A8_u8(1:4, 1:4), B8_u8(1:4, 1:4), "double"));
nk_probe('imadd', 'D', 'types_bundle',     1, @() {imadd(A8_dbl(1:3, 1:3), B8_dbl(1:3, 1:3)), imadd(A8_sng(1:3, 1:3), B8_sng(1:3, 1:3)), imadd(A8_i16(1:3, 1:3), B8_i16(1:3, 1:3))}, 1e-6);
nk_probe_err('imadd', 'E', 'sz_mismatch',  1, @() imadd(A8_u8, A8_u8(1:4, 1:4)));

nk_probe('imsubtract', 'A', 'u8_sat0',     1, @() imsubtract(A8_u8(1:4, 1:4), B8_u8(1:4, 1:4)));
nk_probe('imsubtract', 'A', 'u8_scalar',   1, @() imsubtract(A8_u8(1:4, 1:4), 75));
nk_probe('imsubtract', 'D', 'types_bundle',1, @() {imsubtract(A8_dbl(1:3, 1:3), B8_dbl(1:3, 1:3)), imsubtract(A8_u16(1:3, 1:3), B8_u16(1:3, 1:3)), imsubtract(A8_i16(1:3, 1:3), B8_i16(1:3, 1:3))}, 1e-11);
nk_probe_err('imsubtract', 'E', 'cls_err', 1, @() imsubtract(A8_u8, A8_dbl));

nk_probe('immultiply', 'A', 'u8_pair',     1, @() immultiply(A8_u8(1:4, 1:4), B8_u8(1:4, 1:4)));
nk_probe('immultiply', 'A', 'u8_frac',     1, @() immultiply(A8_u8(1:4, 1:4), 0.35));
nk_probe('immultiply', 'A', 'mask_log_u8', 1, @() immultiply(BW8(1:4, 1:4), A8_u8(1:4, 1:4)));
nk_probe('immultiply', 'D', 'dbl_sng_log', 1, @() {immultiply(A8_dbl(1:3, 1:3), B8_dbl(1:3, 1:3)), immultiply(A8_sng(1:3, 1:3), B8_sng(1:3, 1:3)), immultiply(BW8(1:3, 1:3), BW8_b(1:3, 1:3))}, 1e-6);
nk_probe_err('immultiply', 'E', 'sz_err',  1, @() immultiply(A8_u8, A8_u8(1:3, 1:3)));

nk_probe('imdivide', 'A', 'u8_pair',       1, @() imdivide(A8_u8(1:4, 1:4), max(B8_u8(1:4, 1:4), uint8(1))));
nk_probe('imdivide', 'A', 'u8_scalar',     1, @() imdivide(A8_u8(1:4, 1:4), 3.0));
nk_probe('imdivide', 'D', 'div_by_zero_u8',1, @() imdivide(uint8([0, 50, 200]), uint8([0, 0, 4])));
nk_probe('imdivide', 'D', 'dbl_u16',       1, @() {imdivide(A8_dbl(1:3, 1:3), B8_dbl(1:3, 1:3) + 0.1), imdivide(A8_u16(1:3, 1:3), max(B8_u16(1:3, 1:3), uint16(1)))}, 1e-11);
nk_probe_err('imdivide', 'E', 'cls_err',   1, @() imdivide(A8_u8, A8_dbl));

nk_probe('imabsdiff', 'A', 'u8_pair',      1, @() imabsdiff(A8_u8(1:4, 1:4), B8_u8(1:4, 1:4)));
nk_probe('imabsdiff', 'D', 'types_bundle', 1, @() {imabsdiff(A8_dbl(1:3, 1:3), B8_dbl(1:3, 1:3)), imabsdiff(A8_u16(1:3, 1:3), B8_u16(1:3, 1:3)), imabsdiff(A8_i16(1:3, 1:3), B8_i16(1:3, 1:3)), imabsdiff(BW8(1:3, 1:3), BW8_b(1:3, 1:3))}, 1e-11);
nk_probe_err('imabsdiff', 'E', 'cls_err',  1, @() imabsdiff(A8_u8, A8_u16));

nk_probe('imcomplement', 'A', 'u8_and_rgb',1, @() {imcomplement(A8_u8(1:4, 1:4)), imcomplement(RGB8_u8(1:3, 1:3, :))});
nk_probe('imcomplement', 'D', 'types_all', 1, @() {imcomplement(BW8(1:4, 1:4)), imcomplement(A8_dbl(1:3, 1:3)), imcomplement(A8_sng(1:3, 1:3)), imcomplement(A8_u16(1:3, 1:3)), imcomplement(A8_i16(1:3, 1:3))}, 1e-6);
nk_probe_err('imcomplement', 'E', 'no_in', 1, @() imcomplement());

%% ========================================================================
%% imlincomb, imapplymatrix
%% ========================================================================
nk_probe('imlincomb', 'A', 'two_u8',       1, @() imlincomb(0.4, A8_u8(1:4, 1:4), 0.6, B8_u8(1:4, 1:4)));
nk_probe('imlincomb', 'A', 'two_plus_bias',1, @() imlincomb(1.2, A8_u8(1:4, 1:4), -0.5, B8_u8(1:4, 1:4), 25.0));
nk_probe('imlincomb', 'B', 'out_double',   1, @() imlincomb(0.5, A8_u8(1:4, 1:4), 0.5, B8_u8(1:4, 1:4), 'double'), 1e-11);
nk_probe('imlincomb', 'B', 'out_i16_str',  1, @() imlincomb(1.0, A8_u8(1:4, 1:4), -1.0, B8_u8(1:4, 1:4), "int16"));
nk_probe_err('imlincomb', 'E', 'bad_cls',  1, @() imlincomb(1.0, A8_u8(1:4, 1:4), 'bad_type'));

nk_probe('imapplymatrix', 'A', 'rgb_to_1ch', 1, @() imapplymatrix([0.299, 0.587, 0.114], RGB8_u8(1:4, 1:4, :)));
nk_probe('imapplymatrix', 'A', 'rgb_3x3_c',  1, @() imapplymatrix([0.8, 0.1, 0.1; 0.1, 0.8, 0.1; 0.1, 0.1, 0.8], RGB8_u8(1:4, 1:4, :), [10, -5, 15]));
nk_probe('imapplymatrix', 'B', 'out_dbl_sng',1, @() {imapplymatrix([0.5, 0.3, 0.2], RGB8_u8(1:3, 1:3, :), 5.0, 'double'), imapplymatrix([0.5, 0.3, 0.2], RGB8_u8(1:3, 1:3, :), "single")}, 1e-5);
nk_probe_err('imapplymatrix', 'E', 'bad_m',  1, @() imapplymatrix([1, 2], RGB8_u8));

%% ========================================================================
%% imadjust, imadjustn, stretchlim
%% ========================================================================
nk_probe('imadjust', 'A', 'auto_u8',       1, @() imadjust(A8_u8));
nk_probe('imadjust', 'A', 'gamma_bounds',  1, @() imadjust(A8_dbl, [0.15, 0.85], [0.05, 0.95], 1.4), 1e-10);
nk_probe('imadjust', 'A', 'rgb_per_ch',    1, @() imadjust(RGB8_u8(1:4, 1:4, :), [0.1, 0.05, 0.0; 0.9, 0.85, 0.95], []));
nk_probe('imadjust', 'A', 'cmap_adjust',   1, @() imadjust(cmap8, [0.1, 0.9], [0.0, 1.0], 0.8), 1e-10);
nk_probe('imadjust', 'D', 'u16_sng',       1, @() {imadjust(A8_u16(1:4, 1:4), [0.2, 0.8], []), imadjust(A8_sng(1:4, 1:4), [0.2, 0.8], [])}, 1e-6);
nk_probe_err('imadjust', 'E', 'bad_range', 1, @() imadjust(A8_dbl, [-0.5, 1.5]));

nk_probe('imadjustn', 'A', 'vol_auto_u8',  1, @() imadjustn(V4_u8));
nk_probe('imadjustn', 'A', 'vol_gamma_dbl',1, @() imadjustn(V4_dbl, [0.1, 0.9], [0.05, 0.95], 1.3), 1e-10);
nk_probe('imadjustn', 'D', 'vol_sng_u16',  1, @() {imadjustn(single(V4_dbl), [0.2, 0.8]), imadjustn(uint16(V4_u8) * uint16(257), [0.2, 0.8])}, 1e-6);
nk_probe_err('imadjustn', 'E', 'bad_lim',  1, @() imadjustn(V4_dbl, [0.9, 0.1]));

nk_probe('stretchlim', 'A', 'gray_default',1, @() stretchlim(I16_u8), 1e-10);
nk_probe('stretchlim', 'A', 'gray_tol',    1, @() stretchlim(I16_dbl, [0.05, 0.95]), 1e-10);
nk_probe('stretchlim', 'A', 'rgb_3ch',     1, @() stretchlim(RGB8_u8, 0.05), 1e-10);
nk_probe_err('stretchlim', 'E', 'bad_tol', 1, @() stretchlim(I16_u8, -0.1));

%% ========================================================================
%% histeq, adapthisteq, imhist, imhistmatch, imhistmatchn
%% ========================================================================
nk_probe('histeq', 'A', 'u8_n16',          1, @() histeq(A8_u8, 16));
nk_probe('histeq', 'A', 'target_hgram',    1, @() histeq(A8_u8, [1, 2, 4, 8, 8, 4, 2, 1]));
nk_probe('histeq', 'A', 'ind_cmap',        1, @() histeq(Xind8_u8, cmap8), 1e-10);
nk_probe('histeq', 'C', 'two_out_T',       2, @() histeq(A8_dbl, 16), 1e-10);
nk_probe_err('histeq', 'E', 'n_lt2',       1, @() histeq(A8_u8, 1));

nk_probe('adapthisteq', 'A', 'u8_def32',   1, @() sub4_2d(adapthisteq(I32_u8)));
nk_probe('adapthisteq', 'B', 'tiles2x2_u8',1, @() adapthisteq(I16_u8, 'NumTiles', [2, 2], 'ClipLimit', 0.03, 'NBins', 64));
nk_probe('adapthisteq', 'B', 'rayleigh_nv',1, @() sub4_2d(adapthisteq(I32_dbl, 'NumTiles', [4, 4], 'Distribution', 'rayleigh', 'Alpha', 0.5, 'Range', 'full')), 1e-8);
nk_probe('adapthisteq', 'B', 'exp_str_nv', 1, @() sub4_2d(adapthisteq(I32_sng, "NumTiles", [4, 4], "Distribution", "exponential", "Range", "original")), 1e-5);
nk_probe_err('adapthisteq', 'E', 'bad_tiles', 1, @() adapthisteq(I16_u8, 'NumTiles', [1, 2]));

nk_probe('imhist', 'A', 'u8_n16_1out',     1, @() imhist(I16_u8, 16));
nk_probe('imhist', 'A', 'ind_cmap',        1, @() imhist(Xind8_u8, cmap8));
nk_probe('imhist', 'C', 'dbl_n8_2out',     2, @() imhist(I16_dbl, 8), 1e-11);
nk_probe('imhist', 'C', 'bw_2out',         2, @() imhist(BW8), 1e-11);
nk_probe('imhist', 'D', 'u8_full256_sum',  1, @() [numel(imhist(I16_u8)), sum(imhist(I16_u8))]);
nk_probe_err('imhist', 'E', 'neg_bins',    1, @() imhist(I16_u8, -5));

nk_probe('imhistmatch', 'A', 'u8_gray',    1, @() imhistmatch(A8_u8, B8_u8, 32));
nk_probe('imhistmatch', 'A', 'rgb_u8',     1, @() imhistmatch(RGB8_u8(1:4, 1:4, :), RGB8_u8(5:8, 5:8, :), 32));
nk_probe('imhistmatch', 'B', 'poly_str',   1, @() imhistmatch(A8_dbl, B8_dbl, 32, "Method", "polynomial"), 1e-8);
nk_probe('imhistmatch', 'C', 'two_out_hg', 2, @() imhistmatch(A8_u8, B8_u8, 16));
nk_probe_err('imhistmatch', 'E', 'bad_mth',1, @() imhistmatch(A8_u8, B8_u8, 'Method', 'invalid_mth'));

nk_probe('imhistmatchn', 'A', 'vol_u8_16', 1, @() imhistmatchn(V4_u8, V4b_u8, 16));
nk_probe('imhistmatchn', 'D', 'vol_dbl_sng', 1, @() {imhistmatchn(V4_dbl, V4b_dbl, 16), imhistmatchn(single(V4_dbl), single(V4b_dbl), 16)}, 1e-6);
nk_probe_err('imhistmatchn', 'E', 'zero_b',1, @() imhistmatchn(V4_u8, V4b_u8, 0));

%% ========================================================================
%% imbinarize, otsuthresh, graythresh, adaptthresh, multithresh, imquantize
%% ========================================================================
nk_probe('imbinarize', 'A', 'u8_otsu_def', 1, @() imbinarize(A8_u8));
nk_probe('imbinarize', 'A', 'dbl_thresh',  1, @() imbinarize(A8_dbl, 0.45));
nk_probe('imbinarize', 'A', 'vol3d_u8',    1, @() imbinarize(V4_u8));
nk_probe('imbinarize', 'B', 'adapt_dark',  1, @() imbinarize(I16_u8, 'adaptive', 'ForegroundPolarity', 'dark', 'Sensitivity', 0.55));
nk_probe('imbinarize', 'B', 'global_str',  1, @() imbinarize(I16_dbl, "global"));
nk_probe_err('imbinarize', 'E', 'bad_mth', 1, @() imbinarize(A8_u8, 'bad_method'));

nk_probe('otsuthresh', 'A', 'hist_1out',   1, @() otsuthresh([10, 40, 25, 5, 3, 20, 50, 15]), 1e-10);
nk_probe('otsuthresh', 'C', 'hist_2out_em',2, @() otsuthresh(imhist(I16_u8, 16)), 1e-10);
nk_probe_err('otsuthresh', 'E', 'neg_cnt', 1, @() otsuthresh([10, -5, 20]));

nk_probe('graythresh', 'A', 'u8_1out',     1, @() graythresh(I16_u8), 1e-10);
nk_probe('graythresh', 'C', 'dbl_2out_em', 2, @() graythresh(I16_dbl), 1e-10);
nk_probe('graythresh', 'D', 'u16_sng_vol', 1, @() [graythresh(I16_u16), double(graythresh(I16_sng)), graythresh(V4_u8)], 1e-6);
nk_probe_err('graythresh', 'E', 'no_args', 1, @() graythresh());

nk_probe('adaptthresh', 'A', 'u8_def',     1, @() adaptthresh(I16_u8), 1e-10);
nk_probe('adaptthresh', 'A', 'vol3d_u8',   1, @() adaptthresh(V4_u8, 0.5, 'NeighborhoodSize', [3, 3, 3]), 1e-10);
nk_probe('adaptthresh', 'B', 'med_dark',   1, @() adaptthresh(I16_dbl, 0.55, 'ForegroundPolarity', 'dark', 'Statistic', 'median', 'NeighborhoodSize', 5), 1e-10);
nk_probe('adaptthresh', 'B', 'gauss_str',  1, @() adaptthresh(I16_u8, 0.45, "Statistic", "gaussian", "NeighborhoodSize", [5, 5]), 1e-10);
nk_probe_err('adaptthresh', 'E', 'even_nh',1, @() adaptthresh(I16_u8, 0.5, 'NeighborhoodSize', 4));

nk_probe('multithresh', 'A', 'u8_n1_n3',   1, @() {multithresh(I16_u8), multithresh(I16_u8, 3)});
nk_probe('multithresh', 'C', 'dbl_n2_2out',2, @() multithresh(I16_dbl, 2), 1e-10);
nk_probe('multithresh', 'D', 'vol3d_u8',   1, @() multithresh(V4_u8, 2));
nk_probe_err('multithresh', 'E', 'n_gt20', 1, @() multithresh(I16_u8, 25));

nk_probe('imquantize', 'A', 'u8_levels',   1, @() imquantize(A8_u8, [64, 160]));
nk_probe('imquantize', 'A', 'custom_vals', 1, @() imquantize(A8_dbl, [0.3, 0.7], [-1.0, 0.0, 1.0]), 1e-11);
nk_probe('imquantize', 'C', 'two_out_idx', 2, @() imquantize(A8_u8, [80, 180], uint8([0, 128, 255])));
nk_probe_err('imquantize', 'E', 'bad_vlen',1, @() imquantize(A8_u8, [64, 160], [1, 2]));

%% ========================================================================
%% tonemap, locallapfilt, imflatfield, imreducehaze
%% ========================================================================
nk_probe('tonemap', 'A', 'hdr_sng_def',    1, @() sub8_3d(tonemap(HDR32_sng)));
nk_probe('tonemap', 'B', 'hdr_dbl_nv',     1, @() sub8_3d(tonemap(HDR32_dbl, 'AdjustLightness', [0.1, 0.95], 'AdjustSaturation', 1.4, 'NumberOfTiles', [2, 2])));
nk_probe_err('tonemap', 'E', 'no_args',    1, @() tonemap());

nk_probe('locallapfilt', 'A', 'sng_gray',  1, @() sub4_2d(locallapfilt(I32_sng, 0.3, 0.5)), 1e-5);
nk_probe('locallapfilt', 'A', 'u8_beta',   1, @() sub4_2d(locallapfilt(I32_u8, 0.3, 0.5, 1.2)));
nk_probe('locallapfilt', 'B', 'rgb_lum_sep', 1, @() {sub8_3d(locallapfilt(RGB32_u8, 0.3, 0.8, 'ColorMode', 'luminance', 'NumIntensityLevels', 16)), sub8_3d(locallapfilt(RGB32_sng, 0.3, 0.8, "ColorMode", "separate", "NumIntensityLevels", 16))}, 1e-4);
nk_probe('locallapfilt', 'D', 'u16_gray',  1, @() sub4_2d(locallapfilt(I32_u16, 0.3, 1.5, 'NumIntensityLevels', 16)));
nk_probe_err('locallapfilt', 'E', 'bad_cm',1, @() locallapfilt(RGB32_u8, 0.3, 0.5, 'ColorMode', 'bad_mode'));

nk_probe('imflatfield', 'A', 'gray_u8',    1, @() imflatfield(I16_u8, 2.0));
nk_probe('imflatfield', 'A', 'rgb_dbl',    1, @() imflatfield(RGB8_dbl, [1.5, 2.5]), 1e-8);
nk_probe('imflatfield', 'B', 'filtsz_nv',  1, @() imflatfield(I16_sng, 2.0, "FilterSize", 7), 1e-5);
nk_probe_err('imflatfield', 'E', 'neg_sig',1, @() imflatfield(I16_u8, -1.0));

nk_probe('imreducehaze', 'A', 'rgb64_u8',  1, @() sub8_3d(imreducehaze(RGB64_u8)));
nk_probe('imreducehaze', 'A', 'gray64_u8', 1, @() {class(imreducehaze(I64_u8)), size(imreducehaze(I64_u8))});
nk_probe('imreducehaze', 'B', 'simple_nv', 1, @() sub8_3d(imreducehaze(RGB64_dbl, 'Method', 'simpledcp', 'ContrastEnhancement', 'none')), 1e-5);
nk_probe('imreducehaze', 'B', 'approx_str',1, @() sub8_3d(imreducehaze(RGB64_u8, 0.8, "Method", "approxdcp", "ContrastEnhancement", "boost")));
nk_probe('imreducehaze', 'C', 'two_out_T', 2, @() h_imreducehaze_2out(RGB64_dbl), 1e-5);
nk_probe_err('imreducehaze', 'E', 'bad_amt', 1, @() imreducehaze(RGB64_u8, 1.5));

%% ========================================================================
%% Local helpers
%% ========================================================================
function [j_sub, t_sub] = h_imreducehaze_2out(img)
    [J, T] = imreducehaze(img, 0.75, 'Method', 'approxdcp');
    j_sub = J(1:16:end, 1:16:end, :);
    t_sub = T(1:16:end, 1:16:end);
end
