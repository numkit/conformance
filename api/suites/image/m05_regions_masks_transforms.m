% SPDX-License-Identifier: 0BSD
% Clean-room 5-Axis MATLAB R2025b API conformance probes:
% Image 05 — Connected Components, Region Properties, Label Overlays, ROI Masks, GLCM & 2D Transforms (29 functions).

F = nk_api_fixtures(); %#ok<NASGU>

% 16x16 binary fixture with 3 components (Component 1 has an interior 2x2 hole)
BW = false(16, 16);
BW(3:8, 3:8)     = true;
BW(5:6, 5:6)     = false;
BW(11:14, 10:14) = true;
BW(12:13, 3:4)   = true;

% Compact 8x8 grayscale, RGB, binary & multi-label fixtures
[X8, Y8] = meshgrid(0:7, 0:7);
I8_u8    = uint8(mod(23 * X8 + 17 * Y8 + 30, 256));
I8_dbl   = double(I8_u8) / 255.0;
RGB8_u8  = cat(3, I8_u8, uint8(255) - I8_u8, uint8(mod(9 * X8 + 29 * Y8 + 50, 256)));

BW8a = false(8, 8);
BW8a(2:4, 2:4) = true;
BW8a(6:7, 5:7) = true;
BW8b = false(8, 8);
BW8b(2:5, 3:5) = true;
BW8b(6:7, 6:7) = true;
L8a  = bwlabel(BW8a, 8);
L8b  = bwlabel(BW8b, 8);

mask8_in = false(8, 8);
mask8_in(4:5, 4:5) = true;

% 5x5x5 3D binary volumes
V5a_bw = false(5, 5, 5);
V5a_bw(1:2, 1:2, 1:2) = true;
V5a_bw(4:5, 4:5, 4:5) = true;
V5b_bw = false(5, 5, 5);
V5b_bw(1:2, 1:2, 2:3) = true;
V5b_bw(4:5, 4:5, 4:5) = true;

% Diagonal line binary fixture (12x12) for Hough pipeline
BW_line = false(12, 12);
for k = 2:11
    BW_line(k, k) = true;
    BW_line(7, k) = true;
end

% Polyline fixtures for reducepoly
t_vec  = linspace(0, pi, 15)';
poly2d = [t_vec, sin(t_vec)];
poly3d = [t_vec, sin(t_vec), cos(t_vec)];

%% ========================================================================
%% bwlabel, bwconncomp, cc2bw, labelmatrix, label2rgb, label2idx
%% ========================================================================
nk_probe('bwlabel', 'A', 'conn8_1out',     1, @() bwlabel(BW8a));
nk_probe('bwlabel', 'C', 'conn4_2out',     2, @() bwlabel(BW, 4));
nk_probe('bwlabel', 'D', 'empty_bw',       2, @() bwlabel(false(0, 4)));
nk_probe_err('bwlabel', 'E', 'bad_conn',   1, @() bwlabel(BW8a, 6));

nk_probe('bwconncomp', 'A', 'bw_c8_c4',    1, @() {bwconncomp(BW8a), bwconncomp(BW8a, 4)});
nk_probe('bwconncomp', 'D', 'vol3d_c6_26', 1, @() {bwconncomp(V5a_bw, 6), bwconncomp(V5a_bw, 26)});
nk_probe_err('bwconncomp', 'E', 'bad_c',   1, @() bwconncomp(BW8a, 5));

nk_probe('cc2bw', 'A', 'all_objs',         1, @() cc2bw(bwconncomp(BW)));
nk_probe('cc2bw', 'B', 'keep_idx_and_log', 1, @() {cc2bw(bwconncomp(BW), 'ObjectsToKeep', [1, 3]), cc2bw(bwconncomp(BW), "ObjectsToKeep", [false, true, false])});
nk_probe_err('cc2bw', 'E', 'idx_oob',      1, @() cc2bw(bwconncomp(BW), 'ObjectsToKeep', 10));

nk_probe('labelmatrix', 'A', 'cc2d_u8',    1, @() labelmatrix(bwconncomp(BW)));
nk_probe('labelmatrix', 'D', 'cc3d_empty', 1, @() {labelmatrix(bwconncomp(V5a_bw, 6)), labelmatrix(bwconncomp(false(4, 4)))});
nk_probe_err('labelmatrix', 'E', 'bad_in', 1, @() labelmatrix(BW));

nk_probe('label2rgb', 'A', 'default_jet',  1, @() label2rgb(L8a(1:5, 1:5)));
nk_probe('label2rgb', 'B', 'map_zero_nosh',1, @() label2rgb(L8a(1:5, 1:5), spring(2), [0, 0, 0], 'noshuffle'));
nk_probe('label2rgb', 'B', 'triplets_nv',  1, @() label2rgb(L8a, 'hot', 'k', 'noshuffle', "OutputFormat", "triplets"), 1e-11);
nk_probe_err('label2rgb', 'E', 'neg_lbl',  1, @() label2rgb([-1, 0; 1, 2]));

nk_probe('label2idx', 'A', 'lbl8_cell',    1, @() label2idx(L8a));
nk_probe('label2idx', 'D', 'u8_u16_zeros', 1, @() {label2idx(uint8(L8a)), label2idx(uint16(L8b)), label2idx(zeros(4, 4))});
nk_probe_err('label2idx', 'E', 'logical_err', 1, @() label2idx(BW8a));

%% ========================================================================
%% labeloverlay, imoverlay, boundarymask, bwboundaries, bwtraceboundary, regionprops
%% ========================================================================
nk_probe('labeloverlay', 'A', 'gray_lbl',  1, @() labeloverlay(I8_u8(1:5, 1:5), L8a(1:5, 1:5)));
nk_probe('labeloverlay', 'B', 'rgb_nv_str',1, @() labeloverlay(RGB8_u8(1:5, 1:5, :), L8a(1:5, 1:5), "Colormap", [1, 0, 0; 0, 1, 0], "Transparency", 0.4, "IncludedLabels", [1]));
nk_probe_err('labeloverlay', 'E', 'sz_err',1, @() labeloverlay(I8_u8, BW));

nk_probe('imoverlay', 'A', 'gray_red',     1, @() imoverlay(I8_u8(1:5, 1:5), BW8a(1:5, 1:5), 'red'));
nk_probe('imoverlay', 'B', 'rgb_vec_str',  1, @() {imoverlay(RGB8_u8(1:4, 1:4, :), BW8a(1:4, 1:4), [0.1, 0.8, 0.2]), imoverlay(I8_dbl(1:4, 1:4), BW8a(1:4, 1:4), "cyan")});
nk_probe_err('imoverlay', 'E', 'sz_err',   1, @() imoverlay(I8_u8, BW, 'red'));

nk_probe('boundarymask', 'A', 'lbl_c8_c4', 1, @() {boundarymask(L8a), boundarymask(BW8a, 4)});
nk_probe_err('boundarymask', 'E', 'bad_c', 1, @() boundarymask(L8a, 6));

nk_probe('bwboundaries', 'A', 'holes_def', 1, @() bwboundaries(BW));
nk_probe('bwboundaries', 'B', 'c4_noholes',1, @() bwboundaries(BW, 4, 'noholes'));
nk_probe('bwboundaries', 'C', 'adj_4out',  4, @() bwboundaries(BW, 8, "holes"));
nk_probe_err('bwboundaries', 'E', 'bad_op',1, @() bwboundaries(BW, 8, 'bad_holes_flag'));

nk_probe('bwtraceboundary', 'A', 'cw_east',1, @() bwtraceboundary(BW, [3, 3], 'E'));
nk_probe('bwtraceboundary', 'B', 'ccw_lim',1, @() bwtraceboundary(BW, [3, 3], "S", 4, 10, "counterclockwise"));
nk_probe_err('bwtraceboundary', 'E', 'dir',1, @() bwtraceboundary(BW, [3, 3], 'BAD_STEP'));

nk_probe('regionprops', 'A', 'geom_bw',    1, @() regionprops(BW, 'Area', 'Centroid', 'BoundingBox'), 1e-10);
nk_probe('regionprops', 'B', 'cc_topo',    1, @() regionprops(bwconncomp(BW), 'FilledArea', 'EulerNumber', 'Perimeter'), 1e-8);
nk_probe('regionprops', 'B', 'gray_stats', 1, @() regionprops(L8a, I8_u8, 'MeanIntensity', 'MinIntensity', 'MaxIntensity', 'WeightedCentroid'), 1e-10);
nk_probe_err('regionprops', 'E', 'bad_prp',1, @() regionprops(BW, 'UnknownPropertyXYZ'));

%% ========================================================================
%% regionfill, roipoly, roicolor, poly2mask, reducepoly, jaccard, dice
%% ========================================================================
nk_probe('regionfill', 'A', 'mask_dbl',    1, @() regionfill(I8_dbl, mask8_in), 1e-10);
nk_probe('regionfill', 'A', 'poly_xy_u8',  1, @() regionfill(I8_u8, [3, 6, 6, 3], [3, 3, 6, 6]));
nk_probe_err('regionfill', 'E', 'rgb_err', 1, @() regionfill(RGB8_u8, mask8_in));

nk_probe('roipoly', 'A', 'img_cr',         1, @() roipoly(I8_u8, [2, 7, 7, 2], [2, 2, 6, 6]));
nk_probe('roipoly', 'A', 'mn_cr',          1, @() roipoly(8, 10, [2, 8, 5], [2, 2, 7]));
nk_probe('roipoly', 'C', 'world_xy_3out',  3, @() roipoly([0, 8], [0, 8], I8_u8, [2, 6, 6, 2], [2, 2, 6, 6]), 1e-11);
nk_probe_err('roipoly', 'E', 'cr_len_err', 1, @() roipoly(8, 8, [1, 5, 5], [1, 5]));

nk_probe('roicolor', 'A', 'low_high',      1, @() roicolor(I8_u8, 60, 180));
nk_probe('roicolor', 'A', 'val_vec',       1, @() roicolor(I8_u8, [I8_u8(1, 1), I8_u8(3, 4), I8_u8(6, 7)]));
nk_probe_err('roicolor', 'E', 'one_arg',   1, @() roicolor(I8_u8));

nk_probe('poly2mask', 'A', 'rect_8x8',     1, @() poly2mask([2, 7, 7, 2], [2, 2, 6, 6], 8, 8));
nk_probe('poly2mask', 'D', 'subpix_tri',   1, @() poly2mask([1.5, 7.5, 4.5], [1.5, 2.0, 6.8], 8, 9));
nk_probe_err('poly2mask', 'E', 'neg_dim',  1, @() poly2mask([1, 3, 2], [1, 1, 3], -4, 8));

nk_probe('reducepoly', 'A', 'poly2d_def',  1, @() reducepoly(poly2d), 1e-10);
nk_probe('reducepoly', 'B', 'poly2d_tol',  1, @() reducepoly(poly2d, 0.05), 1e-10);
nk_probe_err('reducepoly', 'E', 'poly3d_err', 1, @() reducepoly(poly3d, 0.08));

nk_probe('jaccard', 'A', 'bw_2d_3d',       1, @() [jaccard(BW8a, BW8b), jaccard(V5a_bw, V5b_bw)], 1e-11);
nk_probe('jaccard', 'D', 'multilabel',     1, @() jaccard(L8a, L8b), 1e-11);
nk_probe_err('jaccard', 'E', 'sz_err',     1, @() jaccard(BW8a, BW));

nk_probe('dice', 'A', 'bw_2d_3d',          1, @() [dice(BW8a, BW8b), dice(V5a_bw, V5b_bw)], 1e-11);
nk_probe('dice', 'D', 'multilabel',        1, @() dice(L8a, L8b), 1e-11);
nk_probe_err('dice', 'E', 'sz_err',        1, @() dice(BW8a, BW));

%% ========================================================================
%% graycomatrix, graycoprops, dct2, idct2, dctmtx, normxcorr2
%% ========================================================================
nk_probe('graycomatrix', 'A', 'u8_def',    1, @() graycomatrix(I8_u8));
nk_probe('graycomatrix', 'C', 'nv_2out',   2, @() graycomatrix(I8_dbl, 'NumLevels', 4, 'Offset', [0, 1; -1, 1], 'Symmetric', true, 'GrayLimits', [0, 1]));
nk_probe_err('graycomatrix', 'E', 'bad_nv',1, @() graycomatrix(I8_u8, 'UnknownNV', 1));

nk_probe('graycoprops', 'A', 'all_def',    1, @() graycoprops(graycomatrix(I8_u8, 'NumLevels', 4)), 1e-10);
nk_probe('graycoprops', 'B', 'subset_cell',1, @() graycoprops(graycomatrix(I8_u8, 'NumLevels', 4, 'Offset', [0, 1; -1, 0]), {'Contrast', 'Energy'}), 1e-10);
nk_probe_err('graycoprops', 'E', 'bad_p',  1, @() graycoprops(graycomatrix(I8_u8, 'NumLevels', 4), 'InvalidStat'));

nk_probe('dct2', 'A', 'mat_6x6',           1, @() dct2(I8_dbl(1:6, 1:6)), 1e-10);
nk_probe('dct2', 'A', 'pad_mn_and_vec',    1, @() {dct2(I8_dbl(1:4, 1:4), 5, 6), dct2(I8_dbl(1:4, 1:4), [6, 5])}, 1e-10);
nk_probe_err('dct2', 'E', 'bad_3d',        1, @() dct2(RGB8_u8));

nk_probe('idct2', 'A', 'roundtrip_6x6',    1, @() idct2(dct2(I8_dbl(1:6, 1:6))), 1e-10);
nk_probe('idct2', 'A', 'pad_mn_and_vec',   1, @() {idct2(dct2(I8_dbl(1:4, 1:4)), 4, 5), idct2(dct2(I8_dbl(1:4, 1:4)), [5, 4])}, 1e-10);
nk_probe_err('idct2', 'E', 'bad_3d',       1, @() idct2(ones(3, 3, 3)));

nk_probe('dctmtx', 'A', 'n4_n6',           1, @() {dctmtx(4), dctmtx(6)}, 1e-11);
nk_probe('dctmtx', 'D', 'orthogonality',   1, @() dctmtx(5) * dctmtx(5)', 1e-11);
nk_probe_err('dctmtx', 'E', 'neg_n',       1, @() dctmtx(-3));

nk_probe('normxcorr2', 'A', 'tpl3_in_8x8', 1, @() normxcorr2(I8_dbl(3:5, 3:5), I8_dbl), 1e-10);
nk_probe('normxcorr2', 'D', 'u8_inputs',   1, @() normxcorr2(I8_u8(2:4, 3:6), I8_u8), 1e-10);
nk_probe_err('normxcorr2', 'E', 'flat_tpl',1, @() normxcorr2(ones(3, 3), I8_dbl));

%% ========================================================================
%% hough, houghpeaks, houghlines, phantom
%% ========================================================================
nk_probe('hough', 'A', 'line12_1out',      1, @() hough(BW_line));
nk_probe('hough', 'C', 'rho_theta_3out',   3, @() hough(BW_line, "RhoResolution", 1.5, "Theta", -90:15:75), 1e-10);
nk_probe_err('hough', 'E', 'bad_theta',    1, @() hough(BW_line, 'Theta', -95:10:95));

nk_probe('houghpeaks', 'A', 'top2_def',    1, @() houghpeaks(hough(BW_line, 'Theta', -90:15:75), 2));
nk_probe('houghpeaks', 'B', 'thresh_nh',   1, @() houghpeaks(hough(BW_line, 'Theta', -90:15:75), 3, "Threshold", 3, "NHoodSize", [3, 3]));
nk_probe_err('houghpeaks', 'E', 'even_nh', 1, @() houghpeaks(hough(BW_line), 2, 'NHoodSize', [4, 3]));

nk_probe('houghlines', 'A', 'extract_seg', 1, @() h_houghlines_run(BW_line, 2, 3), 1e-10);
nk_probe('houghlines', 'B', 'gap_minlen',  1, @() h_houghlines_run(BW_line, 4, 4), 1e-10);
nk_probe_err('houghlines', 'E', 'neg_gap', 1, @() h_houghlines_run(BW_line, -1, 3));

nk_probe('phantom', 'A', 'mod_shepp_8',    1, @() phantom(8), 1e-10);
nk_probe('phantom', 'B', 'shepp_str_2out', 2, @() phantom("Shepp-Logan", 8), 1e-10);
nk_probe('phantom', 'D', 'custom_ellipse', 1, @() phantom([1.0, 0.6, 0.8, 0.0, 0.0, 30.0], 8), 1e-10);
nk_probe_err('phantom', 'E', 'bad_def',    1, @() phantom('UnknownPhantom', 8));

%% ========================================================================
%% Local helpers
%% ========================================================================
function lines_out = h_houghlines_run(bw, gap, minlen)
    [H, T, R] = hough(bw, 'Theta', -90:15:75);
    P = houghpeaks(H, 2, 'Threshold', 3);
    lines_out = houghlines(bw, T, R, P, 'FillGap', gap, 'MinLength', minlen);
end
