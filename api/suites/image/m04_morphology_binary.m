% SPDX-License-Identifier: 0BSD
% Clean-room 5-Axis MATLAB R2025b API conformance probes:
% Image 04 — Structuring Elements, Grayscale & Binary Morphology, Distance/Geodesic Maps & Component Filtering (36 functions).

F = nk_api_fixtures(); %#ok<NASGU>

% 16x16 binary image:
%   - Component 1: hollow ring at rows 3..8, cols 3..8 with 2x2 interior hole at (5:6, 5:6) -> area = 32
%   - Component 2: solid block at rows 11..14, cols 10..14 -> area = 20
%   - Component 3: small 2x2 speck at rows 12..13, cols 3..4 -> area = 4
BW = false(16, 16);
BW(3:8, 3:8)     = true;
BW(5:6, 5:6)     = false;
BW(11:14, 10:14) = true;
BW(12:13, 3:4)   = true;

% Border-touching 12x12 binary & grayscale fixture for imclearborder / imkeepborder
BW_bdr = false(12, 12);
BW_bdr(1:3, 1:3)   = true;   % touches top & left borders
BW_bdr(6:8, 11:12) = true;   % touches right border
BW_bdr(6:8, 5:7)   = true;   % strictly interior
I_bdr_u8 = uint8(BW_bdr) * uint8(180) + uint8(20);

% Compact 8x8 grayscale with two distinct interior regional extrema
I8_u8 = uint8([ ...
    20,  25,  30,  25,  20,  18,  15,  12; ...
    25,  90,  95,  40,  22,  20,  18,  15; ...
    30, 100, 220,  50,  25,  30,  25,  18; ...
    25,  45,  55,  35,  28,  40,  30,  20; ...
    20,  25,  28,  30,  35,  80,  70,  25; ...
    18,  20,   5,  25,  45, 190,  85,  30; ...
    15,  18,  22,  25,  35,  75,  60,  25; ...
    12,  15,  18,  20,  22,  28,  24,  18]);
I8_dbl = double(I8_u8) / 255.0;
I8_sng = single(I8_dbl);

% Grayscale 8x8 with dark interior basin ("hole") for grayscale imfill(..., 'holes')
I8_hole_u8 = uint8(40) * ones(8, 8, 'uint8');
I8_hole_u8(2:7, 2:7) = uint8(180);
I8_hole_u8(4:5, 4:5) = uint8(60);

% Marker <= Mask pair for morphological reconstruction
I8_marker_u8  = max(I8_u8 - uint8(40), uint8(0));
I8_marker_dbl = max(I8_dbl - 0.15, 0.0);

% Seed masks (8x8 and 16x16)
seed8 = false(8, 8);
seed8(3, 3) = true;
seed16 = false(16, 16);
seed16(3, 3) = true;

% 6x6x6 3D binary (hollow 4x4x4 cube with interior 2x2x2 hole) & 5x5x5 3D grayscale volume
V6_bw = false(6, 6, 6);
V6_bw(2:5, 2:5, 2:5) = true;
V6_bw(3:4, 3:4, 3:4) = false;
V6_bdr_bw = V6_bw;
V6_bdr_bw(1, 1, 1) = true;

V5_u8  = uint8(reshape(mod((1:125) * 41 + 19, 256), 5, 5, 5));
V5_u8(3, 3, 3) = uint8(250);
V5_dbl = double(V5_u8) / 255.0;

se_cross = strel('diamond', 1);
se_sq3   = strel('square', 3);
nh_cross = logical([0, 1, 0; 1, 1, 1; 0, 1, 0]);

%% ========================================================================
%% strel (both OOP object and unboxed {Dimensionality, Neighborhood})
%% ========================================================================
nk_probe('strel', 'A', 'obj_disk',         1, @() strel('disk', 3));
nk_probe('strel', 'A', 'unbox_2d_shapes',  1, @() { ...
    h_unbox_strel(@() strel('diamond', 2)), ...
    h_unbox_strel(@() strel('disk', 3, 0)), ...
    h_unbox_strel(@() strel('disk', 3, 4)), ...
    h_unbox_strel(@() strel('octagon', 3)), ...
    h_unbox_strel(@() strel('line', 5, 45)), ...
    h_unbox_strel(@() strel('rectangle', [3, 5])), ...
    h_unbox_strel(@() strel('square', 3))});
nk_probe('strel', 'B', 'arb_and_3d_str',   1, @() { ...
    h_unbox_strel(@() strel([1, 0, 1; 0, 1, 0; 1, 0, 1])), ...
    h_unbox_strel(@() strel('arbitrary', nh_cross)), ...
    h_unbox_strel(@() strel('sphere', 2)), ...
    h_unbox_strel(@() strel('cube', 3)), ...
    h_unbox_strel(@() strel("cuboid", [3, 3, 5]))});
nk_probe_err('strel', 'E', 'oct_not_mul3', 1, @() strel('octagon', 4));
nk_probe_err('strel', 'E', 'bad_shape',    1, @() strel('hexagon', 3));

%% ========================================================================
%% imerode, imdilate, imopen, imclose, imtophat, imbothat
%% ========================================================================
nk_probe('imerode', 'A', 'bw_and_u8',      1, @() {imerode(BW(1:10, 1:10), se_cross), imerode(I8_u8, se_sq3)});
nk_probe('imerode', 'B', 'full_and_pack',  1, @() {imerode(I8_dbl(1:5, 1:5), nh_cross, 'full'), bwunpack(imerode(bwpack(BW), ones(3, 3), 'ispacked', 16), 16)}, 1e-11);
nk_probe('imerode', 'D', 'vol3d_sng',      1, @() {imerode(V6_bw, strel('cube', 3)), imerode(I8_sng(1:5, 1:5), nh_cross)}, 1e-6);
nk_probe_err('imerode', 'E', 'bad_shape',  1, @() imerode(I8_u8, se_sq3, 'bad_opt'));

nk_probe('imdilate', 'A', 'bw_and_u8',     1, @() {imdilate(BW(1:10, 1:10), se_cross), imdilate(I8_u8, se_sq3)});
nk_probe('imdilate', 'B', 'full_and_pack', 1, @() {imdilate(I8_dbl(1:5, 1:5), nh_cross, "full"), bwunpack(imdilate(bwpack(BW), ones(3, 3), 'ispacked'), 16)}, 1e-11);
nk_probe('imdilate', 'D', 'vol3d_sng',     1, @() {imdilate(V6_bw, strel('sphere', 1)), imdilate(I8_sng(1:5, 1:5), nh_cross)}, 1e-6);
nk_probe_err('imdilate', 'E', 'bad_shape', 1, @() imdilate(I8_u8, se_sq3, 'bad_opt'));

nk_probe('imopen', 'A', 'bw_and_u8',       1, @() {imopen(BW, se_cross), imopen(I8_u8, se_cross)});
nk_probe('imopen', 'D', 'dbl_and_3d',      1, @() {imopen(I8_dbl, nh_cross), imopen(V5_u8(1:4, 1:4, 1:4), ones(3, 3, 3))}, 1e-11);
nk_probe_err('imopen', 'E', 'one_arg',     1, @() imopen(BW));

nk_probe('imclose', 'A', 'bw_and_u8',      1, @() {imclose(BW, se_cross), imclose(I8_u8, se_cross)});
nk_probe('imclose', 'D', 'dbl_and_3d',     1, @() {imclose(I8_dbl, nh_cross), imclose(V6_bw, ones(3, 3, 3))}, 1e-11);
nk_probe_err('imclose', 'E', 'one_arg',    1, @() imclose(BW));

nk_probe('imtophat', 'A', 'u8_and_bw',     1, @() {imtophat(I8_u8, se_cross), imtophat(BW, se_sq3)});
nk_probe('imtophat', 'D', 'dbl_and_3d',    1, @() {imtophat(I8_dbl, nh_cross), imtophat(V5_u8(1:4, 1:4, 1:4), ones(3, 3, 3))}, 1e-11);
nk_probe_err('imtophat', 'E', 'one_arg',   1, @() imtophat(I8_u8));

nk_probe('imbothat', 'A', 'u8_and_bw',     1, @() {imbothat(I8_u8, se_cross), imbothat(BW, se_sq3)});
nk_probe('imbothat', 'D', 'dbl_and_3d',    1, @() {imbothat(I8_dbl, nh_cross), imbothat(V5_u8(1:4, 1:4, 1:4), ones(3, 3, 3))}, 1e-11);
nk_probe_err('imbothat', 'E', 'one_arg',   1, @() imbothat(I8_u8));

%% ========================================================================
%% imfill, imclearborder, imkeepborder, imreconstruct
%% ========================================================================
nk_probe('imfill', 'A', 'bw_holes',        1, @() imfill(BW(1:10, 1:10), 'holes'));
nk_probe('imfill', 'A', 'bw_seed_pt',      1, @() imfill(BW(1:10, 1:10), [5, 5], 4));
nk_probe('imfill', 'B', 'gray_and_3d_str', 1, @() {imfill(I8_hole_u8, "holes"), imfill(V6_bw, 'holes')});
nk_probe_err('imfill', 'E', 'bad_flag',    1, @() imfill(BW, 'invalid_fill_mode'));

nk_probe('imclearborder', 'A', 'bw_conn8_4', 1, @() {imclearborder(BW_bdr), imclearborder(BW_bdr, 4)});
nk_probe('imclearborder', 'D', 'gray_vol3d', 1, @() {imclearborder(I_bdr_u8), imclearborder(V6_bdr_bw, 6)});
nk_probe_err('imclearborder', 'E', 'bad_c',  1, @() imclearborder(BW_bdr, 5));

nk_probe('imkeepborder', 'A', 'bw_and_u8',   1, @() {imkeepborder(BW_bdr), imkeepborder(I_bdr_u8)});
nk_probe('imkeepborder', 'B', 'borders_nv',  1, @() imkeepborder(BW_bdr, "Borders", ["top", "left"]));
nk_probe('imkeepborder', 'D', 'vol3d_bw',    1, @() imkeepborder(V6_bdr_bw));
nk_probe_err('imkeepborder', 'E', 'bad_bdr', 1, @() imkeepborder(BW_bdr, 'Borders', "center"));

nk_probe('imreconstruct', 'A', 'u8_def_c4',  1, @() {imreconstruct(I8_marker_u8, I8_u8), imreconstruct(I8_marker_u8, I8_u8, 4)});
nk_probe('imreconstruct', 'D', 'bw_dbl_3d',  1, @() {imreconstruct(seed16, BW), imreconstruct(I8_marker_dbl, I8_dbl), imreconstruct(max(V5_u8 - uint8(30), uint8(0)), V5_u8, 6)}, 1e-11);
nk_probe_err('imreconstruct', 'E', 'sz_err', 1, @() imreconstruct(ones(8, 8), ones(4, 4)));

%% ========================================================================
%% Regional & Extended Extrema, H-Extrema, Minima Imposition
%% ========================================================================
nk_probe('imregionalmax', 'A', 'u8_c8_c4', 1, @() {imregionalmax(I8_u8), imregionalmax(I8_dbl, 4)});
nk_probe('imregionalmax', 'D', 'vol3d',    1, @() imregionalmax(V5_u8, 6));
nk_probe_err('imregionalmax', 'E', 'bad_c',1, @() imregionalmax(I8_u8, 5));

nk_probe('imregionalmin', 'A', 'u8_c8_c4', 1, @() {imregionalmin(I8_u8), imregionalmin(I8_dbl, 4)});
nk_probe('imregionalmin', 'D', 'vol3d',    1, @() imregionalmin(V5_u8, 6));
nk_probe_err('imregionalmin', 'E', 'bad_c',1, @() imregionalmin(I8_u8, 5));

nk_probe('imextendedmax', 'A', 'u8_h40',   1, @() imextendedmax(I8_u8, 40));
nk_probe('imextendedmax', 'B', 'dbl_conn4',1, @() imextendedmax(I8_dbl, 0.15, 4));
nk_probe_err('imextendedmax', 'E', 'neg_h',1, @() imextendedmax(I8_u8, -5));

nk_probe('imextendedmin', 'A', 'u8_h20',   1, @() imextendedmin(I8_u8, 20));
nk_probe('imextendedmin', 'B', 'dbl_conn4',1, @() imextendedmin(I8_dbl, 0.10, 4));
nk_probe_err('imextendedmin', 'E', 'neg_h',1, @() imextendedmin(I8_u8, -5));

nk_probe('imhmax', 'A', 'u8_h30',          1, @() imhmax(I8_u8, 30));
nk_probe('imhmax', 'B', 'dbl_conn4',       1, @() imhmax(I8_dbl, 0.12, 4), 1e-11);
nk_probe_err('imhmax', 'E', 'neg_h',       1, @() imhmax(I8_u8, -2));

nk_probe('imhmin', 'A', 'u8_h15',          1, @() imhmin(I8_u8, 15));
nk_probe('imhmin', 'B', 'dbl_conn4',       1, @() imhmin(I8_dbl, 0.08, 4), 1e-11);
nk_probe_err('imhmin', 'E', 'neg_h',       1, @() imhmin(I8_u8, -2));

nk_probe('imimposemin', 'A', 'u8_seed',    1, @() imimposemin(I8_u8, seed8));
nk_probe('imimposemin', 'B', 'dbl_conn4',  1, @() imimposemin(I8_dbl, seed8, 4), 1e-11);
nk_probe_err('imimposemin', 'E', 'sz_err', 1, @() imimposemin(I8_u8, false(4, 4)));

%% ========================================================================
%% bwmorph, bwmorph3, bwperim, bwpack, bwunpack, bwhitmiss
%% ========================================================================
nk_probe('bwmorph', 'A', 'basic_ops',      1, @() { ...
    bwmorph(BW(1:10, 1:10), 'erode', 1), ...
    bwmorph(BW(1:10, 1:10), 'dilate', 1), ...
    bwmorph(BW(1:10, 1:10), 'remove'), ...
    bwmorph(BW(1:10, 1:10), 'clean'), ...
    bwmorph(BW(1:10, 1:10), 'majority')});
nk_probe('bwmorph', 'B', 'topo_inf_ops',   1, @() { ...
    bwmorph(BW(1:10, 1:10), 'shrink', Inf), ...
    bwmorph(BW(1:10, 1:10), "thin", Inf), ...
    bwmorph(BW(1:10, 1:10), 'skel', Inf), ...
    bwmorph(BW(1:10, 1:10), 'endpoints'), ...
    bwmorph(BW(1:10, 1:10), 'branchpoints')});
nk_probe_err('bwmorph', 'E', 'bad_op',     1, @() bwmorph(BW, 'unknown_op'));

nk_probe('bwmorph3', 'A', 'clean_fill_rem',1, @() {bwmorph3(V6_bw, 'clean'), bwmorph3(V6_bw, 'fill'), bwmorph3(V6_bw, 'remove')});
nk_probe('bwmorph3', 'B', 'maj_end_br_str',1, @() {bwmorph3(V6_bw, 'majority'), bwmorph3(V6_bw, 'endpoints'), bwmorph3(V6_bw, "branchpoints")});
nk_probe_err('bwmorph3', 'E', 'bad_op',    1, @() bwmorph3(V6_bw, '__bad_op__'));

nk_probe('bwperim', 'A', 'c4_and_c8',      1, @() {bwperim(BW(1:10, 1:10)), bwperim(BW(1:10, 1:10), 8)});
nk_probe('bwperim', 'D', 'vol3d_c6_c26',   1, @() {bwperim(V6_bw, 6), bwperim(V6_bw, 26)});
nk_probe_err('bwperim', 'E', 'bad_conn',   1, @() bwperim(BW, 5));

nk_probe('bwpack', 'A', 'bw16_and_40',     1, @() {bwpack(BW), bwpack(repmat(BW(:, 1:4), 3, 1))});
nk_probe_err('bwpack', 'E', 'bad_3d',      1, @() bwpack(V6_bw));

nk_probe('bwunpack', 'A', 'exact_m16',     1, @() bwunpack(bwpack(BW), 16));
nk_probe('bwunpack', 'D', 'default_m32',   1, @() size(bwunpack(bwpack(BW(:, 1:4)))));
nk_probe_err('bwunpack', 'E', 'neg_m',     1, @() bwunpack(bwpack(BW), -4));

nk_probe('bwhitmiss', 'A', 'two_se',       1, @() bwhitmiss(BW(1:10, 1:10), [0, 0, 0; 0, 1, 1; 0, 1, 0], [1, 1, 0; 1, 0, 0; 0, 0, 0]));
nk_probe('bwhitmiss', 'A', 'interval_mat', 1, @() bwhitmiss(BW(1:10, 1:10), [-1, -1, 0; -1, 1, 1; 0, 1, 0]));
nk_probe_err('bwhitmiss', 'E', 'no_args',  1, @() bwhitmiss());

%% ========================================================================
%% bwdist, bwdistgeodesic, graydist, gradientweight, graydiffweight, grayconnected
%% ========================================================================
nk_probe('bwdist', 'A', 'euclid_1out',     1, @() bwdist(BW(1:8, 1:8)), 1e-5);
nk_probe('bwdist', 'B', 'metrics_all',     1, @() {bwdist(BW(1:8, 1:8), 'cityblock'), bwdist(BW(1:8, 1:8), 'chessboard'), bwdist(BW(1:8, 1:8), "quasi-euclidean")}, 1e-5);
nk_probe('bwdist', 'C', 'dist_idx_2out',   2, @() bwdist(BW(1:6, 1:6), 'cityblock'), 1e-5);
nk_probe('bwdist', 'D', 'vol3d_euclid',    1, @() bwdist(V6_bw(1:4, 1:4, 1:4)), 1e-5);
nk_probe_err('bwdist', 'E', 'bad_metric',  1, @() bwdist(BW, 'manhattan'));

nk_probe('bwdistgeodesic', 'A', 'mask_def',1, @() bwdistgeodesic(BW(1:10, 1:10), seed16(1:10, 1:10)), 1e-5);
nk_probe('bwdistgeodesic', 'B', 'cr_mths', 1, @() {bwdistgeodesic(BW(1:10, 1:10), 3, 3, 'cityblock'), bwdistgeodesic(BW(1:10, 1:10), 3, 3, "quasi-euclidean")}, 1e-5);
nk_probe_err('bwdistgeodesic', 'E', 'bad', 1, @() bwdistgeodesic(BW, 3, 3, 'euclidean'));

nk_probe('graydist', 'A', 'mask_def',      1, @() graydist(I8_u8, seed8), 1e-5);
nk_probe('graydist', 'B', 'cr_city_quasi', 1, @() {graydist(I8_dbl, 3, 3, 'cityblock'), graydist(I8_dbl, 3, 3, "quasi-euclidean")}, 1e-5);
nk_probe_err('graydist', 'E', 'bad_mth',   1, @() graydist(I8_u8, 3, 3, 'bad_metric'));

nk_probe('gradientweight', 'A', 'u8_def',  1, @() gradientweight(I8_u8), 1e-6);
nk_probe('gradientweight', 'B', 'sig_nv',  1, @() gradientweight(I8_dbl, 1.0, "RolloffFactor", 2.5, "WeightCutoff", 0.2), 1e-6);
nk_probe('gradientweight', 'D', 'vol3d',   1, @() gradientweight(V5_u8(1:4, 1:4, 1:4)), 1e-6);
nk_probe_err('gradientweight', 'E', 'neg', 1, @() gradientweight(I8_u8, -1.0));

nk_probe('graydiffweight', 'A', 'ref_val', 1, @() graydiffweight(I8_u8, 100), 1e-6);
nk_probe('graydiffweight', 'A', 'mask_in', 1, @() graydiffweight(I8_u8, seed8), 1e-6);
nk_probe('graydiffweight', 'B', 'cr_nv',   1, @() graydiffweight(I8_dbl, 3, 3, "RolloffFactor", 2.0, "GrayDifferenceCutoff", 0.25), 1e-6);
nk_probe_err('graydiffweight', 'E', 'one', 1, @() graydiffweight(I8_u8));

nk_probe('grayconnected', 'A', 'u8_def_tol', 1, @() {grayconnected(I8_hole_u8, 2, 2), grayconnected(I8_hole_u8, 2, 2, 15)});
nk_probe('grayconnected', 'D', 'dbl_tol',    1, @() grayconnected(I8_dbl, 3, 3, 0.2));
nk_probe_err('grayconnected', 'E', 'oob_rc', 1, @() grayconnected(I8_u8, 20, 20));

%% ========================================================================
%% bwarea, bweuler, bwareaopen, bwareafilt, bwpropfilt, bwselect
%% ========================================================================
nk_probe('bwarea', 'A', 'bw_and_u8',       1, @() [bwarea(BW), bwarea(uint8(BW))], 1e-11);
nk_probe_err('bwarea', 'E', 'bad_3d',      1, @() bwarea(V6_bw));

nk_probe('bweuler', 'A', 'conn8_conn4',    1, @() [bweuler(BW, 8), bweuler(BW, 4)]);
nk_probe_err('bweuler', 'E', 'bad_conn',   1, @() bweuler(BW, 6));

nk_probe('bwareaopen', 'A', 'p10_c8_c4',   1, @() {bwareaopen(BW, 10), bwareaopen(BW, 10, 4)});
nk_probe('bwareaopen', 'D', 'vol3d_p10',   1, @() bwareaopen(V6_bdr_bw, 5, 6));
nk_probe_err('bwareaopen', 'E', 'neg_p',   1, @() bwareaopen(BW, -3));

nk_probe('bwareafilt', 'A', 'range_10_25', 1, @() bwareafilt(BW, [10, 25]));
nk_probe('bwareafilt', 'B', 'large_small', 1, @() {bwareafilt(BW, 1, 'largest'), bwareafilt(BW, 1, "smallest", 4)});
nk_probe_err('bwareafilt', 'E', 'bad_3d',  1, @() bwareafilt(V6_bw, 1));

nk_probe('bwpropfilt', 'A', 'area_range',  1, @() bwpropfilt(BW, 'Area', [15, 40]));
nk_probe('bwpropfilt', 'B', 'perim_top1',  1, @() bwpropfilt(BW, "Perimeter", 1, "largest"));
nk_probe('bwpropfilt', 'B', 'gray_mean',   1, @() bwpropfilt(BW(1:8, 1:8), I8_u8, 'MeanIntensity', 1, 'largest'));
nk_probe_err('bwpropfilt', 'E', 'bad_prop',1, @() bwpropfilt(BW, 'NotAProperty', 1));

nk_probe('bwselect', 'A', 'cr_vec_c8',     1, @() bwselect(BW, [3, 12], [3, 11], 8));
nk_probe('bwselect', 'C', 'single_pt_2out',2, @() bwselect(BW, 3, 3, 4));
nk_probe_err('bwselect', 'E', 'no_args',   1, @() bwselect());

%% ========================================================================
%% Local helpers
%% ========================================================================
function out = h_unbox_strel(fn)
    se = fn();
    out = {se.Dimensionality, se.Neighborhood};
end
