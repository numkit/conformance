% SPDX-License-Identifier: 0BSD
% Clean-room 5-Axis MATLAB R2025b API conformance probes:
% Image 06 — 2D/3D Geometric Transforms, Pyramids, Fusion, Quality Metrics, Noise & File I/O (26 functions).

F = nk_api_fixtures(); %#ok<NASGU>

% Compact deterministic 8x8, 16x16, 32x32, 64x64 2D and 4x4x4..32x32x32 3D fixtures
[X8, Y8]   = meshgrid(0:7, 0:7);
I8_u8      = uint8(mod(29 * X8 + 17 * Y8 + 20, 256));
I8b_u8     = uint8(mod(29 * X8 + 17 * Y8 + 35, 256));
I8_u16     = uint16(I8_u8) * uint16(257);
I8_dbl     = double(I8_u8) / 255.0;
I8b_dbl    = double(I8b_u8) / 255.0;
I8_sng     = single(I8_dbl);
BW8        = I8_u8 > uint8(120);
RGB8_u8    = cat(3, I8_u8, uint8(255) - I8_u8, I8b_u8);
RGB8_dbl   = double(RGB8_u8) / 255.0;
RGB8b_dbl  = min(RGB8_dbl + 0.05, 1.0);

cmap8      = [0.05, 0.05, 0.10; 0.80, 0.15, 0.15; 0.15, 0.75, 0.20; 0.20, 0.25, 0.85; ...
              0.85, 0.75, 0.15; 0.75, 0.20, 0.75; 0.20, 0.80, 0.80; 0.95, 0.95, 0.90];
Xind8_u8   = uint8(mod(X8 + 2 * Y8, 8));

[X16, Y16] = meshgrid(0:15, 0:15);
I16_u8     = uint8(mod(15 * X16 + 21 * Y16 + 12, 256));
I16b_u8    = uint8(min(double(I16_u8) + 12, 255));
I16_dbl    = double(I16_u8) / 255.0;
I16b_dbl   = double(I16b_u8) / 255.0;

[X32, Y32] = meshgrid(linspace(0, 1, 32), linspace(0, 1, 32));
I32_dbl    = 0.5 * X32 + 0.5 * Y32;
I32b_dbl   = min(I32_dbl + 0.04 * sin(6 * X32), 1.0);

[X64, Y64] = meshgrid(linspace(0, 1, 64), linspace(0, 1, 64));
I64_dbl    = 0.45 * X64 + 0.45 * Y64 + 0.05;
I64_u8     = im2uint8(I64_dbl);
I64b_u8    = uint8(min(double(I64_u8) + 10, 255));

% 3D volumes (4x4x4, 8x8x8, 16x16x16, 32x32x32)
V4_u8      = uint8(reshape(mod((1:64) * 37 + 15, 256), 4, 4, 4));
V4b_u8     = uint8(min(double(V4_u8) + 15, 255));
V4_dbl     = double(V4_u8) / 255.0;
V8_dbl     = reshape(linspace(0.05, 0.95, 512), 8, 8, 8);
V8b_dbl    = min(V8_dbl + 0.03, 1.0);
V16_dbl    = reshape(linspace(0.05, 0.95, 4096), 16, 16, 16);
V16b_dbl   = min(V16_dbl + 0.04, 1.0);
V32_u8     = uint8(reshape(mod((1:32768) * 19 + 7, 256), 32, 32, 32));
V32b_u8    = uint8(min(double(V32_u8) + 12, 255));

%% ========================================================================
%% imresize, imresize3, imrotate, imrotate3, imcrop, imcrop3, imtranslate
%% ========================================================================
nk_probe('imresize', 'A', 'scale_and_sz',  1, @() {imresize(I8_u8, 0.5), imresize(I8_dbl, [4, 6]), imresize(I8_dbl, [4, NaN])}, 1e-10);
nk_probe('imresize', 'B', 'methods_nv',    1, @() { ...
    imresize(I8_dbl, 0.5, 'nearest'), ...
    imresize(I8_dbl, 0.5, 'bilinear'), ...
    imresize(I8_dbl, 0.5, 'bicubic', 'Antialiasing', false), ...
    imresize(I8_dbl, 0.5, "lanczos3")}, 1e-10);
nk_probe('imresize', 'C', 'ind_cmap_2out', 2, @() imresize(Xind8_u8, cmap8, 0.5, 'Colormap', 'original'), 1e-10);
nk_probe('imresize', 'D', 'rgb_log_sng',   1, @() {imresize(RGB8_u8, 0.5, 'bilinear'), imresize(BW8, 0.5, 'nearest'), imresize(I8_sng, [3, 3])}, 1e-5);
nk_probe_err('imresize', 'E', 'zero_scale',1, @() imresize(I8_u8, 0));

nk_probe('imresize3', 'A', 'scale_and_sz', 1, @() {imresize3(V4_u8, 0.5), imresize3(V4_dbl, [3, 4, 2])}, 1e-10);
nk_probe('imresize3', 'B', 'methods_nv',   1, @() { ...
    imresize3(V4_dbl, 0.5, 'nearest'), ...
    imresize3(V4_dbl, 0.5, 'linear'), ...
    imresize3(V4_dbl, 0.5, "cubic", "Antialiasing", false)}, 1e-10);
nk_probe_err('imresize3', 'E', 'bad_mth',  1, @() imresize3(V4_u8, 0.5, '__bad__'));

nk_probe('imrotate', 'A', 'rot90_and_rgb', 1, @() {imrotate(I8_u8(1:4, 1:5), 90), imrotate(RGB8_u8(1:4, 1:4, :), 180)});
nk_probe('imrotate', 'B', 'crop_loose_str',1, @() {imrotate(I8_dbl(1:5, 1:5), 35, 'bilinear', 'crop'), imrotate(I8_dbl(1:4, 1:4), -30, "bicubic", "loose")}, 1e-10);
nk_probe('imrotate', 'D', 'logical_bw',    1, @() imrotate(BW8(1:5, 1:5), 45, 'nearest', 'crop'));
nk_probe_err('imrotate', 'E', 'bad_mth',   1, @() imrotate(I8_u8, 30, 'bad_interp'));

nk_probe('imrotate3', 'A', 'z90_u8',       1, @() imrotate3(V4_u8, 90, [0, 0, 1]));
nk_probe('imrotate3', 'B', 'lin_crop_fill',1, @() imrotate3(V4_dbl, 35, [1, 1, 0], "linear", "crop", "FillValues", 0.25), 1e-10);
nk_probe_err('imrotate3', 'E', 'bad_mth',  1, @() imrotate3(V4_u8, 45, [0, 0, 1], '__bad__'));

nk_probe('imcrop', 'A', 'gray_and_rgb',    1, @() {imcrop(I8_u8, [2, 3, 3, 2]), imcrop(RGB8_u8, [2, 2, 2, 3])});
nk_probe('imcrop', 'A', 'ind_cmap',        1, @() imcrop(Xind8_u8, cmap8, [2, 2, 3, 3]));
nk_probe('imcrop', 'C', 'subpix_2out',     2, @() imcrop(I8_dbl, [2.2, 1.8, 3.0, 2.5]), 1e-11);
nk_probe('imcrop', 'C', 'world_4out',      4, @() imcrop([0, 8], [0, 8], I8_u8, [2, 2, 3, 3]), 1e-11);
nk_probe_err('imcrop', 'E', 'bad_rect',    1, @() imcrop(I8_u8, [1, 2]));

nk_probe('imcrop3', 'A', 'cuboid_u8_dbl',  1, @() {imcrop3(V4_u8, [2, 1, 2, 2, 2, 1]), imcrop3(V8_dbl, [2, 3, 2, 3, 2, 4])}, 1e-11);
nk_probe_err('imcrop3', 'E', 'bad_cuboid', 1, @() imcrop3(V4_u8, [1, 1, 1, 2]));

nk_probe('imtranslate', 'A', 'int_shift',  1, @() imtranslate(I8_u8(1:5, 1:5), [2, -1]));
nk_probe('imtranslate', 'B', 'subpix_full',1, @() imtranslate(I8_dbl(1:4, 1:4), [1.5, 0.5], "bilinear", "OutputView", "full", "FillValues", 0.1), 1e-10);
nk_probe('imtranslate', 'D', 'rgb_and_3d', 1, @() {imtranslate(RGB8_u8(1:4, 1:4, :), [1, 1], 'FillValues', [10; 20; 30]), imtranslate(V4_dbl, [1.0, -1.0, 0.5], 'linear')}, 1e-10);
nk_probe_err('imtranslate', 'E', 'bad_t3', 1, @() imtranslate(I8_u8, [1, 2, 3]));

%% ========================================================================
%% impyramid, imsplit, imfuse, checkerboard, axes2pix, iptnum2ordinal
%% ========================================================================
nk_probe('impyramid', 'A', 'reduce_u8_rgb',1, @() {impyramid(I8_u8, 'reduce'), impyramid(RGB8_u8, 'reduce')});
nk_probe('impyramid', 'B', 'expand_str',   1, @() impyramid(I8_dbl(1:4, 1:4), "expand"), 1e-10);
nk_probe_err('impyramid', 'E', 'bad_dir',  1, @() impyramid(I8_u8, 'upsample'));

nk_probe('imsplit', 'A', 'gray_1out',      1, @() imsplit(I8_u8(1:4, 1:4)));
nk_probe('imsplit', 'C', 'rgb_3out',       3, @() imsplit(RGB8_u8(1:4, 1:4, :)));
nk_probe('imsplit', 'C', 'ch4_4out',       4, @() imsplit(reshape(uint8(1:64), 4, 4, 4)));
nk_probe_err('imsplit', 'E', 'too_many_c', 4, @() imsplit(RGB8_u8));

nk_probe('imfuse', 'A', 'falsecolor_def',  1, @() imfuse(I8_u8(1:5, 1:5), I8b_u8(1:5, 1:5)));
nk_probe('imfuse', 'B', 'blend_diff_mont', 1, @() { ...
    imfuse(I8_u8(1:4, 1:4), I8b_u8(1:4, 1:4), 'blend', 'Scaling', 'joint'), ...
    imfuse(I8_u8(1:4, 1:4), I8b_u8(1:4, 1:4), 'diff', 'Scaling', 'independent'), ...
    imfuse(I8_u8(1:4, 1:4), I8b_u8(1:4, 1:4), 'montage')});
nk_probe('imfuse', 'B', 'red_cyan_str',    1, @() imfuse(I8_u8(1:4, 1:4), I8b_u8(1:4, 1:4), "falsecolor", "ColorChannels", "red-cyan"));
nk_probe_err('imfuse', 'E', 'bad_method',  1, @() imfuse(I8_u8, I8b_u8, 'unknown_fuse'));

nk_probe('checkerboard', 'A', 'n2_def',    1, @() checkerboard(2), 1e-11);
nk_probe('checkerboard', 'A', 'n2_p2_q3',  1, @() checkerboard(2, 2, 3), 1e-11);
nk_probe_err('checkerboard', 'E', 'neg_n', 1, @() checkerboard(-2));

nk_probe('axes2pix', 'A', 'multi_pts',     1, @() axes2pix(10, [1, 10], [1, 5.5, 10]), 1e-11);
nk_probe('axes2pix', 'D', 'dim1_degen',    1, @() [axes2pix(1, [5, 5], [5, 8]), axes2pix(8, [0, 14], [0, 7, 14])], 1e-11);
nk_probe_err('axes2pix', 'E', 'no_args',   1, @() axes2pix());

nk_probe('iptnum2ordinal', 'A', 'ordinals',1, @() { ...
    iptnum2ordinal(1), iptnum2ordinal(2), iptnum2ordinal(3), iptnum2ordinal(4), ...
    iptnum2ordinal(11), iptnum2ordinal(12), iptnum2ordinal(13), iptnum2ordinal(21), iptnum2ordinal(102)});
nk_probe_err('iptnum2ordinal', 'E', 'zero',1, @() iptnum2ordinal(0));

%% ========================================================================
%% mean2, std2, corr2, entropy, immse, psnr, ssim, multissim, multissim3
%% ========================================================================
nk_probe('mean2', 'A', 'u8_dbl_bw',        1, @() [mean2(I8_u8), mean2(I8_dbl), mean2(BW8)], 1e-11);
nk_probe_err('mean2', 'E', 'no_args',      1, @() mean2());

nk_probe('std2', 'A', 'u8_dbl_bw',         1, @() [std2(I8_u8), std2(I8_dbl), std2(BW8)], 1e-11);
nk_probe_err('std2', 'E', 'no_args',       1, @() std2());

nk_probe('corr2', 'A', 'u8_and_dbl',       1, @() [corr2(I8_u8, I8b_u8), corr2(I8_dbl, I8b_dbl)], 1e-11);
nk_probe_err('corr2', 'E', 'sz_mismatch',  1, @() corr2(I8_u8, I16_u8));

nk_probe('entropy', 'A', 'u8_dbl_bw',      1, @() [entropy(I8_u8), entropy(I8_dbl), entropy(BW8)], 1e-10);
nk_probe_err('entropy', 'E', 'cplx_err',   1, @() entropy([1 + 1i, 2]));

nk_probe('immse', 'A', 'u8_rgb_vol3d',     1, @() [immse(I8_u8, I8b_u8), immse(RGB8_dbl, RGB8b_dbl), immse(V4_u8, V4b_u8)], 1e-10);
nk_probe_err('immse', 'E', 'cls_err',      1, @() immse(I8_u8, I8_dbl));

nk_probe('psnr', 'A', 'u8_and_peak',       1, @() [psnr(I8_u8, I8b_u8), psnr(I8_dbl, I8b_dbl, 2.0)], 1e-10);
nk_probe('psnr', 'C', 'peaksnr_snr_2out',  2, @() psnr(I8_u8, I8b_u8), 1e-10);
nk_probe_err('psnr', 'E', 'neg_peak',      1, @() psnr(I8_dbl, I8b_dbl, -1.0));

nk_probe('ssim', 'A', 'u8_and_vol3d',      1, @() [ssim(I16_u8, I16b_u8), ssim(V8_dbl, V8b_dbl)], 1e-8);
nk_probe('ssim', 'C', 'nv_map_2out',       2, @() ssim(I16_dbl, I16b_dbl, "Radius", 1.0, "DynamicRange", 1.0, "Exponents", [1, 1, 1]), 1e-8);
nk_probe_err('ssim', 'E', 'sz_mismatch',   1, @() ssim(I8_u8, I16_u8));

nk_probe('multissim', 'A', 'def5_64x64',   1, @() multissim(I64_u8, I64b_u8), 1e-6);
nk_probe('multissim', 'B', 'scales3_nv',   1, @() multissim(I32_dbl, I32b_dbl, "NumScales", 3, "ScaleWeights", [0.2, 0.3, 0.5], "Sigma", 1.2), 1e-6);
nk_probe_err('multissim', 'E', 'bad_wlen', 1, @() multissim(I32_dbl, I32b_dbl, 'NumScales', 3, 'ScaleWeights', [0.5, 0.5]));

nk_probe('multissim3', 'A', 'def5_32cubed',1, @() multissim3(V32_u8, V32b_u8), 1e-5);
nk_probe('multissim3', 'B', 'scales2_nv',  1, @() multissim3(V16_dbl, V16b_dbl, "NumScales", 2, "ScaleWeights", [0.4, 0.6], "Sigma", 1.0), 1e-6);
nk_probe_err('multissim3', 'E', 'sz_err',  1, @() multissim3(ones(8, 8, 8), ones(6, 6, 6)));

%% ========================================================================
%% imnoise (deterministic zero-variance/density + statistical non-zero checks)
%% ========================================================================
nk_probe('imnoise', 'A', 'det_zero_var',   1, @() { ...
    imnoise(I8_u8, 'salt & pepper', 0), ...
    imnoise(I8_dbl, 'gaussian', 0.15, 0), ...
    imnoise(I8_dbl, "speckle", 0)}, 1e-11);
nk_probe('imnoise', 'B', 'det_localvar',   1, @() { ...
    imnoise(I8_dbl, 'localvar', zeros(8, 8)), ...
    imnoise(I8_dbl, 'localvar', [0.0, 0.5, 1.0], [0.0, 0.0, 0.0])}, 1e-11);
nk_probe('imnoise', 'D', 'stoch_invariants', 1, @() { ...
    h_imnoise_gauss_check(I64_dbl, 0.12, 0.001), ...
    h_imnoise_sp_check(I64_u8, 0.20)});
nk_probe_err('imnoise', 'E', 'neg_var',    1, @() imnoise(I8_dbl, 'gaussian', 0, -0.1));
nk_probe_err('imnoise', 'E', 'bad_type',   1, @() imnoise(I8_u8, 'pink_noise'));

%% ========================================================================
%% imwrite, imread, imfinfo (tempname PNG/BMP roundtrips with onCleanup)
%% ========================================================================
nk_probe('imwrite', 'A', 'png_gray_rgb',   1, @() h_imwrite_roundtrip(I8_u8, RGB8_u8));
nk_probe('imwrite', 'B', 'png_alpha_u16',  1, @() h_imwrite_alpha_u16(RGB8_u8, I8_u8, I8_u16));
nk_probe_err('imwrite', 'E', 'bad_ext',    1, @() imwrite(I8_u8, [tempname(), '.unknown_fmt_xyz']));

nk_probe('imread', 'A', 'png_bmp_1out',    1, @() h_imread_formats(I8_u8, RGB8_u8));
nk_probe('imread', 'C', 'ind_png_2out',    2, @() h_imread_indexed(Xind8_u8, cmap8), 1e-4);
nk_probe('imread', 'C', 'rgba_png_3out',   3, @() h_imread_alpha(RGB8_u8, I8_u8));
nk_probe_err('imread', 'E', 'missing_file',1, @() imread('__nk_nonexistent_img_99999__.png'));

nk_probe('imfinfo', 'A', 'png_gray_meta',  1, @() h_imfinfo_meta(I8_u8, 'png'));
nk_probe('imfinfo', 'B', 'png_rgb_u16_meta', 1, @() {h_imfinfo_meta(RGB8_u8, 'png'), h_imfinfo_meta(I8_u16, 'png'), h_imfinfo_meta(RGB8_u8, 'bmp')});
nk_probe_err('imfinfo', 'E', 'missing_file', 1, @() imfinfo('__nk_nonexistent_img_99999__.png'));

%% ========================================================================
%% Local helpers
%% ========================================================================
function out = h_imnoise_gauss_check(img, m, v)
    J = imnoise(img, 'gaussian', m, v);
    err_m = abs(mean(double(J(:)) - double(img(:))) - m);
    out = {class(J), size(J), err_m < 0.04};
end

function out = h_imnoise_sp_check(img, d)
    J = imnoise(img, 'salt & pepper', d);
    changed = mean(J(:) ~= img(:));
    out = {class(J), size(J), changed > 0.05 && changed < 0.35};
end

function out = h_imwrite_roundtrip(gray_u8, rgb_u8)
    f1 = [tempname(), '.png'];
    f2 = [tempname(), '.png'];
    c1 = onCleanup(@() h_rm(f1));
    c2 = onCleanup(@() h_rm(f2));
    imwrite(gray_u8, f1);
    imwrite(rgb_u8, f2, 'png');
    out = {imread(f1), imread(f2)};
end

function out = h_imwrite_alpha_u16(rgb_u8, alpha_u8, gray_u16)
    f1 = [tempname(), '.png'];
    f2 = [tempname(), '.png'];
    c1 = onCleanup(@() h_rm(f1));
    c2 = onCleanup(@() h_rm(f2));
    imwrite(rgb_u8, f1, 'png', 'Alpha', alpha_u8);
    imwrite(gray_u16, f2, 'png');
    [rgb_rt, ~, a_rt] = imread(f1);
    u16_rt = imread(f2);
    out = {isequal(rgb_rt, rgb_u8), isequal(a_rt, alpha_u8), isequal(u16_rt, gray_u16)};
end

function out = h_imread_formats(gray_u8, rgb_u8)
    f1 = [tempname(), '.png'];
    f2 = [tempname(), '.bmp'];
    c1 = onCleanup(@() h_rm(f1));
    c2 = onCleanup(@() h_rm(f2));
    imwrite(gray_u8, f1);
    imwrite(rgb_u8, f2);
    out = {imread(f1), imread(f2, 'bmp')};
end

function [x_rt, map_rt] = h_imread_indexed(x_u8, cmap)
    f1 = [tempname(), '.png'];
    c1 = onCleanup(@() h_rm(f1));
    imwrite(x_u8, cmap, f1, 'png');
    [x_rt, map_rt] = imread(f1);
end

function [rgb_rt, map_rt, alpha_rt] = h_imread_alpha(rgb_u8, alpha_u8)
    f1 = [tempname(), '.png'];
    c1 = onCleanup(@() h_rm(f1));
    imwrite(rgb_u8, f1, 'png', 'Alpha', alpha_u8);
    [rgb_rt, map_rt, alpha_rt] = imread(f1);
end

function meta = h_imfinfo_meta(img, fmt)
    f1 = [tempname(), '.', fmt];
    c1 = onCleanup(@() h_rm(f1));
    imwrite(img, f1, fmt);
    info = imfinfo(f1);
    meta = {lower(char(info.Format)), double(info.Width), double(info.Height), double(info.BitDepth), char(info.ColorType)};
end

function h_rm(p)
    if isfile(p)
        delete(p);
    end
end
