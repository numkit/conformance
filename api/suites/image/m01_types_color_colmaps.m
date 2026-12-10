% SPDX-License-Identifier: 0BSD
% Clean-room 5-Axis MATLAB R2025b API conformance probes:
% Image 01 — Image Type Conversions, Color Space Conversions, Colormaps & LUTs (74 functions).

F = nk_api_fixtures(); %#ok<NASGU>

% Compact deterministic 16x16 & 8x8 synthetic image fixtures
[Xg, Yg] = meshgrid(0:15, 0:15);
I_u8     = uint8(mod(13 * Xg + 17 * Yg + 25, 256));
I_u16    = uint16(I_u8) * uint16(257);
I_dbl    = double(I_u8) / 255.0;
I_sng    = single(I_dbl);
I_i16    = int16(double(I_u8) * 256 - 32768);

RGB_u8   = cat(3, I_u8, uint8(255) - I_u8, uint8(mod(7 * Xg + 29 * Yg + 60, 256)));
RGB2_u8  = cat(3, uint8(mod(double(I_u8) + 35, 256)), uint8(mod(double(I_u8) * 2 + 15, 256)), I_u8);
RGB_u16  = uint16(RGB_u8) * uint16(257);
RGB_dbl  = double(RGB_u8) / 255.0;
RGB2_dbl = double(RGB2_u8) / 255.0;
RGB_sng  = single(RGB_dbl);

% Small 4x4x3 RGB and Px3 color triplet lists for compact full-tensor dumps
C_rgb_dbl = [0.85, 0.25, 0.15; 0.20, 0.70, 0.35; 0.15, 0.30, 0.90; 0.60, 0.60, 0.60];
C_rgb_sng = single(C_rgb_dbl);
C_rgb_u8  = uint8([220, 64, 38; 51, 179, 89; 38, 77, 230; 153, 153, 153]);
C_rgb_u16 = uint16(C_rgb_u8) * uint16(257);
S_rgb_u8  = RGB_u8(1:4, 1:4, :);
S_rgb_u16 = RGB_u16(1:4, 1:4, :);
S_rgb_dbl = RGB_dbl(1:4, 1:4, :);
S_rgb_sng = RGB_sng(1:4, 1:4, :);
S2_rgb_u8 = RGB2_u8(1:4, 1:4, :);
S2_rgb_dbl = RGB2_dbl(1:4, 1:4, :);

% 16x16 binary mask with two components and an interior hole
BW = false(16, 16);
BW(3:8, 3:8)   = true;
BW(5:6, 5:6)   = false;
BW(11:14, 10:14) = true;

% Indexed image fixtures (0-based uint8/uint16 in 0..7, 1-based double in 1..8)
cmap8  = [0.05, 0.05, 0.10;
          0.80, 0.15, 0.15;
          0.15, 0.75, 0.20;
          0.15, 0.25, 0.85;
          0.85, 0.75, 0.15;
          0.75, 0.20, 0.75;
          0.20, 0.80, 0.80;
          0.95, 0.95, 0.90];
X_u8   = uint8(mod(Xg + 2 * Yg, 8));
X_u16  = uint16(X_u8);
X_dbl  = double(X_u8) + 1.0;

% Arbitrary signed double matrix for mat2gray / wcodemat
M_raw  = reshape(linspace(-15.0, 45.0, 64), 8, 8) + 3.0 * sin(reshape(1:64, 8, 8));

% Wide-gamut 10-bit [64, 940] and 12-bit [256, 3760] uint16 RGB fixtures
RGBW10_p3  = uint16([940, 940, 940; 700, 220, 140; 180, 680, 310; 120, 260, 820]);
RGBW12_p3  = RGBW10_p3 * uint16(4);
RGBW10_img = reshape(uint16(64 + round(800 * S_rgb_dbl(:))), 4, 4, 3);
RGBW12_img = RGBW10_img * uint16(4);
YCBW10_p3  = uint16([940, 512, 512; 420, 360, 680; 510, 430, 340; 290, 720, 410]);
YCBW12_p3  = YCBW10_p3 * uint16(4);

% CIE Lab and XYZ reference fixtures
LAB_p3  = [75.0,  18.0, -22.0; 45.0, -30.0,  25.0; 90.0,   2.0,   5.0; 25.0,  12.0, -35.0];
LAB2_p3 = [70.0,  15.0, -18.0; 50.0, -24.0,  20.0; 88.0,   0.0,   4.0; 30.0,   8.0, -30.0];
XYZ_p3  = [0.42,  0.38,  0.25; 0.18,  0.26,  0.12; 0.72,  0.76,  0.82; 0.12,  0.09,  0.35];
LAB_img = reshape([LAB_p3; LAB2_p3; LAB_p3 * 0.9; LAB2_p3 * 0.85], 4, 4, 3);
XYZ_img = reshape([XYZ_p3; XYZ_p3 * 0.8; XYZ_p3 * 0.6; XYZ_p3 * 0.9], 4, 4, 3);

% Bayer CFA (16x16 even dimensions) & 8x8x4 planar array
CFA_u8  = I_u8;
CFA_u16 = I_u16;
PLN_u8  = cat(3, I_u8(1:2:end, 1:2:end), I_u8(1:2:end, 2:2:end), ...
                 I_u8(2:2:end, 1:2:end), I_u8(2:2:end, 2:2:end));
PLN_u16 = uint16(PLN_u8) * uint16(257);

% LUT fixtures
lut_u8  = uint8(255:-1:0);
lut_u16 = uint16(65535:-1:0);
lut_i16 = int16(-32768:32767);
blut2   = double([0; 0; 0; 1; 0; 1; 1; 1; 0; 1; 1; 1; 1; 1; 1; 1]);

%% ========================================================================
%% im2double, im2single, im2uint8, im2uint16, im2int16
%% ========================================================================
nk_probe('im2double', 'A', 'u8_gray',      1, @() im2double(I_u8(1:4, 1:4)));
nk_probe('im2double', 'A', 'rgb_u8',       1, @() im2double(S_rgb_u8));
nk_probe('im2double', 'B', 'indexed_u8',   1, @() im2double(X_u8(1:4, 1:4), 'indexed'));
nk_probe('im2double', 'B', 'indexed_str',  1, @() im2double(X_u16(1:4, 1:4), "indexed"));
nk_probe('im2double', 'D', 'types_bundle', 1, @() {im2double(I_u16(1:3, 1:3)), im2double(I_sng(1:3, 1:3)), im2double(I_i16(1:3, 1:3)), im2double(BW(3:6, 3:6))});
nk_probe_err('im2double', 'E', 'bad_flag', 1, @() im2double(I_u8(1:4, 1:4), 'bad_flag'));
nk_probe_err('im2double', 'E', 'no_args',  1, @() im2double());

nk_probe('im2single', 'A', 'u8_gray',      1, @() im2single(I_u8(1:4, 1:4)));
nk_probe('im2single', 'A', 'rgb_dbl',      1, @() im2single(S_rgb_dbl));
nk_probe('im2single', 'B', 'indexed_u8',   1, @() im2single(X_u8(1:4, 1:4), 'indexed'));
nk_probe('im2single', 'B', 'indexed_str',  1, @() im2single(X_dbl(1:4, 1:4), "indexed"));
nk_probe('im2single', 'D', 'types_bundle', 1, @() {im2single(I_u16(1:3, 1:3)), im2single(I_i16(1:3, 1:3)), im2single(BW(3:6, 3:6))});
nk_probe_err('im2single', 'E', 'bad_flag', 1, @() im2single(I_u8(1:4, 1:4), 'bad_flag'));

nk_probe('im2uint8', 'A', 'dbl_gray',      1, @() im2uint8(I_dbl(1:4, 1:4)));
nk_probe('im2uint8', 'A', 'rgb_sng',       1, @() im2uint8(S_rgb_sng));
nk_probe('im2uint8', 'B', 'indexed_dbl',   1, @() im2uint8(X_dbl(1:4, 1:4), 'indexed'));
nk_probe('im2uint8', 'B', 'indexed_str',   1, @() im2uint8(X_u16(1:4, 1:4), "indexed"));
nk_probe('im2uint8', 'D', 'types_bundle',  1, @() {im2uint8(I_u16(1:3, 1:3)), im2uint8(I_i16(1:3, 1:3)), im2uint8(BW(3:6, 3:6)), im2uint8([-0.5, 0.5, 1.5])});
nk_probe_err('im2uint8', 'E', 'bad_idx0',  1, @() im2uint8([0, 1, 2], 'indexed'));

nk_probe('im2uint16', 'A', 'dbl_gray',     1, @() im2uint16(I_dbl(1:4, 1:4)));
nk_probe('im2uint16', 'A', 'rgb_u8',       1, @() im2uint16(S_rgb_u8));
nk_probe('im2uint16', 'B', 'indexed_u8',   1, @() im2uint16(X_u8(1:4, 1:4), 'indexed'));
nk_probe('im2uint16', 'B', 'indexed_str',  1, @() im2uint16(X_dbl(1:4, 1:4), "indexed"));
nk_probe('im2uint16', 'D', 'types_bundle', 1, @() {im2uint16(I_sng(1:3, 1:3)), im2uint16(I_i16(1:3, 1:3)), im2uint16(BW(3:6, 3:6))});
nk_probe_err('im2uint16', 'E', 'bad_flag', 1, @() im2uint16(I_u8(1:4, 1:4), 'bad_flag'));

nk_probe('im2int16', 'A', 'dbl_gray',      1, @() im2int16(I_dbl(1:4, 1:4)));
nk_probe('im2int16', 'A', 'rgb_u8',        1, @() im2int16(S_rgb_u8));
nk_probe('im2int16', 'D', 'types_bundle',  1, @() {im2int16(I_u8(1:3, 1:3)), im2int16(I_u16(1:3, 1:3)), im2int16(I_sng(1:3, 1:3)), im2int16(BW(3:6, 3:6))});
nk_probe_err('im2int16', 'E', 'bad_type',  1, @() im2int16(int32([1, 2; 3, 4])));
nk_probe_err('im2int16', 'E', 'too_many',  1, @() im2int16(I_u8(1:4, 1:4), 'indexed'));

%% ========================================================================
%% im2bw, im2gray, mat2gray, getrangefromclass
%% ========================================================================
nk_probe('im2bw', 'A', 'gray_default',     1, @() im2bw(I_u8(1:6, 1:6)));
nk_probe('im2bw', 'A', 'gray_level',       1, @() im2bw(I_dbl(1:6, 1:6), 0.35));
nk_probe('im2bw', 'A', 'rgb_level',        1, @() im2bw(S_rgb_u8, 0.5));
nk_probe('im2bw', 'A', 'ind_map_level',    1, @() im2bw(X_u8(1:6, 1:6), cmap8, 0.5));
nk_probe('im2bw', 'D', 'u16_sng',          1, @() {im2bw(I_u16(1:4, 1:4), 0.6), im2bw(I_sng(1:4, 1:4), 0.4)});
nk_probe_err('im2bw', 'E', 'lvl_gt1',      1, @() im2bw(I_dbl(1:4, 1:4), 1.5));

nk_probe('im2gray', 'A', 'rgb_u8',         1, @() im2gray(S_rgb_u8));
nk_probe('im2gray', 'A', 'gray_passthru',  1, @() im2gray(I_u8(1:6, 1:6)));
nk_probe('im2gray', 'D', 'types_bundle',   1, @() {im2gray(S_rgb_dbl), im2gray(S_rgb_sng), im2gray(S_rgb_u16), im2gray(I_dbl(1:4, 1:4))});
nk_probe_err('im2gray', 'E', 'bad_ch5',    1, @() im2gray(ones(4, 4, 5)));

nk_probe('mat2gray', 'A', 'auto_limits',   1, @() mat2gray(M_raw), 1e-11);
nk_probe('mat2gray', 'A', 'fixed_limits',  1, @() mat2gray(M_raw, [-10.0, 30.0]), 1e-11);
nk_probe('mat2gray', 'D', 'u8_and_const',  1, @() {mat2gray(I_u8(1:4, 1:4)), mat2gray(5.0 * ones(3, 3))}, 1e-11);
nk_probe_err('mat2gray', 'E', 'no_args',   1, @() mat2gray());

nk_probe('getrangefromclass', 'A', 'u8',   1, @() getrangefromclass(I_u8));
nk_probe('getrangefromclass', 'D', 'all',  1, @() {getrangefromclass(I_u16), getrangefromclass(I_i16), getrangefromclass(I_dbl), getrangefromclass(I_sng), getrangefromclass(BW)});
nk_probe_err('getrangefromclass', 'E', 'char_in', 1, @() getrangefromclass('abc'));

%% ========================================================================
%% ind2gray, ind2rgb, gray2ind, grayslice, rgb2gray, rgb2ind, cmap2gray
%% ========================================================================
nk_probe('ind2gray', 'A', 'u8_ind',        1, @() ind2gray(X_u8(1:6, 1:6), cmap8));
nk_probe('ind2gray', 'A', 'dbl_ind',       1, @() ind2gray(X_dbl(1:6, 1:6), cmap8), 1e-11);
nk_probe('ind2gray', 'D', 'u16_ind',       1, @() ind2gray(X_u16(1:4, 1:4), cmap8));
nk_probe_err('ind2gray', 'E', 'bad_map',   1, @() ind2gray(X_u8(1:4, 1:4), ones(8, 2)));

nk_probe('ind2rgb', 'A', 'u8_ind',         1, @() ind2rgb(X_u8(1:4, 1:4), cmap8), 1e-11);
nk_probe('ind2rgb', 'A', 'dbl_ind',        1, @() ind2rgb(X_dbl(1:4, 1:4), cmap8), 1e-11);
nk_probe('ind2rgb', 'D', 'u16_ind',        1, @() ind2rgb(X_u16(1:4, 1:4), cmap8), 1e-11);
nk_probe_err('ind2rgb', 'E', 'arg1_err',   1, @() ind2rgb(X_u8(1:4, 1:4)));

nk_probe('gray2ind', 'A', 'u8_default',    1, @() gray2ind(I_u8(1:6, 1:6)));
nk_probe('gray2ind', 'A', 'u8_n16',        1, @() gray2ind(I_u8(1:6, 1:6), 16));
nk_probe('gray2ind', 'C', 'two_out_dbl',   2, @() gray2ind(I_dbl(1:6, 1:6), 8), 1e-11);
nk_probe('gray2ind', 'D', 'bw_and_u16',    2, @() gray2ind(BW(3:8, 3:8), 2), 1e-11);
nk_probe_err('gray2ind', 'E', 'n_zero',    1, @() gray2ind(I_u8(1:4, 1:4), 0));

nk_probe('grayslice', 'A', 'u8_n4',        1, @() grayslice(I_u8(1:6, 1:6), 4));
nk_probe('grayslice', 'A', 'dbl_vec',      1, @() grayslice(I_dbl(1:6, 1:6), [0.2, 0.5, 0.8]));
nk_probe('grayslice', 'D', 'u16_sng',      1, @() {grayslice(I_u16(1:4, 1:4), 6), grayslice(I_sng(1:4, 1:4), [0.25, 0.75])});
nk_probe_err('grayslice', 'E', 'neg_n',    1, @() grayslice(I_u8(1:4, 1:4), -3));

nk_probe('rgb2gray', 'A', 'rgb_u8',        1, @() rgb2gray(S_rgb_u8));
nk_probe('rgb2gray', 'A', 'cmap_in',       1, @() rgb2gray(cmap8), 1e-11);
nk_probe('rgb2gray', 'D', 'types_bundle',  1, @() {rgb2gray(S_rgb_dbl), rgb2gray(S_rgb_sng), rgb2gray(S_rgb_u16)}, 1e-6);
nk_probe_err('rgb2gray', 'E', 'gray_2d',   1, @() rgb2gray(ones(4, 4)));

nk_probe('rgb2ind', 'A', 'map_nodither',   1, @() rgb2ind(S_rgb_u8, cmap8, 'nodither'));
nk_probe('rgb2ind', 'B', 'map_dither_str', 1, @() rgb2ind(S_rgb_u8, cmap8, "dither"));
nk_probe('rgb2ind', 'C', 'quant_n_2out',   2, @() rgb2ind(RGB_u8, 8, 'nodither'), 1e-11);
nk_probe('rgb2ind', 'C', 'tol_2out',       2, @() rgb2ind(S_rgb_dbl, 0.5, 'nodither'), 1e-11);
nk_probe_err('rgb2ind', 'E', 'n_too_big',  2, @() rgb2ind(S_rgb_u8, 100000));

nk_probe('cmap2gray', 'A', 'cmap8_dbl',    1, @() cmap2gray(cmap8), 1e-11);
nk_probe('cmap2gray', 'D', 'cmap16_hot',   1, @() cmap2gray(hot(16)), 1e-11);
nk_probe_err('cmap2gray', 'E', 'bad_cols', 1, @() cmap2gray(ones(5, 2)));

%% ========================================================================
%% demosaic, raw2planar, planar2raw
%% ========================================================================
nk_probe('demosaic', 'A', 'u8_rggb',       1, @() demosaic(CFA_u8(1:8, 1:8), 'rggb'));
nk_probe('demosaic', 'B', 'u8_bggr',       1, @() demosaic(CFA_u8(1:8, 1:8), 'bggr'));
nk_probe('demosaic', 'B', 'u8_gbrg_str',   1, @() demosaic(CFA_u8(1:8, 1:8), "gbrg"));
nk_probe('demosaic', 'B', 'u8_grbg',       1, @() demosaic(CFA_u8(1:8, 1:8), 'grbg'));
nk_probe('demosaic', 'D', 'u16_rggb',      1, @() demosaic(CFA_u16(1:8, 1:8), 'rggb'));
nk_probe_err('demosaic', 'E', 'bad_align', 1, @() demosaic(CFA_u8(1:8, 1:8), 'xxxx'));

nk_probe('raw2planar', 'A', 'cfa_u16',     1, @() raw2planar(CFA_u16(1:8, 1:8)));
nk_probe('raw2planar', 'D', 'cfa_u8_dbl',  1, @() {raw2planar(CFA_u8(1:6, 1:6)), raw2planar(double(CFA_u8(1:6, 1:6)))});
nk_probe_err('raw2planar', 'E', 'odd_dim', 1, @() raw2planar(uint8(ones(5, 6))));

nk_probe('planar2raw', 'A', 'pln_u16',     1, @() planar2raw(PLN_u16(1:4, 1:4, :)));
nk_probe('planar2raw', 'A', 'roundtrip',   1, @() isequal(planar2raw(raw2planar(CFA_u16)), CFA_u16));
nk_probe('planar2raw', 'D', 'pln_u8',      1, @() planar2raw(PLN_u8(1:4, 1:4, :)));
nk_probe_err('planar2raw', 'E', 'bad_3d',  1, @() planar2raw(uint8(ones(4, 4, 3))));

%% ========================================================================
%% HSV, YCbCr, Wide-Gamut YCbCr, NTSC
%% ========================================================================
nk_probe('rgb2hsv', 'A', 'img_u8',         1, @() rgb2hsv(S_rgb_u8), 1e-10);
nk_probe('rgb2hsv', 'A', 'cmap_dbl',       1, @() rgb2hsv(cmap8), 1e-11);
nk_probe('rgb2hsv', 'D', 'sng_u16',        1, @() {rgb2hsv(S_rgb_sng), rgb2hsv(S_rgb_u16)}, 1e-6);
nk_probe_err('rgb2hsv', 'E', 'bad_shape',  1, @() rgb2hsv(ones(4, 4, 2)));

nk_probe('hsv2rgb', 'A', 'img_roundtrip',  1, @() hsv2rgb(rgb2hsv(S_rgb_dbl)), 1e-11);
nk_probe('hsv2rgb', 'A', 'cmap_in',        1, @() hsv2rgb([0.0, 1.0, 1.0; 0.33, 0.8, 0.9; 0.66, 0.5, 0.7]), 1e-11);
nk_probe('hsv2rgb', 'D', 'sng_in',         1, @() hsv2rgb(single([0.25, 0.5, 0.8; 0.75, 0.6, 0.4])), 1e-6);
nk_probe_err('hsv2rgb', 'E', 'bad_cols',   1, @() hsv2rgb(ones(4, 2)));

nk_probe('rgb2ycbcr', 'A', 'img_u8',       1, @() rgb2ycbcr(S_rgb_u8));
nk_probe('rgb2ycbcr', 'A', 'p3_dbl',       1, @() rgb2ycbcr(C_rgb_dbl), 1e-10);
nk_probe('rgb2ycbcr', 'D', 'u16_sng',      1, @() {rgb2ycbcr(S_rgb_u16), rgb2ycbcr(S_rgb_sng)}, 1e-5);
nk_probe_err('rgb2ycbcr', 'E', 'bad_2d',   1, @() rgb2ycbcr(ones(4, 4)));

nk_probe('ycbcr2rgb', 'A', 'img_u8',       1, @() ycbcr2rgb(rgb2ycbcr(S_rgb_u8)));
nk_probe('ycbcr2rgb', 'A', 'p3_dbl',       1, @() ycbcr2rgb(rgb2ycbcr(C_rgb_dbl)), 1e-10);
nk_probe('ycbcr2rgb', 'D', 'u16_sng',      1, @() {ycbcr2rgb(rgb2ycbcr(S_rgb_u16)), ycbcr2rgb(rgb2ycbcr(S_rgb_sng))}, 1e-5);
nk_probe_err('ycbcr2rgb', 'E', 'bad_2d',   1, @() ycbcr2rgb(ones(4, 4)));

nk_probe('rgbwide2ycbcr', 'A', 'p3_10bit', 1, @() rgbwide2ycbcr(RGBW10_p3, 10));
nk_probe('rgbwide2ycbcr', 'A', 'img_12bit',1, @() rgbwide2ycbcr(RGBW12_img, 12));
nk_probe_err('rgbwide2ycbcr', 'E', 'bad_bps', 1, @() rgbwide2ycbcr(RGBW10_p3, 8));

nk_probe('ycbcr2rgbwide', 'A', 'p3_10bit', 1, @() ycbcr2rgbwide(YCBW10_p3, 10));
nk_probe('ycbcr2rgbwide', 'A', 'img_12bit',1, @() ycbcr2rgbwide(rgbwide2ycbcr(RGBW12_img, 12), 12));
nk_probe_err('ycbcr2rgbwide', 'E', 'bad_bps', 1, @() ycbcr2rgbwide(YCBW10_p3, 8));

nk_probe('rgb2ntsc', 'A', 'img_u8',        1, @() rgb2ntsc(S_rgb_u8), 1e-10);
nk_probe('rgb2ntsc', 'A', 'cmap_dbl',      1, @() rgb2ntsc(C_rgb_dbl), 1e-11);
nk_probe('rgb2ntsc', 'D', 'sng_u16',       1, @() {rgb2ntsc(S_rgb_sng), rgb2ntsc(S_rgb_u16)}, 1e-6);
nk_probe_err('rgb2ntsc', 'E', 'bad_cols',  1, @() rgb2ntsc(ones(4, 2)));

nk_probe('ntsc2rgb', 'A', 'roundtrip_dbl', 1, @() ntsc2rgb(rgb2ntsc(S_rgb_dbl)), 1e-10);
nk_probe('ntsc2rgb', 'A', 'p3_dbl',        1, @() ntsc2rgb(rgb2ntsc(C_rgb_dbl)), 1e-10);
nk_probe_err('ntsc2rgb', 'E', 'bad_cols',  1, @() ntsc2rgb(ones(4, 2)));

%% ========================================================================
%% CIE Lab, CIE XYZ, Wide-Gamut XYZ, Linear RGB & Lightness
%% ========================================================================
nk_probe('rgb2lab', 'A', 'img_u8',         1, @() rgb2lab(S_rgb_u8), 1e-8);
nk_probe('rgb2lab', 'A', 'p3_dbl',         1, @() rgb2lab(C_rgb_dbl), 1e-8);
nk_probe('rgb2lab', 'B', 'adobe_d50',      1, @() rgb2lab(C_rgb_dbl, 'ColorSpace', 'adobe-rgb-1998', 'WhitePoint', 'd50'), 1e-8);
nk_probe('rgb2lab', 'B', 'lin_str',        1, @() rgb2lab(C_rgb_dbl, "ColorSpace", "linear-rgb", "WhitePoint", "d65"), 1e-8);
nk_probe('rgb2lab', 'D', 'sng_u16',        1, @() {rgb2lab(C_rgb_sng), rgb2lab(C_rgb_u16)}, 1e-4);
nk_probe_err('rgb2lab', 'E', 'bad_wp',     1, @() rgb2lab(C_rgb_dbl, 'WhitePoint', 'zzz'));

nk_probe('lab2rgb', 'A', 'p3_dbl',         1, @() lab2rgb(LAB_p3), 1e-8);
nk_probe('lab2rgb', 'A', 'img_dbl',        1, @() lab2rgb(LAB_img), 1e-8);
nk_probe('lab2rgb', 'B', 'out_u8_d50',     1, @() lab2rgb(LAB_p3, 'OutputType', 'uint8', 'WhitePoint', 'd50'));
nk_probe('lab2rgb', 'B', 'adobe_u16_str',  1, @() lab2rgb(LAB_p3, "ColorSpace", "adobe-rgb-1998", "OutputType", "uint16"));
nk_probe('lab2rgb', 'D', 'out_single',     1, @() lab2rgb(single(LAB_p3), 'OutputType', 'single'), 1e-5);
nk_probe_err('lab2rgb', 'E', 'bad_out',    1, @() lab2rgb(LAB_p3, 'OutputType', 'int32'));

nk_probe('rgb2xyz', 'A', 'img_u8',         1, @() rgb2xyz(S_rgb_u8), 1e-8);
nk_probe('rgb2xyz', 'A', 'p3_dbl',         1, @() rgb2xyz(C_rgb_dbl), 1e-8);
nk_probe('rgb2xyz', 'B', 'adobe_d50',      1, @() rgb2xyz(C_rgb_dbl, 'ColorSpace', 'adobe-rgb-1998', 'WhitePoint', 'd50'), 1e-8);
nk_probe('rgb2xyz', 'B', 'prophoto_str',   1, @() rgb2xyz(C_rgb_dbl, "ColorSpace", "prophoto-rgb", "WhitePoint", "d50"), 1e-8);
nk_probe('rgb2xyz', 'D', 'sng_u16',        1, @() {rgb2xyz(C_rgb_sng), rgb2xyz(C_rgb_u16)}, 1e-5);
nk_probe_err('rgb2xyz', 'E', 'bad_cs',     1, @() rgb2xyz(C_rgb_dbl, 'ColorSpace', 'bad_space'));

nk_probe('xyz2rgb', 'A', 'p3_dbl',         1, @() xyz2rgb(XYZ_p3), 1e-8);
nk_probe('xyz2rgb', 'A', 'img_dbl',        1, @() xyz2rgb(XYZ_img), 1e-8);
nk_probe('xyz2rgb', 'B', 'out_u8_d50',     1, @() xyz2rgb(XYZ_p3, 'OutputType', 'uint8', 'WhitePoint', 'd50'));
nk_probe('xyz2rgb', 'B', 'lin_u16_str',    1, @() xyz2rgb(XYZ_p3, "ColorSpace", "linear-rgb", "OutputType", "uint16"));
nk_probe('xyz2rgb', 'D', 'out_single',     1, @() xyz2rgb(single(XYZ_p3), 'OutputType', 'single'), 1e-5);
nk_probe_err('xyz2rgb', 'E', 'bad_wp',     1, @() xyz2rgb(XYZ_p3, 'WhitePoint', 'bad_wp'));

nk_probe('rgbwide2xyz', 'A', 'p3_10bit',   1, @() rgbwide2xyz(RGBW10_p3, 10), 1e-8);
nk_probe('rgbwide2xyz', 'A', 'img_12bit',  1, @() rgbwide2xyz(RGBW12_img, 12), 1e-8);
nk_probe('rgbwide2xyz', 'B', 'bt2100_str', 1, @() rgbwide2xyz(RGBW10_p3, 10, "ColorSpace", "BT.2100"), 1e-8);
nk_probe_err('rgbwide2xyz', 'E', 'bad_bps',1, @() rgbwide2xyz(RGBW10_p3, 8));

nk_probe('xyz2rgbwide', 'A', 'p3_10bit',   1, @() xyz2rgbwide(XYZ_p3, 10));
nk_probe('xyz2rgbwide', 'A', 'img_12bit',  1, @() xyz2rgbwide(XYZ_img, 12));
nk_probe('xyz2rgbwide', 'B', 'bt2100_str', 1, @() xyz2rgbwide(XYZ_p3, 10, "ColorSpace", "BT.2100"));
nk_probe_err('xyz2rgbwide', 'E', 'bad_bps',1, @() xyz2rgbwide(XYZ_p3, 8));

nk_probe('lab2xyz', 'A', 'p3_default',     1, @() lab2xyz(LAB_p3), 1e-8);
nk_probe('lab2xyz', 'A', 'img_dbl',        1, @() lab2xyz(LAB_img), 1e-8);
nk_probe('lab2xyz', 'B', 'wp_d50_str',     1, @() lab2xyz(LAB_p3, "WhitePoint", "d50"), 1e-8);
nk_probe_err('lab2xyz', 'E', 'bad_wp',     1, @() lab2xyz(LAB_p3, 'WhitePoint', 'zzz'));

nk_probe('xyz2lab', 'A', 'p3_default',     1, @() xyz2lab(XYZ_p3), 1e-8);
nk_probe('xyz2lab', 'A', 'roundtrip',      1, @() xyz2lab(lab2xyz(LAB_img)), 1e-8);
nk_probe('xyz2lab', 'B', 'wp_d50_str',     1, @() xyz2lab(XYZ_p3, "WhitePoint", "d50"), 1e-8);
nk_probe_err('xyz2lab', 'E', 'bad_wp',     1, @() xyz2lab(XYZ_p3, 'WhitePoint', 'zzz'));

nk_probe('lab2uint8',  'A', 'p3_and_img',  1, @() {lab2uint8(LAB_p3), lab2uint8(LAB_img)});
nk_probe_err('lab2uint8', 'E', 'bad_cols', 1, @() lab2uint8(ones(4, 2)));

nk_probe('lab2uint16', 'A', 'p3_and_img',  1, @() {lab2uint16(LAB_p3), lab2uint16(LAB_img)});
nk_probe_err('lab2uint16', 'E', 'bad_cols',1, @() lab2uint16(ones(4, 2)));

nk_probe('lab2double', 'A', 'from_u8_u16', 1, @() {lab2double(lab2uint8(LAB_p3)), lab2double(lab2uint16(LAB_img))}, 1e-8);
nk_probe('lab2double', 'D', 'passthru_dbl',1, @() lab2double(LAB_p3), 1e-11);
nk_probe_err('lab2double', 'E', 'bad_cols',1, @() lab2double(uint8(ones(4, 2))));

nk_probe('xyz2uint16', 'A', 'p3_and_img',  1, @() {xyz2uint16(XYZ_p3), xyz2uint16(XYZ_img)});
nk_probe_err('xyz2uint16', 'E', 'bad_cols',1, @() xyz2uint16(ones(4, 2)));

nk_probe('xyz2double', 'A', 'from_u16',    1, @() {xyz2double(xyz2uint16(XYZ_p3)), xyz2double(xyz2uint16(XYZ_img))}, 1e-8);
nk_probe('xyz2double', 'D', 'passthru_dbl',1, @() xyz2double(XYZ_p3), 1e-11);
nk_probe_err('xyz2double', 'E', 'bad_cols',1, @() xyz2double(uint16(ones(4, 2))));

nk_probe('rgb2lin', 'A', 'img_u8',         1, @() rgb2lin(S_rgb_u8), 1e-8);
nk_probe('rgb2lin', 'B', 'adobe_sng',      1, @() rgb2lin(C_rgb_dbl, 'ColorSpace', 'adobe-rgb-1998', 'OutputType', 'single'), 1e-5);
nk_probe('rgb2lin', 'B', 'prophoto_str',   1, @() rgb2lin(C_rgb_u8, "ColorSpace", "prophoto-rgb", "OutputType", "double"), 1e-8);
nk_probe_err('rgb2lin', 'E', 'bad_cs',     1, @() rgb2lin(C_rgb_dbl, 'ColorSpace', 'bad'));

nk_probe('lin2rgb', 'A', 'roundtrip_dbl',  1, @() lin2rgb(rgb2lin(C_rgb_dbl)), 1e-8);
nk_probe('lin2rgb', 'B', 'adobe_u8',       1, @() lin2rgb(C_rgb_dbl, 'ColorSpace', 'adobe-rgb-1998', 'OutputType', 'uint8'));
nk_probe('lin2rgb', 'B', 'prophoto_u16',   1, @() lin2rgb(C_rgb_sng, "ColorSpace", "prophoto-rgb", "OutputType", "uint16"));
nk_probe_err('lin2rgb', 'E', 'bad_out',    1, @() lin2rgb(C_rgb_dbl, 'OutputType', 'int16'));

nk_probe('rgb2lightness', 'A', 'img_u8',   1, @() rgb2lightness(S_rgb_u8), 1e-8);
nk_probe('rgb2lightness', 'D', 'dbl_sng_u16', 1, @() {rgb2lightness(S_rgb_dbl), rgb2lightness(S_rgb_sng), rgb2lightness(S_rgb_u16)}, 1e-4);
nk_probe_err('rgb2lightness', 'E', 'gray_2d', 1, @() rgb2lightness(ones(4, 4)));

%% ========================================================================
%% Colorimetry, Color Difference & Illuminant Estimation / Adaptation
%% ========================================================================
nk_probe('whitepoint', 'A', 'default_d65', 1, @() whitepoint(), 1e-11);
nk_probe('whitepoint', 'B', 'std_flags',   1, @() {whitepoint('a'), whitepoint('c'), whitepoint('d50'), whitepoint("d55"), whitepoint('d65'), whitepoint('e'), whitepoint('icc')}, 1e-11);
nk_probe_err('whitepoint', 'E', 'bad_str', 1, @() whitepoint('unknown_wp'));

nk_probe('colorangle', 'A', 'single_pair', 1, @() colorangle([0.8, 0.5, 0.2], [0.4, 0.25, 0.1]), 1e-10);
nk_probe('colorangle', 'A', 'col_and_row', 1, @() [colorangle([1.0; 0.0; 0.0], [0.0; 1.0; 0.0]), colorangle([0.8, 0.2, 0.1], [0.7, 0.3, 0.15])], 1e-10);
nk_probe_err('colorangle', 'E', 'bad_len', 1, @() colorangle([1, 2], [3, 4]));

nk_probe('imcolordiff', 'A', 'rgb_u8_def', 1, @() imcolordiff(S_rgb_u8, S2_rgb_u8), 1e-5);
nk_probe('imcolordiff', 'B', 'cie94_lab',  1, @() imcolordiff(LAB_p3, LAB2_p3, 'Standard', 'CIE94', 'isInputLab', true), 1e-6);
nk_probe('imcolordiff', 'B', 'de2000_str', 1, @() imcolordiff(LAB_p3, LAB2_p3, "Standard", "CIEDE2000", "isInputLab", true, "kL", 2), 1e-6);
nk_probe_err('imcolordiff', 'E', 'bad_std',1, @() imcolordiff(S_rgb_dbl, S2_rgb_dbl, 'Standard', 'CIE1931'));

nk_probe('deltaE', 'A', 'rgb_u8',          1, @() deltaE(S_rgb_u8, S2_rgb_u8), 1e-5);
nk_probe('deltaE', 'A', 'rgb_dbl',         1, @() deltaE(S_rgb_dbl, S2_rgb_dbl), 1e-5);
nk_probe('deltaE', 'B', 'input_lab',       1, @() deltaE(LAB_img, LAB_img * 0.95, 'isInputLab', true), 1e-6);
nk_probe_err('deltaE', 'E', 'size_mismatch', 1, @() deltaE(S_rgb_u8, RGB_u8));

nk_probe('illumwhite', 'A', 'rgb_u8_def',  1, @() illumwhite(RGB_u8), 1e-8);
nk_probe('illumwhite', 'A', 'top_pct',     1, @() illumwhite(RGB_dbl, 5), 1e-8);
nk_probe('illumwhite', 'B', 'masked_str',  1, @() illumwhite(RGB_u8, 2, "Mask", BW), 1e-8);
nk_probe_err('illumwhite', 'E', 'bad_2d',  1, @() illumwhite(I_u8));

nk_probe('illumgray', 'A', 'rgb_u8_def',   1, @() illumgray(RGB_u8), 1e-8);
nk_probe('illumgray', 'A', 'pct_bounds',   1, @() illumgray(RGB_dbl, [5, 5]), 1e-8);
nk_probe('illumgray', 'B', 'norm_mask',    1, @() illumgray(RGB_u8, [2, 2], 'Norm', 2, 'Mask', BW), 1e-8);
nk_probe_err('illumgray', 'E', 'bad_2d',   1, @() illumgray(I_u8));

nk_probe('illumpca', 'A', 'rgb_u8_def',    1, @() illumpca(RGB_u8), 1e-8);
nk_probe('illumpca', 'A', 'pct_dbl',       1, @() illumpca(RGB_dbl, 5.0), 1e-8);
nk_probe('illumpca', 'B', 'masked_str',    1, @() illumpca(RGB_u8, 4.0, "Mask", BW), 1e-8);
nk_probe_err('illumpca', 'E', 'bad_2d',    1, @() illumpca(I_u8));

nk_probe('chromadapt', 'A', 'rgb_u8_def',  1, @() chromadapt(S_rgb_u8, [0.55, 0.58, 0.62]));
nk_probe('chromadapt', 'B', 'lin_vonkries',1, @() chromadapt(S_rgb_dbl, [0.9, 1.0, 0.85], 'ColorSpace', 'linear-rgb', 'Method', 'vonkries'), 1e-8);
nk_probe('chromadapt', 'B', 'adobe_simple',1, @() chromadapt(S_rgb_dbl, [0.6, 0.6, 0.55], "ColorSpace", "adobe-rgb-1998", "Method", "simple"), 1e-8);
nk_probe('chromadapt', 'D', 'sng_u16',     1, @() {chromadapt(S_rgb_sng, [0.5, 0.6, 0.55]), chromadapt(S_rgb_u16, [0.5, 0.6, 0.55])}, 1e-4);
nk_probe_err('chromadapt', 'E', 'bad_mth', 1, @() chromadapt(S_rgb_dbl, [0.5, 0.5, 0.5], 'Method', 'invalid_mth'));

%% ========================================================================
%% Colormaps (15 builtin maps) & Colormap Utilities / LUTs
%% ========================================================================
nk_probe('autumn', 'A', 'n8_n1',           1, @() {autumn(8), autumn(1)}, 1e-11);
nk_probe('autumn', 'D', 'empty_0',         1, @() autumn(0));
nk_probe_err('autumn', 'E', 'too_many_in', 1, @() autumn(8, 2));

nk_probe('bone',   'A', 'n8_n1',           1, @() {bone(8), bone(1)}, 1e-11);
nk_probe('bone',   'D', 'empty_0',         1, @() bone(0));
nk_probe_err('bone',   'E', 'too_many_in', 1, @() bone(8, 2));

nk_probe('cool',   'A', 'n8_n1',           1, @() {cool(8), cool(1)}, 1e-11);
nk_probe('cool',   'D', 'empty_0',         1, @() cool(0));
nk_probe_err('cool',   'E', 'too_many_in', 1, @() cool(8, 2));

nk_probe('copper', 'A', 'n8_n1',           1, @() {copper(8), copper(1)}, 1e-11);
nk_probe('copper', 'D', 'empty_0',         1, @() copper(0));
nk_probe_err('copper', 'E', 'too_many_in', 1, @() copper(8, 2));

nk_probe('flag',   'A', 'n8_n5',           1, @() {flag(8), flag(5)}, 1e-11);
nk_probe('flag',   'D', 'empty_0',         1, @() flag(0));
nk_probe_err('flag',   'E', 'too_many_in', 1, @() flag(8, 2));

nk_probe('gray',   'A', 'n8_n1',           1, @() {gray(8), gray(1)}, 1e-11);
nk_probe('gray',   'D', 'empty_0',         1, @() gray(0));
nk_probe_err('gray',   'E', 'too_many_in', 1, @() gray(8, 2));

nk_probe('hot',    'A', 'n8_n1',           1, @() {hot(8), hot(1)}, 1e-11);
nk_probe('hot',    'D', 'empty_0',         1, @() hot(0));
nk_probe_err('hot',    'E', 'too_many_in', 1, @() hot(8, 2));

nk_probe('hsv',    'A', 'n8_n1',           1, @() {hsv(8), hsv(1)}, 1e-11);
nk_probe('hsv',    'D', 'empty_0',         1, @() hsv(0));
nk_probe_err('hsv',    'E', 'too_many_in', 1, @() hsv(8, 2));

nk_probe('lines',  'A', 'n8_n3',           1, @() {lines(8), lines(3)}, 1e-11);
nk_probe('lines',  'D', 'empty_0',         1, @() lines(0));
nk_probe_err('lines',  'E', 'too_many_in', 1, @() lines(8, 2));

nk_probe('pink',   'A', 'n8_n1',           1, @() {pink(8), pink(1)}, 1e-11);
nk_probe('pink',   'D', 'empty_0',         1, @() pink(0));
nk_probe_err('pink',   'E', 'too_many_in', 1, @() pink(8, 2));

nk_probe('prism',  'A', 'n8_n4',           1, @() {prism(8), prism(4)}, 1e-11);
nk_probe('prism',  'D', 'empty_0',         1, @() prism(0));
nk_probe_err('prism',  'E', 'too_many_in', 1, @() prism(8, 2));

nk_probe('spring', 'A', 'n8_n1',           1, @() {spring(8), spring(1)}, 1e-11);
nk_probe('spring', 'D', 'empty_0',         1, @() spring(0));
nk_probe_err('spring', 'E', 'too_many_in', 1, @() spring(8, 2));

nk_probe('summer', 'A', 'n8_n1',           1, @() {summer(8), summer(1)}, 1e-11);
nk_probe('summer', 'D', 'empty_0',         1, @() summer(0));
nk_probe_err('summer', 'E', 'too_many_in', 1, @() summer(8, 2));

nk_probe('white',  'A', 'n8_n1',           1, @() {white(8), white(1)}, 1e-11);
nk_probe('white',  'D', 'empty_0',         1, @() white(0));
nk_probe_err('white',  'E', 'too_many_in', 1, @() white(8, 2));

nk_probe('winter', 'A', 'n8_n1',           1, @() {winter(8), winter(1)}, 1e-11);
nk_probe('winter', 'D', 'empty_0',         1, @() winter(0));
nk_probe_err('winter', 'E', 'too_many_in', 1, @() winter(8, 2));

nk_probe('brighten', 'A', 'pos_and_neg',   1, @() {brighten(cmap8, 0.5), brighten(cmap8, -0.4)}, 1e-11);
nk_probe('brighten', 'D', 'zero_beta',     1, @() brighten(hot(6), 0.0), 1e-11);
nk_probe_err('brighten', 'E', 'bad_beta',  1, @() brighten(cmap8, 1.5));

nk_probe('cmunique', 'A', 'ind_u8_1out',   1, @() cmunique(X_u8(1:6, 1:6), [cmap8; cmap8(1:2, :)]));
nk_probe('cmunique', 'C', 'ind_dbl_2out',  2, @() cmunique(X_dbl(1:6, 1:6), [cmap8; cmap8(1:2, :)]), 1e-11);
nk_probe('cmunique', 'C', 'rgb_u8_2out',   2, @() cmunique(S_rgb_u8), 1e-11);
nk_probe_err('cmunique', 'E', 'no_args',   1, @() cmunique());

nk_probe('contrast', 'A', 'dbl_m8',        1, @() contrast(I_dbl, 8), 1e-10);
nk_probe('contrast', 'D', 'u8_m12',        1, @() contrast(double(I_u8), 12), 1e-10);
nk_probe_err('contrast', 'E', 'no_args',   1, @() contrast());

nk_probe('wcodemat', 'A', 'default_16',    1, @() wcodemat(M_raw));
nk_probe('wcodemat', 'B', 'row_col_mat',   1, @() {wcodemat(M_raw, 12, 'row', 1), wcodemat(M_raw, 12, 'col', 0), wcodemat(M_raw, 10, 'mat', 0)});
nk_probe_err('wcodemat', 'E', 'bad_opt',   1, @() wcodemat(M_raw, 16, 'bad_mode', 1));

nk_probe('intlut', 'A', 'u8_invert',       1, @() intlut(I_u8(1:6, 1:6), lut_u8));
nk_probe('intlut', 'D', 'u16_and_i16',     1, @() {intlut(I_u16(1:4, 1:4), lut_u16), intlut(I_i16(1:4, 1:4), lut_i16)});
nk_probe_err('intlut', 'E', 'bad_len',     1, @() intlut(I_u8(1:4, 1:4), uint8(1:10)));

nk_probe('makelut', 'A', 'nhood2',         1, @() makelut(@(nh) sum(nh(:)) >= 2, 2));
nk_probe('makelut', 'A', 'nhood3_len_sum', 1, @() [numel(makelut(@(nh) nh(2, 2) == 1 && sum(nh(:)) >= 4, 3)), sum(makelut(@(nh) nh(2, 2) == 1 && sum(nh(:)) >= 4, 3))]);
nk_probe_err('makelut', 'E', 'bad_n4',     1, @() makelut(@(nh) any(nh(:)), 4));

nk_probe('bwlookup', 'A', 'lut2_bw',       1, @() bwlookup(BW(1:8, 1:8), blut2));
nk_probe('bwlookup', 'A', 'lut3_bw',       1, @() bwlookup(BW(1:8, 1:8), makelut(@(nh) nh(2, 2) == 1 && sum(nh(:)) >= 3, 3)));
nk_probe('bwlookup', 'D', 'u8_in',         1, @() bwlookup(uint8(BW(1:6, 1:6)), uint8(blut2)));
nk_probe_err('bwlookup', 'E', 'bad_lut',   1, @() bwlookup(BW, [1, 0, 1]));

nk_probe('applylut', 'A', 'lut2_bw',       1, @() applylut(BW(1:8, 1:8), blut2));
nk_probe('applylut', 'A', 'lut3_bw',       1, @() applylut(BW(1:8, 1:8), makelut(@(nh) sum(nh(:)) >= 5, 3)));
nk_probe_err('applylut', 'E', 'bad_lut',   1, @() applylut(BW, [1, 0, 1]));
