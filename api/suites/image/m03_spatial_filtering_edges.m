% SPDX-License-Identifier: 0BSD
% Clean-room 5-Axis MATLAB R2025b API conformance probes:
% Image 03 — 2D/3D Spatial, Nonlinear, Edge-Preserving, Gabor, Integral, FIR & Deblurring Filters + Edges/Corners (52 functions).

F = nk_api_fixtures(); %#ok<NASGU>

% Compact deterministic 8x8, 16x16, 32x32 2D and 5x5x5 3D image fixtures
[X8, Y8]   = meshgrid(0:7, 0:7);
A8_u8      = uint8(mod(29 * X8 + 13 * Y8 + 20, 256));
A8_dbl     = double(A8_u8) / 255.0;
A8_sng     = single(A8_dbl);
A8_u16     = uint16(A8_u8) * uint16(257);
Xind8_dbl  = double(mod(X8 + 2 * Y8, 8)) + 1.0;
BW8        = false(8, 8);
BW8(2:6, 3:6) = true;
RGB8_u8    = cat(3, A8_u8, uint8(255) - A8_u8, uint8(mod(11 * X8 + 23 * Y8 + 40, 256)));
RGB8_dbl   = double(RGB8_u8) / 255.0;

% 16x16 grayscale image with crisp edges + corner features
I16_u8 = uint8(30) * ones(16, 16, 'uint8');
I16_u8(4:12, 4:12) = uint8(210);
I16_u8(7:10, 7:10) = uint8(90);
[X16, Y16] = meshgrid(0:15, 0:15);
I16_u8     = I16_u8 + uint8(mod(5 * X16 + 3 * Y16, 20));
I16_dbl    = double(I16_u8) / 255.0;
I16_sng    = single(I16_dbl);
I16b_dbl   = 0.7 * I16_dbl + 0.3 * (double(X16) / 15.0);

% 32x32 grayscale for default-window imnlmfilt & multiscale fibermetric
[X32, Y32] = meshgrid(linspace(0, 1, 32), linspace(0, 1, 32));
I32_dbl    = 0.25 + 0.45 * exp(-((X32 - 0.5).^2) / 0.02) + 0.15 * sin(8 * Y32);
I32_u8     = im2uint8(I32_dbl);
sub4_2d    = @(A) {class(A), size(A), A(1:4:end, 1:4:end)};

% 5x5x5 3D volume fixture
V5_u8      = uint8(reshape(mod((1:125) * 37 + 17, 256), 5, 5, 5));
V5_dbl     = double(V5_u8) / 255.0;
V5_sng     = single(V5_dbl);

% Small filter kernels & 2D FIR / PSF design inputs
h_avg3 = ones(3, 3) / 9.0;
h_asym = [1, 2, -1; 0, 3, 1; -2, 0, 2] / 6.0;
psf3   = [0.05, 0.10, 0.05; 0.10, 0.40, 0.10; 0.05, 0.10, 0.05];
I16_blur = imfilter(I16_dbl, psf3, 'circular');
Hd5    = [0, 0, 0, 0, 0; 0, 0.5, 1, 0.5, 0; 0, 1, 1, 1, 0; 0, 0.5, 1, 0.5, 0; 0, 0, 0, 0, 0];
w5     = 0.54 - 0.46 * cos(2 * pi * (0:4)' / 4);
b1d_5  = [0.05, 0.25, 0.40, 0.25, 0.05];

%% ========================================================================
%% imfilter, fspecial, fspecial3
%% ========================================================================
nk_probe('imfilter', 'A', 'u8_corr_def',   1, @() imfilter(A8_u8(1:5, 1:5), h_asym));
nk_probe('imfilter', 'A', 'rgb_and_3d',    1, @() {imfilter(RGB8_u8(1:4, 1:4, :), h_avg3, 'replicate'), imfilter(V5_dbl(1:4, 1:4, 1:4), ones(3, 3, 3) / 27.0, 'symmetric')}, 1e-11);
nk_probe('imfilter', 'B', 'conv_full_sym', 1, @() imfilter(A8_dbl(1:4, 1:4), h_asym, 'symmetric', 'full', 'conv'), 1e-11);
nk_probe('imfilter', 'B', 'circ_str',      1, @() imfilter(A8_dbl(1:4, 1:4), h_asym, "circular", "same", "corr"), 1e-11);
nk_probe('imfilter', 'D', 'sng_u16_log',   1, @() {imfilter(A8_sng(1:4, 1:4), h_avg3), imfilter(A8_u16(1:4, 1:4), h_avg3), imfilter(BW8(1:5, 1:5), [0, 1, 0; 1, 1, 1; 0, 1, 0])}, 1e-6);
nk_probe_err('imfilter', 'E', 'bad_opt',   1, @() imfilter(A8_u8, h_avg3, 'bad_boundary_flag'));

nk_probe('fspecial', 'A', 'avg_disk_gaus', 1, @() {fspecial('average', [3, 4]), fspecial('disk', 2), fspecial('gaussian', [5, 5], 1.1)}, 1e-11);
nk_probe('fspecial', 'B', 'lap_log_mot',   1, @() {fspecial('laplacian', 0.3), fspecial('log', [5, 5], 0.8), fspecial('motion', 5, 30)}, 1e-10);
nk_probe('fspecial', 'B', 'sob_pre_unsh',  1, @() {fspecial('sobel'), fspecial('prewitt'), fspecial("unsharp", 0.4)}, 1e-11);
nk_probe_err('fspecial', 'E', 'bad_type',  1, @() fspecial('unknown_kernel'));

nk_probe('fspecial3', 'A', 'avg_ell_gaus', 1, @() {fspecial3('average', [3, 3, 3]), fspecial3('ellipsoid', [3, 5, 3]), fspecial3('gaussian', [3, 3, 3], 0.8)}, 1e-10);
nk_probe('fspecial3', 'B', 'lap_log_sob',  1, @() {fspecial3('laplacian', 0.2, 0.3), fspecial3('log', [3, 3, 3], 0.7), fspecial3('prewitt', 'X'), fspecial3("sobel", "Z")}, 1e-10);
nk_probe_err('fspecial3', 'E', 'bad_type', 1, @() fspecial3('unknown_3d'));

%% ========================================================================
%% imgaussfilt, imgaussfilt3, imboxfilt, imboxfilt3
%% ========================================================================
nk_probe('imgaussfilt', 'A', 'u8_def',     1, @() imgaussfilt(A8_u8(1:5, 1:5)));
nk_probe('imgaussfilt', 'A', 'aniso_rgb',  1, @() imgaussfilt(RGB8_dbl(1:4, 1:4, :), [0.8, 1.4]), 1e-10);
nk_probe('imgaussfilt', 'B', 'sym_spat',   1, @() imgaussfilt(A8_dbl(1:5, 1:5), 1.0, 'FilterSize', 5, 'Padding', 'symmetric', 'FilterDomain', 'spatial'), 1e-10);
nk_probe('imgaussfilt', 'B', 'circ_freq',  1, @() imgaussfilt(A8_dbl(1:5, 1:5), 1.0, "Padding", "circular", "FilterDomain", "frequency"), 1e-10);
nk_probe_err('imgaussfilt', 'E', 'neg_sig',1, @() imgaussfilt(A8_u8, -0.5));

nk_probe('imgaussfilt3', 'A', 'u8_def',    1, @() imgaussfilt3(V5_u8(1:4, 1:4, 1:4)));
nk_probe('imgaussfilt3', 'A', 'aniso_dbl', 1, @() imgaussfilt3(V5_dbl(1:4, 1:4, 1:4), [0.6, 0.9, 1.2]), 1e-10);
nk_probe('imgaussfilt3', 'B', 'sym_spat',  1, @() imgaussfilt3(V5_sng(1:4, 1:4, 1:4), 0.8, 'FilterSize', [3, 3, 3], 'Padding', 'symmetric', 'FilterDomain', 'spatial'), 1e-5);
nk_probe('imgaussfilt3', 'B', 'circ_freq', 1, @() imgaussfilt3(V5_dbl(1:4, 1:4, 1:4), 0.8, "Padding", "circular", "FilterDomain", "frequency"), 1e-10);
nk_probe_err('imgaussfilt3', 'E', 'sig0',  1, @() imgaussfilt3(V5_u8, 0));

nk_probe('imboxfilt', 'A', 'u8_def_rect',  1, @() {imboxfilt(A8_u8(1:5, 1:5)), imboxfilt(A8_dbl(1:5, 1:5), [3, 5])}, 1e-10);
nk_probe('imboxfilt', 'B', 'pad_norm_nv',  1, @() imboxfilt(A8_dbl(1:5, 1:5), 3, 'Padding', 'symmetric', 'NormalizationFactor', 1.0), 1e-10);
nk_probe('imboxfilt', 'B', 'circ_str',     1, @() imboxfilt(RGB8_u8(1:4, 1:4, :), 3, "Padding", "circular"));
nk_probe_err('imboxfilt', 'E', 'even_sz',  1, @() imboxfilt(A8_u8, 4));

nk_probe('imboxfilt3', 'A', 'u8_and_dbl',  1, @() {imboxfilt3(V5_u8(1:4, 1:4, 1:4)), imboxfilt3(V5_dbl(1:4, 1:4, 1:4), [3, 3, 3])}, 1e-10);
nk_probe('imboxfilt3', 'B', 'sym_norm_nv', 1, @() imboxfilt3(V5_dbl(1:4, 1:4, 1:4), 3, "Padding", "symmetric", "NormalizationFactor", 1.0), 1e-10);
nk_probe_err('imboxfilt3', 'E', 'even_sz', 1, @() imboxfilt3(V5_u8, [2, 3, 3]));

%% ========================================================================
%% medfilt2, medfilt3, ordfilt2, modefilt, wiener2, stdfilt, entropyfilt, rangefilt
%% ========================================================================
nk_probe('medfilt2', 'A', 'u8_def_rect',   1, @() {medfilt2(A8_u8(1:5, 1:5)), medfilt2(A8_dbl(1:5, 1:5), [3, 5])}, 1e-11);
nk_probe('medfilt2', 'B', 'sym_idx_flags', 1, @() {medfilt2(A8_u8(1:5, 1:5), [3, 3], 'symmetric'), medfilt2(Xind8_dbl(1:5, 1:5), 'indexed', [3, 3]), medfilt2(A8_u8(1:5, 1:5), "zeros")});
nk_probe_err('medfilt2', 'E', 'bad_3d',    1, @() medfilt2(V5_u8));

nk_probe('medfilt3', 'A', 'vol_u8_def',    1, @() medfilt3(V5_u8(1:4, 1:4, 1:4)));
nk_probe('medfilt3', 'B', 'rep_zeros_str', 1, @() {medfilt3(V5_dbl(1:4, 1:4, 1:4), [3, 3, 3], 'replicate'), medfilt3(V5_u8(1:4, 1:4, 1:4), [3, 3, 3], "zeros")}, 1e-11);
nk_probe_err('medfilt3', 'E', 'even_win',  1, @() medfilt3(V5_u8, [2, 3, 3]));

nk_probe('ordfilt2', 'A', 'med_and_max',   1, @() {ordfilt2(A8_u8(1:5, 1:5), 5, ones(3, 3)), ordfilt2(A8_dbl(1:5, 1:5), 5, [0, 1, 0; 1, 1, 1; 0, 1, 0])}, 1e-11);
nk_probe('ordfilt2', 'B', 'offsets_sym',   1, @() ordfilt2(A8_dbl(1:5, 1:5), 3, [0, 1, 0; 1, 1, 1; 0, 1, 0], [0, 0.1, 0; 0.1, 0, 0.1; 0, 0.1, 0], 'symmetric'), 1e-11);
nk_probe_err('ordfilt2', 'E', 'ord_oob',   1, @() ordfilt2(A8_u8, 10, ones(3, 3)));

nk_probe('modefilt', 'A', 'img2d_vol3d',   1, @() {modefilt(uint8(mod(X8(1:5, 1:5) + Y8(1:5, 1:5), 3))), modefilt(uint8(mod(V5_u8(1:4, 1:4, 1:4), 3)), [3, 3, 3])});
nk_probe('modefilt', 'B', 'rep_zeros_str', 1, @() {modefilt(uint8(mod(X8(1:5, 1:5), 3)), [3, 3], 'replicate'), modefilt(uint8(mod(X8(1:5, 1:5), 3)), [3, 3], "zeros")});
nk_probe_err('modefilt', 'E', 'even_sz',   1, @() modefilt(A8_u8, [4, 4]));

nk_probe('wiener2', 'A', 'dbl_1out_known', 1, @() wiener2(I16_dbl(1:8, 1:8), [3, 3], 0.01), 1e-10);
nk_probe('wiener2', 'C', 'u8_2out_est',    2, @() wiener2(I16_u8(1:8, 1:8), [3, 3]), 1e-10);
nk_probe_err('wiener2', 'E', 'rgb_3d_err', 1, @() wiener2(RGB8_u8));

nk_probe('stdfilt', 'A', 'u8_def_cross',   1, @() {stdfilt(A8_u8(1:5, 1:5)), stdfilt(A8_dbl(1:5, 1:5), [0, 1, 0; 1, 1, 1; 0, 1, 0])}, 1e-10);
nk_probe('stdfilt', 'D', 'vol3d_u8',       1, @() stdfilt(V5_u8(1:4, 1:4, 1:4), true(3, 3, 3)), 1e-10);
nk_probe_err('stdfilt', 'E', 'even_nh',    1, @() stdfilt(A8_u8, true(2, 2)));

nk_probe('entropyfilt', 'A', 'u8_3x3',     1, @() entropyfilt(A8_u8(1:6, 1:6), true(3, 3)), 1e-10);
nk_probe('entropyfilt', 'D', 'dbl_bw',     1, @() {entropyfilt(A8_dbl(1:5, 1:5), true(3, 3)), entropyfilt(BW8(1:5, 1:5), true(3, 3))}, 1e-10);
nk_probe_err('entropyfilt', 'E', 'even_nh',1, @() entropyfilt(A8_u8, true(2, 2)));

nk_probe('rangefilt', 'A', 'u8_def_cross', 1, @() {rangefilt(A8_u8(1:5, 1:5)), rangefilt(A8_dbl(1:5, 1:5), [0, 1, 0; 1, 1, 1; 0, 1, 0])}, 1e-11);
nk_probe('rangefilt', 'D', 'vol3d_sng',    1, @() rangefilt(V5_sng(1:4, 1:4, 1:4), true(3, 3, 3)), 1e-6);
nk_probe_err('rangefilt', 'E', 'even_nh',  1, @() rangefilt(A8_u8, true(2, 2)));

%% ========================================================================
%% imbilatfilt, imguidedfilter, imdiffusefilt, imnlmfilt, imsharpen, fibermetric
%% ========================================================================
nk_probe('imbilatfilt', 'A', 'u8_and_rgb', 1, @() {imbilatfilt(I16_u8), imbilatfilt(RGB8_u8, 200, 1.5, 'NeighborhoodSize', 3)});
nk_probe('imbilatfilt', 'B', 'nh_pad_nv',  1, @() imbilatfilt(I16_dbl(1:8, 1:8), 0.05, 1.5, "NeighborhoodSize", 5, "Padding", "replicate"), 1e-6);
nk_probe_err('imbilatfilt', 'E', 'even_nh',1, @() imbilatfilt(I16_u8, 100, 1.5, 'NeighborhoodSize', 4));

nk_probe('imguidedfilter', 'A', 'self_u8', 1, @() imguidedfilter(I16_u8(1:8, 1:8)));
nk_probe('imguidedfilter', 'B', 'guide_nv',1, @() imguidedfilter(I16_dbl(1:8, 1:8), I16b_dbl(1:8, 1:8), 'NeighborhoodSize', [3, 3], 'DegreeOfSmoothing', 0.02), 1e-8);
nk_probe_err('imguidedfilter', 'E', 'sz',  1, @() imguidedfilter(I16_u8, A8_u8));

nk_probe('imdiffusefilt', 'A', 'u8_def',   1, @() imdiffusefilt(I16_u8(1:8, 1:8), 'NumberOfIterations', 3));
nk_probe('imdiffusefilt', 'B', 'quad_max', 1, @() imdiffusefilt(I16_dbl(1:8, 1:8), "ConductionMethod", "quadratic", "Connectivity", "maximal", "GradientThreshold", 0.15, "NumberOfIterations", 2), 1e-8);
nk_probe('imdiffusefilt', 'D', 'vol3d_u8', 1, @() imdiffusefilt(V5_u8(1:4, 1:4, 1:4), 'NumberOfIterations', 2, 'ConductionMethod', 'exponential', 'Connectivity', 'minimal'));
nk_probe_err('imdiffusefilt', 'E', 'bad_c',1, @() imdiffusefilt(I16_u8, 'ConductionMethod', 'bad_mth'));

nk_probe('imnlmfilt', 'A', 'u8_def32',     1, @() sub4_2d(imnlmfilt(I32_u8)));
nk_probe('imnlmfilt', 'C', 'dbl_nv_2out',  2, @() imnlmfilt(I32_dbl(1:22, 1:22), 'DegreeOfSmoothing', 0.05, 'SearchWindowSize', 7, 'ComparisonWindowSize', 3), 1e-6);
nk_probe_err('imnlmfilt', 'E', 'even_sw',  1, @() imnlmfilt(I16_u8, 'SearchWindowSize', 6));

nk_probe('imsharpen', 'A', 'u8_def',       1, @() imsharpen(I16_u8(1:8, 1:8)));
nk_probe('imsharpen', 'B', 'rgb_nv_str',   1, @() imsharpen(RGB8_dbl(1:5, 1:5, :), "Radius", 1.2, "Amount", 1.1, "Threshold", 0.05), 1e-8);
nk_probe_err('imsharpen', 'E', 'neg_rad',  1, @() imsharpen(I16_u8, 'Radius', -1.0));

nk_probe('fibermetric', 'A', 'thick4_u8',  1, @() fibermetric(I16_u8(1:10, 1:10), 4), 1e-5);
nk_probe('fibermetric', 'B', 'dark_sens',  1, @() sub4_2d(fibermetric(I32_dbl, [2, 4], "ObjectPolarity", "dark", "StructureSensitivity", 0.08)), 1e-5);
nk_probe_err('fibermetric', 'E', 'bad_pol',1, @() fibermetric(I16_u8, 4, 'ObjectPolarity', 'invalid_pol'));

%% ========================================================================
%% gabor, imgaborfilt & Integral Image / Integral Box Filters
%% ========================================================================
nk_probe('gabor', 'A', 'obj_scalar',       1, @() gabor(4, 45));
nk_probe('gabor', 'A', 'unbox_bank',       1, @() h_unbox_gabor(@() gabor([4, 8], [0, 90])), 1e-10);
nk_probe('gabor', 'B', 'unbox_nv_str',     1, @() h_unbox_gabor(@() gabor(4, 30, "SpatialFrequencyBandwidth", 1.2, "SpatialAspectRatio", 0.6)), 1e-10);
nk_probe_err('gabor', 'E', 'wl_lt2',       1, @() gabor(1, 0));

nk_probe('imgaborfilt', 'A', 'mag_1out',   1, @() imgaborfilt(I16_dbl(1:8, 1:8), 4, 45), 1e-8);
nk_probe('imgaborfilt', 'A', 'bank_obj',   1, @() imgaborfilt(I16_u8(1:8, 1:8), gabor(4, [0, 90])), 1e-5);
nk_probe('imgaborfilt', 'B', 'nv_bw_ar',   1, @() imgaborfilt(I16_sng(1:8, 1:8), 4, 0, "SpatialFrequencyBandwidth", 1.5, "SpatialAspectRatio", 0.7), 1e-4);
nk_probe('imgaborfilt', 'C', 'mag_phs_2out', 2, @() imgaborfilt(I16_dbl(1:8, 1:8), 4, 30), 1e-8);
nk_probe_err('imgaborfilt', 'E', 'wl_lt2', 1, @() imgaborfilt(I16_u8, 1, 0));

nk_probe('integralImage', 'A', 'upright',  1, @() integralImage(A8_u8(1:5, 1:5)));
nk_probe('integralImage', 'B', 'rot_str',  1, @() {integralImage(A8_dbl(1:5, 1:5), 'rotated'), integralImage(A8_u8(1:4, 1:4), "upright")}, 1e-11);
nk_probe_err('integralImage', 'E', 'bad_o',1, @() integralImage(A8_u8, 'diagonal'));

nk_probe('integralImage3', 'A', 'vol_u8',  1, @() integralImage3(V5_u8(1:3, 1:3, 1:3)));
nk_probe('integralImage3', 'D', 'vol_dbl', 1, @() integralImage3(V5_dbl(1:3, 1:3, 1:3)), 1e-11);
nk_probe_err('integralImage3', 'E', 'd4',  1, @() integralImage3(ones(2, 2, 2, 2)));

nk_probe('integralBoxFilter', 'A', 'valid_3x3', 1, @() integralBoxFilter(integralImage(A8_dbl), [3, 3]), 1e-10);
nk_probe('integralBoxFilter', 'B', 'norm_nv',   1, @() integralBoxFilter(integralImage(A8_u8), [3, 5], "NormalizationFactor", 1.0), 1e-10);
nk_probe_err('integralBoxFilter', 'E', 'neg_sz',1, @() integralBoxFilter(integralImage(A8_u8), [-3, 3]));

nk_probe('integralBoxFilter3', 'A', 'valid_3',  1, @() integralBoxFilter3(integralImage3(V5_dbl), [3, 3, 3]), 1e-10);
nk_probe('integralBoxFilter3', 'B', 'norm_nv',  1, @() integralBoxFilter3(integralImage3(V5_u8), [3, 3, 3], 'NormalizationFactor', 1.0), 1e-10);
nk_probe_err('integralBoxFilter3', 'E', 'neg',  1, @() integralBoxFilter3(integralImage3(V5_u8), [-3, 3, 3]));

%% ========================================================================
%% nlfilter, colfilt, im2col, col2im, padarray, bestblk, roifilt2
%% ========================================================================
nk_probe('nlfilter', 'A', 'sliding_mean',  1, @() nlfilter(A8_dbl(1:5, 1:5), [3, 3], @(x) sum(x(:))), 1e-11);
nk_probe('nlfilter', 'B', 'indexed_max',   1, @() nlfilter(Xind8_dbl(1:4, 1:4), 'indexed', [2, 2], @(x) max(x(:))));
nk_probe_err('nlfilter', 'E', 'no_fun',    1, @() nlfilter(A8_dbl(1:4, 1:4), [2, 2]));

nk_probe('colfilt', 'A', 'distinct_flip',  1, @() colfilt(A8_dbl(1:4, 1:4), [2, 2], 'distinct', @(x) flipud(x)), 1e-11);
nk_probe('colfilt', 'B', 'sliding_max',    1, @() colfilt(A8_dbl(1:5, 1:5), [3, 3], 'sliding', @(x) max(x, [], 1)), 1e-11);
nk_probe_err('colfilt', 'E', 'bad_kind',   1, @() colfilt(A8_dbl(1:4, 1:4), [2, 2], 'bad_mode', @(x) sum(x, 1)));

nk_probe('im2col', 'A', 'sliding_def',     1, @() im2col(A8_u8(1:4, 1:4), [2, 3]));
nk_probe('im2col', 'B', 'distinct_idx',    1, @() {im2col(A8_u8(1:4, 1:4), [2, 2], 'distinct'), im2col(Xind8_dbl(1:4, 1:4), 'indexed', [3, 3], 'distinct'), im2col(A8_dbl(1:4, 1:4), [2, 2], "sliding")});
nk_probe_err('im2col', 'E', 'bad_flag',    1, @() im2col(A8_u8(1:4, 1:4), [2, 2], 'bad_blk'));

nk_probe('col2im', 'A', 'sliding_vec',     1, @() col2im(1:9, [2, 2], [4, 4], 'sliding'));
nk_probe('col2im', 'B', 'distinct_rt',     1, @() col2im(im2col(A8_u8(1:4, 1:4), [2, 2], "distinct"), [2, 2], [4, 4], "distinct"));
nk_probe_err('col2im', 'E', 'bad_flag',    1, @() col2im(1:9, [2, 2], [4, 4], 'bad_blk'));

nk_probe('padarray', 'A', 'zero_both',     1, @() padarray(A8_u8(1:3, 1:3), [1, 2]));
nk_probe('padarray', 'B', 'val_pre_post',  1, @() {padarray(A8_u8(1:3, 1:3), [1, 2], uint8(99), 'pre'), padarray(A8_u8(1:3, 1:3), [2, 1], 'replicate', 'post')});
nk_probe('padarray', 'B', 'sym_circ_str',  1, @() {padarray(A8_dbl(1:3, 1:3), [2, 2], 'symmetric', 'both'), padarray(A8_u8(1:3, 1:3), [1, 1], "circular", "both")});
nk_probe('padarray', 'D', 'vol3d_log',     1, @() padarray(BW8(1:3, 1:3), [1, 1], true, 'both'));
nk_probe_err('padarray', 'E', 'neg_pad',   1, @() padarray(A8_u8(1:3, 1:3), [-1, 2]));

nk_probe('bestblk', 'A', 'vec_1out',       1, @() bestblk([100, 80], 15));
nk_probe('bestblk', 'C', 'mb_nb_2out',     2, @() bestblk([64, 48], 16));
nk_probe_err('bestblk', 'E', 'no_args',    1, @() bestblk());

nk_probe('roifilt2', 'A', 'kernel_h',      1, @() roifilt2(h_avg3, A8_u8, BW8));
nk_probe('roifilt2', 'A', 'custom_fun',    1, @() roifilt2(A8_dbl, BW8, @(x) 1.0 - x), 1e-11);
nk_probe_err('roifilt2', 'E', 'sz_err',    1, @() roifilt2(h_avg3, A8_u8, BW8(1:4, 1:4)));

%% ========================================================================
%% convmtx2, fsamp2, fwind1, fwind2, ftrans2, freqz2
%% ========================================================================
nk_probe('convmtx2', 'A', 'two_dim_args',  1, @() convmtx2([1, -1; 2, 3], 3, 2), 1e-11);
nk_probe('convmtx2', 'A', 'sz_vec_arg',    1, @() full(convmtx2([1, 2; 3, 4], [2, 3])), 1e-11);
nk_probe_err('convmtx2', 'E', 'one_arg',   1, @() convmtx2([1, 2; 3, 4]));

nk_probe('fsamp2', 'A', 'hd_sym5',         1, @() fsamp2(Hd5), 1e-10);
nk_probe('fsamp2', 'A', 'grid_f1_f2',      1, @() h_fsamp2_grid(), 1e-10);
nk_probe_err('fsamp2', 'E', 'no_args',     1, @() fsamp2());

nk_probe('fwind1', 'A', 'hd_1d_win',       1, @() fwind1(Hd5, w5), 1e-10);
nk_probe('fwind1', 'A', 'hd_2_1d_wins',    1, @() fwind1(Hd5, w5, w5), 1e-10);
nk_probe_err('fwind1', 'E', 'one_arg',     1, @() fwind1(Hd5));

nk_probe('fwind2', 'A', 'hd_2d_win',       1, @() fwind2(Hd5, w5 * w5'), 1e-10);
nk_probe_err('fwind2', 'E', 'one_arg',     1, @() fwind2(Hd5));

nk_probe('ftrans2', 'A', 'mcclellan_def',  1, @() ftrans2(b1d_5), 1e-10);
nk_probe('ftrans2', 'A', 'custom_t',       1, @() ftrans2(b1d_5, [0, 0.5, 0; 0.5, 0, 0.5; 0, 0.5, 0]), 1e-10);
nk_probe_err('ftrans2', 'E', 'even_len_b', 1, @() ftrans2([0.25, 0.5, 0.5, 0.25]));

nk_probe('freqz2', 'A', 'nvec_1out',       1, @() freqz2(psf3, [8, 8]), 1e-10);
nk_probe('freqz2', 'C', 'nx_ny_3out',      3, @() freqz2(psf3, 6, 8), 1e-10);
nk_probe_err('freqz2', 'E', 'no_args',     1, @() freqz2());

%% ========================================================================
%% psf2otf, otf2psf, edgetaper, deconvwnr, deconvreg
%% ========================================================================
nk_probe('psf2otf', 'A', 'psf3_pad8',      1, @() psf2otf(psf3, [6, 6]), 1e-10);
nk_probe('psf2otf', 'D', 'psf_same_sz',    1, @() psf2otf(psf3), 1e-10);
nk_probe_err('psf2otf', 'E', 'pad_lt_psf', 1, @() psf2otf(psf3, [2, 2]));

nk_probe('otf2psf', 'A', 'roundtrip_3x3',  1, @() otf2psf(psf2otf(psf3, [8, 8]), [3, 3]), 1e-10);
nk_probe('otf2psf', 'D', 'same_sz',        1, @() otf2psf(psf2otf(psf3)), 1e-10);
nk_probe_err('otf2psf', 'E', 'out_gt_otf', 1, @() otf2psf(psf2otf(psf3, [4, 4]), [6, 6]));

nk_probe('edgetaper', 'A', 'dbl_psf3',     1, @() edgetaper(I16_dbl(1:10, 1:10), psf3), 1e-10);
nk_probe('edgetaper', 'D', 'u8_psf3',      1, @() edgetaper(I16_u8(1:10, 1:10), psf3));
nk_probe_err('edgetaper', 'E', 'psf_big',  1, @() edgetaper(ones(4, 4), ones(5, 5) / 25));

nk_probe('deconvwnr', 'A', 'nsr_zero_pos', 1, @() {deconvwnr(I16_blur(1:8, 1:8), psf3, 0.0), deconvwnr(I16_blur, psf3, 0.02)}, 1e-8);
nk_probe('deconvwnr', 'D', 'u8_in',        1, @() deconvwnr(im2uint8(I16_blur), psf3, 0.01));
nk_probe_err('deconvwnr', 'E', 'one_arg',  1, @() deconvwnr(I16_blur));

nk_probe('deconvreg', 'A', 'default_1out', 1, @() deconvreg(I16_blur, psf3), 1e-6);
nk_probe('deconvreg', 'C', 'np_lr_2out',   2, @() deconvreg(I16_blur, psf3, 0.01, [1e-4, 1e2]), 1e-6);
nk_probe_err('deconvreg', 'E', 'one_arg',  1, @() deconvreg(I16_blur));

%% ========================================================================
%% imgradient, imgradientxy, imgradient3, imgradientxyz, edge, corner, cornermetric
%% ========================================================================
nk_probe('imgradient', 'A', 'u8_1out',     1, @() imgradient(A8_u8(1:5, 1:5)), 1e-10);
nk_probe('imgradient', 'A', 'from_gx_gy',  2, @() imgradient([1, 0; -1, 2], [0, 1; 2, -1]), 1e-10);
nk_probe('imgradient', 'B', 'methods_all', 1, @() {imgradient(A8_dbl(1:4, 1:4), 'prewitt'), imgradient(A8_dbl(1:4, 1:4), 'central'), imgradient(A8_dbl(1:4, 1:4), "intermediate"), imgradient(A8_dbl(1:4, 1:4), 'roberts')}, 1e-10);
nk_probe('imgradient', 'C', 'sobel_2out',  2, @() imgradient(A8_dbl(1:5, 1:5), 'sobel'), 1e-10);
nk_probe_err('imgradient', 'E', 'bad_mth', 1, @() imgradient(A8_u8, 'bad_grad'));

nk_probe('imgradientxy', 'B', 'methods',   1, @() {imgradientxy(A8_dbl(1:4, 1:4), 'prewitt'), imgradientxy(A8_dbl(1:4, 1:4), 'central'), imgradientxy(A8_dbl(1:4, 1:4), "intermediate")}, 1e-10);
nk_probe('imgradientxy', 'C', 'sobel_2out',2, @() imgradientxy(A8_u8(1:5, 1:5), 'sobel'), 1e-10);
nk_probe_err('imgradientxy', 'E', 'roberts_err', 2, @() imgradientxy(A8_dbl, 'roberts'));

nk_probe('imgradient3', 'A', 'u8_1out',    1, @() imgradient3(V5_u8(1:3, 1:3, 1:3)), 1e-10);
nk_probe('imgradient3', 'B', 'prewitt_str',1, @() imgradient3(V5_dbl(1:3, 1:3, 1:3), "prewitt"), 1e-10);
nk_probe('imgradient3', 'C', 'sobel_3out', 3, @() imgradient3(V5_dbl(1:3, 1:3, 1:3), 'sobel'), 1e-10);
nk_probe_err('imgradient3', 'E', 'bad_mth',1, @() imgradient3(V5_dbl, '__bad_method__'));

nk_probe('imgradientxyz', 'B', 'central',  1, @() imgradientxyz(V5_dbl(1:3, 1:3, 1:3), "central"), 1e-10);
nk_probe('imgradientxyz', 'C', 'sob_3out', 3, @() imgradientxyz(V5_u8(1:3, 1:3, 1:3), 'sobel'), 1e-10);
nk_probe_err('imgradientxyz', 'E', 'bad_m',3, @() imgradientxyz(V5_dbl, 'bad_3d_grad'));

nk_probe('edge', 'A', 'sobel_def_u8',      1, @() edge(I16_u8));
nk_probe('edge', 'B', 'pre_rob_log',       1, @() {edge(I16_dbl, 'prewitt', 0.08, 'vertical'), edge(I16_dbl, 'roberts', 0.08, 'nothinning'), edge(I16_dbl, 'log', 0.01, 1.2)});
nk_probe('edge', 'B', 'canny_approx_str',  1, @() {edge(I16_dbl, "canny", [0.05, 0.20], 1.0), edge(I16_u8, 'approxcanny', 0.15)});
nk_probe('edge', 'C', 'sobel_4out',        4, @() edge(I16_dbl, 'sobel', 0.1), 1e-10);
nk_probe_err('edge', 'E', 'bad_method',    1, @() edge(I16_u8, 'unknown_edge'));

nk_probe('corner', 'A', 'harris_def_u8',   1, @() corner(I16_u8));
nk_probe('corner', 'B', 'mineig_nv',       1, @() corner(I16_dbl, 'MinimumEigenvalue', 8, 'QualityLevel', 0.1));
nk_probe('corner', 'B', 'harris_sens',     1, @() corner(I16_dbl, 'Harris', 8, 'SensitivityFactor', 0.05));
nk_probe_err('corner', 'E', 'bad_sens',    1, @() corner(I16_dbl, 'Harris', 'SensitivityFactor', 0.5));

nk_probe('cornermetric', 'A', 'harris_u8', 1, @() cornermetric(I16_u8), 1e-10);
nk_probe('cornermetric', 'B', 'mineig_dbl',1, @() cornermetric(I16_dbl, 'MinimumEigenvalue'), 1e-10);
nk_probe('cornermetric', 'B', 'harris_sf', 1, @() cornermetric(I16_dbl, 'Harris', 'SensitivityFactor', 0.06), 1e-10);
nk_probe_err('cornermetric', 'E', 'bad_m', 1, @() cornermetric(I16_dbl, 'BadCornerMethod'));

%% ========================================================================
%% Local helpers
%% ========================================================================
function out = h_unbox_gabor(fn)
    g = fn();
    out = {numel(g), [g.Wavelength], [g.Orientation], ...
           [g.SpatialFrequencyBandwidth], [g.SpatialAspectRatio], g(1).SpatialKernel};
end

function h = h_fsamp2_grid()
    [f1, f2] = meshgrid(-1:0.5:1, -1:0.5:1);
    hd = double((f1.^2 + f2.^2) <= 0.6);
    h = fsamp2(f1, f2, hd, [5, 5]);
end
