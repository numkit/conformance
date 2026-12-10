% SPDX-License-Identifier: 0BSD
% Clean-room 5-Axis MATLAB R2025b API conformance probes:
% Wavelet 01 — Filter Banks, Wavelet Families, Dyadic Helpers, 1-D DWT, Haar & Wavelet Packets (38 fns).

% Deterministic 1-D & 2-D signal fixtures
t32   = (0:31)';
x32   = sin(2 * pi * t32 / 16) + 0.5 * cos(2 * pi * t32 / 6) + 0.1 * ((-1) .^ t32);
x32_r = x32';
x15   = sin((1:15) * 0.7) + 0.25 * (1:15);
M6x8  = reshape(sin((1:48) * 0.45) + 0.3 * cos((1:48) * 1.1), 6, 8);
try; [LoD_db2, HiD_db2, LoR_db2, HiR_db2] = wfilters('db2'); catch; end
try; [c_w3, l_w3] = wavedec(x32, 3, 'db2'); catch; end

%% ========================================================================
%% wfilters, dbwavf, coifwavf, symwavf, orthfilt, qmf, wrev
%% ========================================================================
nk_probe('wfilters', 'A', 'haar_nout4',  4, @() wfilters('haar'));
nk_probe('wfilters', 'A', 'db4_nout4',   4, @() wfilters('db4'));
nk_probe('wfilters', 'A', 'bior22_nout4', 4, @() wfilters('bior2.2'));
nk_probe('wfilters', 'B', 'type_d_dec',  2, @() wfilters('db2', 'd'));
nk_probe('wfilters', 'B', 'type_r_rec',  2, @() wfilters('db2', 'r'));
nk_probe('wfilters', 'B', 'type_l_low',  2, @() wfilters('sym3', 'l'));
nk_probe('wfilters', 'B', 'type_h_high', 2, @() wfilters('sym3', 'h'));
nk_probe('wfilters', 'D', 'string_scal', 4, @() wfilters("coif1"));
nk_probe_err('wfilters', 'E', 'bad_wname', 4, @() wfilters('__bad_wavelet__'));
nk_probe_err('wfilters', 'E', 'bad_type',  2, @() wfilters('db2', 'z'));

nk_probe('dbwavf', 'A', 'db1',          1, @() dbwavf('db1'));
nk_probe('dbwavf', 'A', 'db4',          1, @() dbwavf('db4'));
nk_probe('dbwavf', 'D', 'str_db3',      1, @() dbwavf("db3"));
nk_probe_err('dbwavf', 'E', 'bad_name', 1, @() dbwavf('db0'));
nk_probe_err('dbwavf', 'E', 'too_many_out', 2, @() dbwavf('db2'));

nk_probe('coifwavf', 'A', 'coif1',      1, @() coifwavf('coif1'));
nk_probe('coifwavf', 'A', 'coif3',      1, @() coifwavf('coif3'));
nk_probe('coifwavf', 'D', 'str_coif2',  1, @() coifwavf("coif2"));
nk_probe_err('coifwavf', 'E', 'coif9_err', 1, @() coifwavf('coif9'));
nk_probe_err('coifwavf', 'E', 'too_many_out', 2, @() coifwavf('coif1'));

nk_probe('symwavf', 'A', 'sym2',        1, @() symwavf('sym2'));
nk_probe('symwavf', 'A', 'sym4',        1, @() symwavf('sym4'));
nk_probe('symwavf', 'D', 'str_sym6',    1, @() symwavf("sym6"));
nk_probe_err('symwavf', 'E', 'arg0_err', 1, @() symwavf());
nk_probe_err('symwavf', 'E', 'too_many_out', 2, @() symwavf('sym4'));

nk_probe('orthfilt', 'A', 'from_db2_nout4',  4, @() orthfilt(dbwavf('db2')));
nk_probe('orthfilt', 'A', 'from_sym4_nout4', 4, @() orthfilt(symwavf('sym4')));
nk_probe('orthfilt', 'C', 'nout1_lod',       1, @() orthfilt(dbwavf('db3')));
nk_probe('orthfilt', 'D', 'col_vec_input',   4, @() orthfilt(dbwavf('db2')'));
nk_probe_err('orthfilt', 'E', 'arg0_err',    4, @() orthfilt());
nk_probe_err('orthfilt', 'E', 'too_many_out', 5, @() orthfilt(dbwavf('db2')));

nk_probe('qmf', 'A', 'default_p0',      1, @() qmf([1.0, 2.0, 3.0, 4.0]));
nk_probe('qmf', 'B', 'parity_p0',       1, @() qmf(LoR_db2, 0));
nk_probe('qmf', 'B', 'parity_p1',       1, @() qmf(LoR_db2, 1));
nk_probe('qmf', 'D', 'col_vec',         1, @() qmf([1.0; -2.0; 3.0; -4.0]));
nk_probe_err('qmf', 'E', 'arg0_err',    1, @() qmf());
nk_probe_err('qmf', 'E', 'too_many_out', 2, @() qmf(LoR_db2));

nk_probe('wrev', 'A', 'row_vec',        1, @() wrev([10, 20, 30, 40, 50]));
nk_probe('wrev', 'D', 'col_vec',        1, @() wrev([1.5; -2.5; 3.5; 0.0]));
nk_probe('wrev', 'D', 'cplx_vec',       1, @() wrev([1+2i, 3-4i, 5+0i]));
nk_probe_err('wrev', 'E', 'arg0_err',   1, @() wrev());
nk_probe_err('wrev', 'E', 'too_many_out', 2, @() wrev([1, 2, 3]));

%% ========================================================================
%% centfrq, scal2frq, Continuous Wavelet Generators
%% ========================================================================
nk_probe('centfrq', 'A', 'db4_default',  1, @() centfrq('db4'), 1e-6);
nk_probe('centfrq', 'A', 'morl_default', 1, @() centfrq('morl'), 1e-6);
nk_probe('centfrq', 'B', 'iter_arg_7',   1, @() centfrq('sym4', 7), 1e-6);
nk_probe('centfrq', 'C', 'nout2_xval',   1, @() h_centfrq_nout2_check('db2', 6));
nk_probe_err('centfrq', 'E', 'bad_wname', 1, @() centfrq('__unknown_wav__'));

nk_probe('scal2frq', 'A', '3arg_delta',  1, @() scal2frq([1, 2, 4, 8], 'morl', 0.01), 1e-6);
nk_probe('scal2frq', 'A', '2arg_def1',   1, @() scal2frq([1, 2, 4], 'db4'), 1e-6);
nk_probe('scal2frq', 'D', 'col_scales',  1, @() scal2frq([1; 2; 4; 8], 'mexh', 0.5), 1e-6);
nk_probe_err('scal2frq', 'E', 'zero_sc_err', 1, @() scal2frq([0, -1], 'morl', 0.1));
nk_probe_err('scal2frq', 'E', 'bad_wname',   1, @() scal2frq([1, 2], '__bad__', 0.1));

nk_probe('mexihat', 'A', 'psi_nout1',   1, @() mexihat(-5, 5, 33));
nk_probe('mexihat', 'C', 'psi_x_nout2', 2, @() mexihat(-4, 4, 17));
nk_probe('mexihat', 'D', 'asymm_bounds', 2, @() mexihat(-2, 6, 9));
nk_probe_err('mexihat', 'E', 'arg2_err', 1, @() mexihat(-5, 5));

nk_probe('morlet', 'A', 'psi_nout1',    1, @() morlet(-4, 4, 33));
nk_probe('morlet', 'C', 'psi_x_nout2',  2, @() morlet(-4, 4, 17));
nk_probe('morlet', 'D', 'asymm_bounds', 2, @() morlet(-3, 5, 9));
nk_probe_err('morlet', 'E', 'arg2_err', 1, @() morlet(-4, 4));

nk_probe('meyeraux', 'A', 'grid_0_to_1', 1, @() meyeraux([0.0, 0.2, 0.5, 0.8, 1.0]));
nk_probe('meyeraux', 'D', 'mat_input',   1, @() meyeraux([-0.2, 0.25; 0.75, 1.2]));
nk_probe('meyeraux', 'D', 'scalar_mid',  1, @() meyeraux(0.5));
nk_probe_err('meyeraux', 'E', 'arg0_err', 1, @() meyeraux());
nk_probe_err('meyeraux', 'E', 'too_many_out', 2, @() meyeraux(0.5));

nk_probe('shanwavf', 'A', '5arg_nout1',  1, @() shanwavf(-8, 8, 33, 1.5, 1.0));
nk_probe('shanwavf', 'C', '5arg_nout2',  2, @() shanwavf(-6, 6, 17, 2.0, 1.5));
nk_probe_err('shanwavf', 'E', 'neg_fb_err', 1, @() shanwavf(-5, 5, 16, -1.0, 1.0));
nk_probe_err('shanwavf', 'E', 'arg2_err',   1, @() shanwavf(-5, 5));

nk_probe('cmorwavf', 'A', '5arg_nout1',  1, @() cmorwavf(-6, 6, 33, 1.5, 1.0));
nk_probe('cmorwavf', 'A', '3arg_def',    1, @() cmorwavf(-5, 5, 17));
nk_probe('cmorwavf', 'C', '5arg_nout2',  2, @() cmorwavf(-6, 6, 17, 2.0, 1.0));
nk_probe_err('cmorwavf', 'E', 'neg_fc_err', 1, @() cmorwavf(-5, 5, 16, 1.0, -1.0));

nk_probe('fbspwavf', 'A', '6arg_m2',     1, @() fbspwavf(-8, 8, 33, 2, 1.0, 1.5));
nk_probe('fbspwavf', 'C', '6arg_nout2',  2, @() fbspwavf(-6, 6, 17, 3, 1.5, 1.0));
nk_probe_err('fbspwavf', 'E', 'too_many_out', 3, @() fbspwavf(-5, 5, 16, 2, 1.0, 1.0));
nk_probe_err('fbspwavf', 'E', 'arg2_err', 1, @() fbspwavf(-5, 5));

nk_probe('gauswavf', 'A', 'order_p2',    1, @() gauswavf(-5, 5, 33, 2));
nk_probe('gauswavf', 'A', '3arg_def_p1', 1, @() gauswavf(-5, 5, 17));
nk_probe('gauswavf', 'B', 'wname_gaus4', 1, @() gauswavf(-5, 5, 17, 'gaus4'));
nk_probe('gauswavf', 'C', 'nout2_psi_x', 2, @() gauswavf(-5, 5, 17, 3));
nk_probe_err('gauswavf', 'E', 'p9_err',  1, @() gauswavf(-5, 5, 17, 9));

nk_probe('cgauwavf', 'A', 'order_p2',    1, @() cgauwavf(-5, 5, 33, 2));
nk_probe('cgauwavf', 'A', '3arg_def_p1', 1, @() cgauwavf(-5, 5, 17));
nk_probe('cgauwavf', 'B', 'wname_cgau3', 1, @() cgauwavf(-5, 5, 17, 'cgau3'));
nk_probe('cgauwavf', 'C', 'nout2_psi_x', 2, @() cgauwavf(-5, 5, 17, 4));
nk_probe_err('cgauwavf', 'E', 'p0_err',  1, @() cgauwavf(-5, 5, 17, 0));

%% ========================================================================
%% dyaddown, dyadup, wkeep, wextend, wmaxlev
%% ========================================================================
nk_probe('dyaddown', 'A', 'vec_def_even', 1, @() dyaddown(1:9));
nk_probe('dyaddown', 'B', 'vec_odd_p1',   1, @() dyaddown(1:9, 1));
nk_probe('dyaddown', 'B', 'mat_cols_c',   1, @() dyaddown(M6x8, 'c'));
nk_probe('dyaddown', 'B', 'mat_rows_r',   1, @() dyaddown(M6x8, 'r'));
nk_probe('dyaddown', 'B', 'mat_both_m',   1, @() dyaddown(M6x8, 1, 'm'));
nk_probe('dyaddown', 'D', 'col_vec',      1, @() dyaddown((1:8)'));
nk_probe_err('dyaddown', 'E', 'bad_flag', 1, @() dyaddown(M6x8, 'z'));

nk_probe('dyadup', 'A', 'vec_def_odd',    1, @() dyadup([10, 20, 30, 40]));
nk_probe('dyadup', 'B', 'vec_even_p0',    1, @() dyadup([10, 20, 30, 40], 0));
nk_probe('dyadup', 'B', 'mat_cols_c',     1, @() dyadup(M6x8(1:3, 1:4), 'c'));
nk_probe('dyadup', 'B', 'mat_rows_r',     1, @() dyadup(M6x8(1:3, 1:4), 'r'));
nk_probe('dyadup', 'B', 'mat_both_m',     1, @() dyadup(M6x8(1:3, 1:4), 0, 'm'));
nk_probe('dyadup', 'D', 'col_vec',        1, @() dyadup([1.0; 2.0; 3.0]));
nk_probe_err('dyadup', 'E', 'bad_flag',   1, @() dyadup(M6x8, 'z'));

nk_probe('wkeep', 'A', 'vec_center_def',  1, @() wkeep(1:10, 4));
nk_probe('wkeep', 'B', 'vec_left_l',      1, @() wkeep(1:10, 4, 'l'));
nk_probe('wkeep', 'B', 'vec_right_r',     1, @() wkeep(1:10, 4, 'r'));
nk_probe('wkeep', 'A', 'vec_first_idx',   1, @() wkeep(1:10, 4, 3));
nk_probe('wkeep', 'D', 'mat_center',      1, @() wkeep(M6x8, [3, 4]));
nk_probe('wkeep', 'D', 'mat_first_rc',    1, @() wkeep(M6x8, [3, 4], [2, 3]));
nk_probe_err('wkeep', 'E', 'arg0_err',    1, @() wkeep());

nk_probe('wextend', 'A', '1d_sym_both',   1, @() wextend('1D', 'sym', 1:6, 3));
nk_probe('wextend', 'B', '1d_zpd_left',   1, @() wextend('1D', 'zpd', 1:6, 2, 'l'));
nk_probe('wextend', 'B', '1d_zpd_right',  1, @() wextend('1D', 'zpd', 1:6, 2, 'r'));
nk_probe('wextend', 'B', '1d_ppd_both',   1, @() wextend('1D', 'ppd', 1:6, 2, 'b'));
nk_probe('wextend', 'B', '1d_sp0_both',   1, @() wextend('1D', 'sp0', [1, 3, 6, 10], 2));
nk_probe('wextend', 'D', '2d_sym_mat',    1, @() wextend('2D', 'sym', M6x8(1:4, 1:4), [2, 1]));
nk_probe_err('wextend', 'E', 'bad_mode',  1, @() wextend('1D', '__bad_mode__', 1:6, 2));

nk_probe('wmaxlev', 'A', '1d_len64_db4',  1, @() wmaxlev(64, 'db4'));
nk_probe('wmaxlev', 'A', '1d_len32_haar', 1, @() wmaxlev(32, 'haar'));
nk_probe('wmaxlev', 'D', '2d_sz_sym4',    1, @() wmaxlev([32, 64], 'sym4'));
nk_probe('wmaxlev', 'D', 'short_sig_0',   1, @() wmaxlev(2, 'db4'));
nk_probe_err('wmaxlev', 'E', 'bad_wname', 1, @() wmaxlev(64, '__bad__'));

%% ========================================================================
%% 1-D DWT & Multilevel Decomposition (dwt, idwt, wavedec, waverec, appcoef, detcoef, upcoef, wrcoef, wenergy)
%% ========================================================================
nk_probe('dwt', 'A', 'wname_db2',        2, @() dwt(x32, 'db2'));
nk_probe('dwt', 'A', 'explicit_filters', 2, @() dwt(x32, LoD_db2, HiD_db2));
nk_probe('dwt', 'B', 'mode_per',         2, @() dwt(x32, 'db2', 'mode', 'per'));
nk_probe('dwt', 'B', 'mode_zpd',         2, @() dwt(x15, 'sym3', 'mode', 'zpd'));
nk_probe('dwt', 'D', 'row_odd_len',      2, @() dwt(x15, 'haar'));
nk_probe_err('dwt', 'E', 'bad_wname',    2, @() dwt(x32, '__bad__'));
nk_probe_err('dwt', 'E', 'bad_mode',     2, @() dwt(x32, 'db2', 'mode', '__bad__'));

try; [cA_s, cD_s] = dwt(x32, 'db2'); catch; end
try; [cA_o, cD_o] = dwt(x15, 'db2'); catch; end
nk_probe('idwt', 'A', 'wname_roundtrip',   1, @() idwt(cA_s, cD_s, 'db2'));
nk_probe('idwt', 'A', 'explicit_len_odd',  1, @() idwt(cA_o, cD_o, 'db2', numel(x15)));
nk_probe('idwt', 'A', 'explicit_filters',  1, @() idwt(cA_s, cD_s, LoR_db2, HiR_db2, numel(x32)));
nk_probe('idwt', 'B', 'mode_per_roundtrip', 1, @() h_idwt_per_rt(x32));
nk_probe('idwt', 'D', 'approx_only_empty_d', 1, @() idwt(cA_s, [], 'db2', numel(x32)));
nk_probe('idwt', 'D', 'detail_only_empty_a', 1, @() idwt([], cD_s, 'db2', numel(x32)));
nk_probe_err('idwt', 'E', 'len_mismatch_ad', 1, @() idwt(cA_s, cD_s(1:end-2), 'db2'));

nk_probe('wavedec', 'A', 'lev3_db2',     2, @() wavedec(x32, 3, 'db2'));
nk_probe('wavedec', 'A', 'explicit_flt', 2, @() wavedec(x32, 2, LoD_db2, HiD_db2));
nk_probe('wavedec', 'D', 'row_odd_sym3', 2, @() wavedec(x15, 2, 'sym3'));
nk_probe_err('wavedec', 'E', 'neg_lev',  2, @() wavedec(x32, -1, 'db2'));
nk_probe_err('wavedec', 'E', 'bad_wname', 2, @() wavedec(x32, 2, '__bad__'));

nk_probe('waverec', 'A', 'wname_rec',    1, @() waverec(c_w3, l_w3, 'db2'));
nk_probe('waverec', 'A', 'explicit_flt', 1, @() waverec(c_w3, l_w3, LoR_db2, HiR_db2));
nk_probe('waverec', 'D', 'row_odd_rec',  1, @() h_wavedec_rec_roundtrip(x15, 2, 'sym3'));
nk_probe_err('waverec', 'E', 'bad_wname', 1, @() waverec(c_w3, l_w3, '__bad__'));

nk_probe('appcoef', 'A', 'deepest_def',  1, @() appcoef(c_w3, l_w3, 'db2'));
nk_probe('appcoef', 'A', 'level_2',      1, @() appcoef(c_w3, l_w3, 'db2', 2));
nk_probe('appcoef', 'A', 'level_0_full', 1, @() appcoef(c_w3, l_w3, 'db2', 0));
nk_probe('appcoef', 'A', 'explicit_flt', 1, @() appcoef(c_w3, l_w3, LoR_db2, HiR_db2, 1));
nk_probe_err('appcoef', 'E', 'lev_gt_max', 1, @() appcoef(c_w3, l_w3, 'db2', 5));

nk_probe('detcoef', 'A', 'deepest_def',  1, @() detcoef(c_w3, l_w3));
nk_probe('detcoef', 'A', 'single_lev2',  1, @() detcoef(c_w3, l_w3, 2));
nk_probe('detcoef', 'B', 'cells_flag',   1, @() detcoef(c_w3, l_w3, [1, 2, 3], 'cells'));
nk_probe('detcoef', 'C', 'nout3_levels', 3, @() detcoef(c_w3, l_w3, [1, 2, 3]));
nk_probe_err('detcoef', 'E', 'lev_gt_max', 1, @() detcoef(c_w3, l_w3, 5));

nk_probe('upcoef', 'A', 'approx_1step',  1, @() upcoef('a', cA_s, 'db2'));
nk_probe('upcoef', 'A', 'detail_2step',  1, @() upcoef('d', cD_s, 'db2', 2));
nk_probe('upcoef', 'A', 'approx_len_32', 1, @() upcoef('a', cA_s, 'db2', 1, 32));
nk_probe('upcoef', 'A', 'explicit_flt',  1, @() upcoef('a', cA_s, LoR_db2, HiR_db2, 1, 32));
nk_probe_err('upcoef', 'E', 'bad_type',  1, @() upcoef('z', cA_s, 'db2'));

nk_probe('wrcoef', 'A', 'approx_lev3',   1, @() wrcoef('a', c_w3, l_w3, 'db2', 3));
nk_probe('wrcoef', 'A', 'detail_lev1',   1, @() wrcoef('d', c_w3, l_w3, 'db2', 1));
nk_probe('wrcoef', 'A', 'explicit_flt',  1, @() wrcoef('a', c_w3, l_w3, LoR_db2, HiR_db2, 2));
nk_probe('wrcoef', 'D', 'sum_branches_eq_x', 1, @() h_wrcoef_sum_check(x32, c_w3, l_w3, 'db2'));
nk_probe_err('wrcoef', 'E', 'bad_type',  1, @() wrcoef('z', c_w3, l_w3, 'db2', 1));
nk_probe_err('wrcoef', 'E', 'lev_gt_max', 1, @() wrcoef('d', c_w3, l_w3, 'db2', 5));

nk_probe('wenergy', 'A', 'lev3_nout2',   2, @() wenergy(c_w3, l_w3));
nk_probe('wenergy', 'D', 'sum_100_pct',  1, @() h_wenergy_sum100(c_w3, l_w3));
nk_probe_err('wenergy', 'E', 'arg1_err', 2, @() wenergy(c_w3));

%% ========================================================================
%% haart & ihaart
%% ========================================================================
x_int32_dbl = [4; 6; 10; 12; 8; 6; 5; 5];
nk_probe('haart', 'A', 'lev1_vec_nout2', 2, @() haart(x32, 1));
nk_probe('haart', 'A', 'full_default',   2, @() haart(x32(1:16)));
nk_probe('haart', 'B', 'integer_flag',   2, @() haart(x_int32_dbl, 2, 'integer'));
nk_probe('haart', 'D', 'matrix_cols',    2, @() haart([x32(1:8), 2 * x32(9:16)], 2));
nk_probe_err('haart', 'E', 'lev_too_high', 2, @() haart(x32(1:8), 6));

try; [ha1, hd1] = haart(x32, 1); catch; end
try; [ha_f, hd_f] = haart(x32(1:16)); catch; end
try; [ha_i, hd_i] = haart(x_int32_dbl, 2, 'integer'); catch; end
nk_probe('ihaart', 'A', 'lev1_roundtrip', 1, @() ihaart(ha1, hd1));
nk_probe('ihaart', 'A', 'full_roundtrip', 1, @() ihaart(ha_f, hd_f));
nk_probe('ihaart', 'A', 'partial_level',  1, @() ihaart(ha_f, hd_f, 2));
nk_probe('ihaart', 'B', 'integer_flag',   1, @() ihaart(ha_i, hd_i, 'integer'));
nk_probe_err('ihaart', 'E', 'arg1_err',   1, @() ihaart(ha1));

%% ========================================================================
%% Wavelet Packets: wpdec, wpcoef, wprec, wpsplt, besttree (unboxed @wptree)
%% ========================================================================
nk_probe('wpdec', 'A', 'lev2_db2_unbox',  1, @() h_unbox_wpdec(x32, 2, 'db2'));
nk_probe('wpdec', 'B', 'logenergy_ent',   1, @() h_unbox_wpdec_ent(x32, 2, 'haar', 'log energy', 0));
nk_probe('wpdec', 'B', 'threshold_ent',   1, @() h_unbox_wpdec_ent(x32, 2, 'db2', 'threshold', 0.2));
nk_probe('wpdec', 'D', 'row_input_rec',   1, @() h_unbox_wpdec(x32_r, 2, 'sym2'));
nk_probe_err('wpdec', 'E', 'bad_wname',   1, @() wpdec(x32, 2, '__bad__'));
nk_probe_err('wpdec', 'E', 'neg_lev_err', 1, @() wpdec(x32, -1, 'db2'));

try; T_wp2 = wpdec(x32, 2, 'db2'); catch; end
nk_probe('wpcoef', 'A', 'root_def_node0', 1, @() wpcoef(T_wp2));
nk_probe('wpcoef', 'A', 'linear_node_1',  1, @() wpcoef(T_wp2, 1));
nk_probe('wpcoef', 'A', 'dep_pos_2_1',    1, @() wpcoef(T_wp2, [2, 1]));
nk_probe_err('wpcoef', 'E', 'arg0_err',     1, @() wpcoef());

nk_probe('wprec', 'A', 'rec_lev2_db2',    1, @() wprec(T_wp2));
nk_probe('wprec', 'D', 'exact_err_lt_tol', 1, @() max(abs(wprec(T_wp2) - x32)) < 1e-11);
nk_probe_err('wprec', 'E', 'non_tree_err', 1, @() wprec(x32));

nk_probe('wpsplt', 'A', 'split_node_1_0', 1, @() h_unbox_wpsplt_1(x32));
nk_probe('wpsplt', 'C', 'nout3_ca_cd',    3, @() h_unbox_wpsplt_3(x32));
nk_probe_err('wpsplt', 'E', 'bad_node',   1, @() wpsplt(T_wp2, 99));

nk_probe('besttree', 'A', 'lev2_shannon', 1, @() h_unbox_besttree_1(T_wp2, x32));
nk_probe('besttree', 'C', 'nout2_ent',    1, @() h_unbox_besttree_2(T_wp2, x32));
nk_probe_err('besttree', 'E', 'non_tree', 1, @() besttree(x32));

%% ========================================================================
%% Local Canonical Unboxing Helpers
%% ========================================================================
function ok = h_centfrq_nout2_check(wname, iter)
    [cf, xval] = centfrq(wname, iter);
    ok = isscalar(cf) && cf > 0 && numel(xval) > 4 && all(isfinite(xval(:)));
end

function y = h_wavedec_rec_roundtrip(x, lev, wname)
    [c, l] = wavedec(x, lev, wname);
    y = waverec(c, l, wname);
end

function ok = h_wrcoef_sum_check(x, c, l, wname)
    a3 = wrcoef('a', c, l, wname, 3);
    d3 = wrcoef('d', c, l, wname, 3);
    d2 = wrcoef('d', c, l, wname, 2);
    d1 = wrcoef('d', c, l, wname, 1);
    ok = max(abs((a3 + d3 + d2 + d1) - x)) < 1e-11;
end

function ok = h_wenergy_sum100(c, l)
    [Ea, Ed] = wenergy(c, l);
    ok = abs((Ea + sum(Ed)) - 100.0) < 1e-10;
end

function out = h_unbox_wpdec(x, lev, wname)
    T = wpdec(x, lev, wname);
    x_rec = wprec(T);
    out = {wpcoef(T, [1, 0]), wpcoef(T, [1, 1]), x_rec, max(abs(x_rec(:) - x(:))) < 1e-11};
end

function out = h_unbox_wpdec_ent(x, lev, wname, etype, p)
    T = wpdec(x, lev, wname, etype, p);
    x_rec = wprec(T);
    out = {wpcoef(T, [2, 0]), wpcoef(T, [2, 3]), max(abs(x_rec(:) - x(:))) < 1e-11};
end

function out = h_unbox_wpsplt_1(x)
    T1 = wpdec(x, 1, 'db2');
    T2 = wpsplt(T1, [1, 0]);
    x_rec = wprec(T2);
    out = {wpcoef(T2, [2, 0]), wpcoef(T2, [2, 1]), x_rec, max(abs(x_rec(:) - x(:))) < 1e-11};
end

function [cA, cD, x_rec] = h_unbox_wpsplt_3(x)
    T1 = wpdec(x, 1, 'db2');
    [T2, cA, cD] = wpsplt(T1, [1, 0]);
    x_rec = wprec(T2);
end

function out = h_unbox_besttree_1(T, x)
    B = besttree(T);
    x_rec = wprec(B);
    out = {wpcoef(B, 0), x_rec, max(abs(x_rec(:) - x(:))) < 1e-11};
end

function out = h_unbox_besttree_2(T, x)
    [B, E] = besttree(T);
    x_rec = wprec(B);
    out = {max(abs(x_rec(:) - x(:))) < 1e-11, ~isempty(E) && all(isfinite(E(:)))};
end

function y = h_idwt_per_rt(x)
    [cA_p, cD_p] = dwt(x, 'db2', 'mode', 'per');
    y = idwt(cA_p, cD_p, 'db2', numel(x), 'mode', 'per');
end
