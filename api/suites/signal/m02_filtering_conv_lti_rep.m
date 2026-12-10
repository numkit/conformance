% SPDX-License-Identifier: 0BSD
% Clean-room 5-Axis MATLAB R2025b API conformance probes:
% Signal 02 — Digital Filtering, Convolution, LTI Representations, Modeling & Filter Predicates.

F = nk_api_fixtures();

% Compact deterministic signals and LTI filter fixtures
N        = 64;
fs       = 1000;
t        = (0:N-1)' / fs;
sig      = sin(2 * pi * 50 * t) + 0.5 * cos(2 * pi * 180 * t);
sig_row  = sig.';
sig_cplx = sig + 0.25i * cos(2 * pi * 90 * t);
sig_mat  = [sig(1:24).'; 0.5 * sig(25:48).'];

b_fir = fir1(8, 0.35);
[b_iir, a_iir]         = butter(4, 0.25);
[z_iir, p_iir, k_iir]  = butter(4, 0.25);
[sos_mat, g_sos]       = tf2sos(b_iir, a_iir);
[A_ss, B_ss, C_ss, D_ss] = tf2ss(b_iir, a_iir);
B_ctf = sos_mat(:, 1:3);
A_ctf = sos_mat(:, 4:6);

h2d   = [0.1, 0.2, 0.1; 0.2, 0.8, 0.2; 0.1, 0.2, 0.1];
mat2d = [F.mat, F.mat2; F.mat2, F.mat];

ws_ref = linspace(0.1, 10, 16).';
hs_ref = freqs([1.0, 2.0], [1.0, 3.0, 5.0], ws_ref);
wz_ref = linspace(0, pi, 16).';
hz_ref = freqz([0.5, 0.25], [1.0, -0.4, 0.1], wz_ref);
h_imp  = filter(b_iir, a_iir, [1; zeros(23, 1)]);

%% ========================================================================
%% filter
%% ========================================================================
nk_probe('filter', 'A', 'fir_col',         1, @() filter(b_fir, 1, sig));
nk_probe('filter', 'A', 'iir_col',         1, @() filter(b_iir, a_iir, sig));
nk_probe('filter', 'A', 'with_zi',         2, @() filter(b_iir, a_iir, sig, [0.1; -0.05; 0.02; -0.01]));
nk_probe('filter', 'A', 'mat_dim2',        1, @() filter(b_fir, 1, sig_mat, [], 2));
nk_probe('filter', 'C', 'out2_y_zf',       2, @() filter(b_iir, a_iir, sig));
nk_probe('filter', 'D', 'row_vec',         1, @() filter(b_iir, a_iir, sig_row));
nk_probe('filter', 'D', 'single_in',       1, @() filter(b_fir, 1, single(sig)), 1e-5);
nk_probe('filter', 'D', 'cplx_in',         1, @() filter(b_iir, a_iir, sig_cplx));
nk_probe_err('filter', 'E', 'a0_zero_err', 1, @() filter([1, 0.5], [0, 0.5], sig));
nk_probe_err('filter', 'E', 'bad_zi_len',  1, @() filter(b_iir, a_iir, sig, [1, 2]));

%% ========================================================================
%% filter2
%% ========================================================================
nk_probe('filter2', 'A', 'same_def',       1, @() filter2(h2d, mat2d));
nk_probe('filter2', 'B', 'full_chr',       1, @() filter2(h2d, mat2d, 'full'));
nk_probe('filter2', 'B', 'valid_str',      1, @() filter2(h2d, mat2d, "valid"));
nk_probe('filter2', 'D', 'single_in',      1, @() filter2(h2d, single(mat2d)), 1e-5);
nk_probe_err('filter2', 'E', 'bad_shape',  1, @() filter2(h2d, mat2d, '__bad__'));

%% ========================================================================
%% filtfilt
%% ========================================================================
nk_probe('filtfilt', 'A', 'tf_col',        1, @() filtfilt(b_iir, a_iir, sig), 1e-8);
nk_probe('filtfilt', 'A', 'fir_col',       1, @() filtfilt(b_fir, 1, sig), 1e-8);
nk_probe('filtfilt', 'A', 'sos_gain',      1, @() filtfilt(sos_mat, g_sos, sig), 1e-8);
nk_probe('filtfilt', 'A', 'mat_cols',      1, @() filtfilt(b_iir, a_iir, [sig, 0.5 * sig]), 1e-8);
nk_probe('filtfilt', 'D', 'row_vec',       1, @() filtfilt(b_iir, a_iir, sig_row), 1e-8);
nk_probe('filtfilt', 'D', 'single_in',     1, @() filtfilt(single(b_iir), single(a_iir), single(sig)), 1e-4);
nk_probe_err('filtfilt', 'E', 'too_short', 1, @() filtfilt(b_iir, a_iir, [1.0; 2.0; 3.0]));

%% ========================================================================
%% fftfilt
%% ========================================================================
nk_probe('fftfilt', 'A', 'vec_def',        1, @() fftfilt(b_fir, sig), 1e-8);
nk_probe('fftfilt', 'A', 'vec_nfft32',     1, @() fftfilt(b_fir, sig, 32), 1e-8);
nk_probe('fftfilt', 'A', 'multi_b',        1, @() fftfilt([b_fir(:), flipud(b_fir(:))], sig), 1e-8);
nk_probe('fftfilt', 'D', 'mat_sig',        1, @() fftfilt(b_fir, [sig, -sig]), 1e-8);
nk_probe('fftfilt', 'D', 'cplx_sig',       1, @() fftfilt(b_fir, sig_cplx), 1e-8);
nk_probe_err('fftfilt', 'E', 'arg1_err',   1, @() fftfilt(b_fir));

%% ========================================================================
%% sosfilt
%% ========================================================================
nk_probe('sosfilt', 'A', 'col_def',        1, @() sosfilt(sos_mat, sig), 1e-8);
nk_probe('sosfilt', 'A', 'mat_dim1',       1, @() sosfilt(sos_mat, [sig, 2 * sig]), 1e-8);
nk_probe('sosfilt', 'A', 'mat_dim2',       1, @() sosfilt(sos_mat, sig_mat, 2), 1e-8);
nk_probe('sosfilt', 'D', 'row_vec',        1, @() sosfilt(sos_mat, sig_row), 1e-8);
nk_probe('sosfilt', 'D', 'single_in',      1, @() sosfilt(single(sos_mat), single(sig)), 1e-4);
nk_probe('sosfilt', 'D', 'cplx_in',        1, @() sosfilt(sos_mat, sig_cplx), 1e-8);
nk_probe_err('sosfilt', 'E', 'bad_cols',   1, @() sosfilt([1, 2, 3, 4], sig));

%% ========================================================================
%% upfirdn
%% ========================================================================
nk_probe('upfirdn', 'A', 'up_only',        1, @() upfirdn(sig(1:16), b_fir, 3), 1e-8);
nk_probe('upfirdn', 'A', 'up3_dn2',        1, @() upfirdn(sig(1:24), b_fir, 3, 2), 1e-8);
nk_probe('upfirdn', 'A', 'mat_cols',       1, @() upfirdn([sig(1:16), -sig(1:16)], b_fir(:), 2, 3), 1e-8);
nk_probe('upfirdn', 'D', 'row_vec',        1, @() upfirdn(sig_row(1:16), b_fir, 2, 3), 1e-8);
nk_probe('upfirdn', 'D', 'cplx_in',        1, @() upfirdn(sig_cplx(1:16), b_fir, 2, 1), 1e-8);
nk_probe_err('upfirdn', 'E', 'neg_rate',   1, @() upfirdn(sig(1:16), b_fir, -2, 1));

%% ========================================================================
%% medfilt1
%% ========================================================================
nk_probe('medfilt1', 'A', 'def_ord3',      1, @() medfilt1(sig(1:24)));
nk_probe('medfilt1', 'A', 'ord5',          1, @() medfilt1(sig(1:24), 5));
nk_probe('medfilt1', 'A', 'mat_dim2',      1, @() medfilt1(sig_mat, 3, [], 2));
nk_probe('medfilt1', 'B', 'omitnan_trunc', 1, @() medfilt1([1, NaN, 3, 5, 2, 4], 3, 'omitnan', 'truncate'));
nk_probe('medfilt1', 'B', 'incnan_zpad',   1, @() medfilt1([1, NaN, 3, 5, 2], 3, "includenan", "zeropad"));
nk_probe_err('medfilt1', 'E', 'bad_flag',  1, @() medfilt1(sig(1:16), 3, '__bad__'));

%% ========================================================================
%% sgolayfilt
%% ========================================================================
nk_probe('sgolayfilt', 'A', 'col_ord3_l7', 1, @() sgolayfilt(sig, 3, 7), 1e-8);
nk_probe('sgolayfilt', 'A', 'weighted',    1, @() sgolayfilt(sig, 2, 5, [1, 2, 3, 2, 1]), 1e-8);
nk_probe('sgolayfilt', 'A', 'mat_dim2',    1, @() sgolayfilt(sig_mat, 2, 5, [], 2), 1e-8);
nk_probe('sgolayfilt', 'D', 'row_vec',     1, @() sgolayfilt(sig_row, 2, 5), 1e-8);
nk_probe_err('sgolayfilt', 'E', 'even_fl', 1, @() sgolayfilt(sig, 2, 6));
nk_probe_err('sgolayfilt', 'E', 'ord_ge',  1, @() sgolayfilt(sig, 5, 5));

%% ========================================================================
%% conv
%% ========================================================================
nk_probe('conv', 'A', 'full_def',          1, @() conv(F.row, [1, -0.5, 0.25]));
nk_probe('conv', 'B', 'same_chr',          1, @() conv(F.row, [1, -0.5, 0.25], 'same'));
nk_probe('conv', 'B', 'valid_str',         1, @() conv(F.row, [1, -0.5, 0.25], "valid"));
nk_probe('conv', 'D', 'col_cplx',          1, @() conv(F.cplx_row.', [1; 0.5i]));
nk_probe('conv', 'D', 'single_in',         1, @() conv(F.sng_row, single([1, 2, 1])), 1e-6);
nk_probe_err('conv', 'E', 'mat_err',       1, @() conv(F.mat, F.mat2));
nk_probe_err('conv', 'E', 'bad_shape',     1, @() conv(F.row, [1, 2], '__bad__'));

%% ========================================================================
%% conv2
%% ========================================================================
nk_probe('conv2', 'A', 'mat_full',         1, @() conv2(F.mat, h2d));
nk_probe('conv2', 'A', 'separable',        1, @() conv2([1, 2, 1], [1, -1], F.mat));
nk_probe('conv2', 'B', 'same_chr',         1, @() conv2(F.mat, h2d, 'same'));
nk_probe('conv2', 'B', 'sep_valid_str',    1, @() conv2([1, 2], [1, -1], F.mat, "valid"));
nk_probe('conv2', 'D', 'cplx_mat',         1, @() conv2(F.cplx, [1, 1i; -1i, 1], 'same'));
nk_probe_err('conv2', 'E', 'bad_shape',    1, @() conv2(F.mat, h2d, '__bad__'));

%% ========================================================================
%% convn
%% ========================================================================
nk_probe('convn', 'A', 'nd3_full',         1, @() convn(F.nd3, ones(2, 2, 2)));
nk_probe('convn', 'B', 'same_chr',         1, @() convn(F.nd3, ones(2, 2, 2), 'same'));
nk_probe('convn', 'B', 'valid_str',        1, @() convn(F.nd3, ones(2, 2, 1), "valid"));
nk_probe('convn', 'D', 'single_in',        1, @() convn(F.sng, single([1, -1; 0.5, 2]), 'same'), 1e-6);
nk_probe_err('convn', 'E', 'bad_shape',    1, @() convn(F.nd3, ones(2, 2, 2), '__bad__'));

%% ========================================================================
%% cconv
%% ========================================================================
nk_probe('cconv', 'A', 'lin_def',          1, @() cconv([1, 2, 3, 4], [1, -1, 0.5]), 1e-9);
nk_probe('cconv', 'A', 'mod_n4',           1, @() cconv([1, 2, 3, 4], [1, -1, 0.5], 4), 1e-9);
nk_probe('cconv', 'A', 'mod_n2',           1, @() cconv([1, 2, 3, 4], [1, -1, 0.5], 2), 1e-9);
nk_probe('cconv', 'D', 'col_cplx',         1, @() cconv([1+1i; 2-1i; 3], [0.5; -1i], 3), 1e-9);
nk_probe_err('cconv', 'E', 'zero_n_err',   1, @() cconv([1, 2, 3], [1, 2], 0));

%% ========================================================================
%% convmtx
%% ========================================================================
nk_probe('convmtx', 'A', 'row_h',          1, @() convmtx([1, -0.5, 0.25], 4));
nk_probe('convmtx', 'A', 'col_h',          1, @() convmtx([1; -0.5; 0.25], 4));
nk_probe('convmtx', 'D', 'cplx_h',         1, @() convmtx([1+1i, -0.5i], 3));
nk_probe_err('convmtx', 'E', 'arg1_err',   1, @() convmtx([1, 2, 3]));

%% ========================================================================
%% deconv
%% ========================================================================
nk_probe('deconv', 'A', 'exact_div',       1, @() deconv(conv([1, 2, 3], [1, 1]), [1, 1]), 1e-9);
nk_probe('deconv', 'C', 'out2_q_r',        2, @() deconv([2, 7, 9, 5], [1, 2]), 1e-9);
nk_probe('deconv', 'D', 'col_cplx',        2, @() deconv([1+2i; 3-1i; 2+1i], [1; -1i]), 1e-9);
nk_probe_err('deconv', 'E', 'zero_lead',   2, @() deconv([1, 2, 3], [0, 1]));

%% ========================================================================
%% tf2sos
%% ========================================================================
nk_probe('tf2sos', 'A', 'out1_sos',        1, @() tf2sos(b_iir, a_iir), 1e-8);
nk_probe('tf2sos', 'B', 'up_inf_chr',      2, @() tf2sos(b_iir, a_iir, 'up', 'inf'), 1e-8);
nk_probe('tf2sos', 'B', 'down_two_str',    2, @() tf2sos(b_iir, a_iir, "down", "two"), 1e-8);
nk_probe('tf2sos', 'B', 'up_none',         2, @() tf2sos(b_iir, a_iir, 'up', 'none'), 1e-8);
nk_probe('tf2sos', 'C', 'out2_sos_g',      2, @() tf2sos(b_iir, a_iir), 1e-8);
nk_probe_err('tf2sos', 'E', 'bad_dir',     1, @() tf2sos(b_iir, a_iir, '__bad__'));

%% ========================================================================
%% sos2tf
%% ========================================================================
nk_probe('sos2tf', 'A', 'def_g1',          2, @() sos2tf(sos_mat), 1e-8);
nk_probe('sos2tf', 'A', 'with_gain',       2, @() sos2tf(sos_mat, g_sos), 1e-8);
nk_probe('sos2tf', 'C', 'out1_b',          1, @() sos2tf(sos_mat, g_sos), 1e-8);
nk_probe_err('sos2tf', 'E', 'bad_cols',    2, @() sos2tf([1, 2, 3]));

%% ========================================================================
%% zp2sos
%% ========================================================================
nk_probe('zp2sos', 'A', 'zp_2arg',         1, @() zp2sos(z_iir, p_iir), 1e-8);
nk_probe('zp2sos', 'A', 'zpk_3arg',        1, @() zp2sos(z_iir, p_iir, k_iir), 1e-8);
nk_probe('zp2sos', 'B', 'down_inf',        2, @() zp2sos(z_iir, p_iir, k_iir, 'down', 'inf'), 1e-8);
nk_probe('zp2sos', 'B', 'up_two_str',      2, @() zp2sos(z_iir, p_iir, k_iir, "up", "two"), 1e-8);
nk_probe('zp2sos', 'C', 'out2_sos_g',      2, @() zp2sos(z_iir, p_iir, k_iir), 1e-8);
nk_probe_err('zp2sos', 'E', 'bad_flag',    1, @() zp2sos(z_iir, p_iir, k_iir, '__bad__'));

%% ========================================================================
%% sos2zp
%% ========================================================================
nk_probe('sos2zp', 'A', 'def_g1',          3, @() sos2zp(sos_mat), 1e-8);
nk_probe('sos2zp', 'A', 'with_gain',       3, @() sos2zp(sos_mat, g_sos), 1e-8);
nk_probe('sos2zp', 'C', 'out2_zp',         2, @() sos2zp(sos_mat, g_sos), 1e-8);
nk_probe_err('sos2zp', 'E', 'bad_cols',    3, @() sos2zp([1, 2, 3]));

%% ========================================================================
%% tf2zpk
%% ========================================================================
nk_probe('tf2zpk', 'A', 'iir_out3',        3, @() tf2zpk(b_iir, a_iir), 1e-8);
nk_probe('tf2zpk', 'A', 'fir_out3',        3, @() tf2zpk([1, -0.5, 0.25], 1), 1e-8);
nk_probe('tf2zpk', 'C', 'out2_zp',         2, @() tf2zpk(b_iir, a_iir), 1e-8);
nk_probe_err('tf2zpk', 'E', 'arg0_err',    3, @() tf2zpk());

%% ========================================================================
%% ctf2zp
%% ========================================================================
nk_probe('ctf2zp', 'A', 'sos_1arg',        3, @() ctf2zp(sos_mat), 1e-8);
nk_probe('ctf2zp', 'A', 'ba_2arg',         3, @() ctf2zp(B_ctf, A_ctf), 1e-8);
nk_probe('ctf2zp', 'A', 'ba_g_scal',       3, @() ctf2zp(B_ctf, A_ctf, 0.5), 1e-8);
nk_probe('ctf2zp', 'A', 'ba_g_vec',        3, @() ctf2zp(B_ctf, A_ctf, [0.5, 0.8, 1.2]), 1e-8);
nk_probe('ctf2zp', 'C', 'out2_zp',         2, @() ctf2zp(B_ctf, A_ctf), 1e-8);
nk_probe_err('ctf2zp', 'E', 'bad_g_len',   3, @() ctf2zp(B_ctf, A_ctf, [1, 2, 3, 4, 5]));

%% ========================================================================
%% scaleFilterSections
%% ========================================================================
nk_probe('scaleFilterSections', 'A', 'scal_g',    1, @() scaleFilterSections(B_ctf, 0.25), 1e-8);
nk_probe('scaleFilterSections', 'A', 'row_vec_g', 1, @() scaleFilterSections(B_ctf, [0.5, 2.0, 1.5]), 1e-8);
nk_probe('scaleFilterSections', 'D', 'col_vec_g', 1, @() scaleFilterSections(B_ctf, [0.5; 2.0; 1.5]), 1e-8);
nk_probe_err('scaleFilterSections', 'E', 'bad_g', 1, @() scaleFilterSections(B_ctf, [1, 2, 3, 4, 5]));

%% ========================================================================
%% cell2sos
%% ========================================================================
nk_probe('cell2sos', 'A', 'two_sec',       1, @() cell2sos({{[0.2, 0.4, 0.2], [1.0, -0.3, 0.1]}, {[0.5, 0.5, 0.0], [1.0, -0.2, 0.0]}}), 1e-8);
nk_probe('cell2sos', 'A', 'lead_gain',     2, @() cell2sos({{0.5, 1}, {[0.2, 0.4, 0.2], [1.0, -0.3, 0.1]}}), 1e-8);
nk_probe('cell2sos', 'C', 'out2_sos_g',    2, @() cell2sos({{[0.2, 0.4, 0.2], [1.0, -0.3, 0.1]}, {[0.5, 0.5, 0.0], [1.0, -0.2, 0.0]}}), 1e-8);
nk_probe_err('cell2sos', 'E', 'not_cell',  1, @() cell2sos([1, 2, 3, 1, 0, 0]));

%% ========================================================================
%% tf2ss
%% ========================================================================
nk_probe('tf2ss', 'A', 'siso_out4',        4, @() tf2ss(b_iir, a_iir), 1e-8);
nk_probe('tf2ss', 'A', 'simo_out4',        4, @() tf2ss([b_iir; fliplr(b_iir)], a_iir), 1e-8);
nk_probe('tf2ss', 'C', 'out1_A',           1, @() tf2ss(b_iir, a_iir), 1e-8);
nk_probe_err('tf2ss', 'E', 'arg1_err',     4, @() tf2ss(b_iir));

%% ========================================================================
%% ss2tf
%% ========================================================================
nk_probe('ss2tf', 'A', 'siso_4arg',        2, @() ss2tf(A_ss, B_ss, C_ss, D_ss), 1e-8);
nk_probe('ss2tf', 'A', 'siso_iu1',         2, @() ss2tf(A_ss, B_ss, C_ss, D_ss, 1), 1e-8);
nk_probe('ss2tf', 'C', 'out1_b',           1, @() ss2tf(A_ss, B_ss, C_ss, D_ss), 1e-8);
nk_probe_err('ss2tf', 'E', 'bad_abcd',     2, @() ss2tf(eye(2), ones(3, 1), [1, 1], 0));

%% ========================================================================
%% ss2zp
%% ========================================================================
nk_probe('ss2zp', 'A', 'siso_4arg',        3, @() ss2zp(A_ss, B_ss, C_ss, D_ss), 1e-8);
nk_probe('ss2zp', 'A', 'siso_iu1',         3, @() ss2zp(A_ss, B_ss, C_ss, D_ss, 1), 1e-8);
nk_probe('ss2zp', 'C', 'out2_zp',          2, @() ss2zp(A_ss, B_ss, C_ss, D_ss), 1e-8);
nk_probe_err('ss2zp', 'E', 'bad_abcd',     3, @() ss2zp(eye(2), ones(3, 1), [1, 1], 0));

%% ========================================================================
%% ss2sos
%% ========================================================================
nk_probe('ss2sos', 'A', 'siso_out1',       1, @() ss2sos(A_ss, B_ss, C_ss, D_ss), 1e-8);
nk_probe('ss2sos', 'B', 'iu_up_inf',       2, @() ss2sos(A_ss, B_ss, C_ss, D_ss, 1, 'up', 'inf'), 1e-8);
nk_probe('ss2sos', 'B', 'down_two',        2, @() ss2sos(A_ss, B_ss, C_ss, D_ss, 'down', 'two'), 1e-8);
nk_probe('ss2sos', 'C', 'out2_sos_g',      2, @() ss2sos(A_ss, B_ss, C_ss, D_ss), 1e-8);
nk_probe_err('ss2sos', 'E', 'bad_abcd',    1, @() ss2sos(eye(2), ones(3, 1), [1, 1], 0));

%% ========================================================================
%% sos2ss
%% ========================================================================
nk_probe('sos2ss', 'A', 'def_g1',          4, @() sos2ss(sos_mat), 1e-8);
nk_probe('sos2ss', 'A', 'with_gain',       4, @() sos2ss(sos_mat, g_sos), 1e-8);
nk_probe('sos2ss', 'C', 'out1_A',          1, @() sos2ss(sos_mat), 1e-8);
nk_probe_err('sos2ss', 'E', 'bad_cols',    4, @() sos2ss([1, 2, 3]));

%% ========================================================================
%% zp2ss
%% ========================================================================
nk_probe('zp2ss', 'A', 'zpk_out4',         4, @() zp2ss(z_iir, p_iir, k_iir), 1e-8);
nk_probe('zp2ss', 'A', 'allpole_out4',     4, @() zp2ss([], [-0.5; -1.0], 2.0), 1e-8);
nk_probe('zp2ss', 'C', 'out1_A',           1, @() zp2ss(z_iir, p_iir, k_iir), 1e-8);
nk_probe_err('zp2ss', 'E', 'arg2_err',     4, @() zp2ss(z_iir, p_iir));

%% ========================================================================
%% invfreqs
%% ========================================================================
nk_probe('invfreqs', 'A', 'basic_4arg',    2, @() invfreqs(hs_ref, ws_ref, 1, 2), 1e-6);
nk_probe('invfreqs', 'A', 'wt_iter',       2, @() invfreqs(hs_ref, ws_ref, 1, 2, ones(size(ws_ref)), 20, 1e-4), 1e-6);
nk_probe('invfreqs', 'B', 'complex_chr',   2, @() invfreqs(hs_ref, ws_ref, 'complex', 1, 2), 1e-6);
nk_probe_err('invfreqs', 'E', 'arg3_err',  2, @() invfreqs(hs_ref, ws_ref, 1));

%% ========================================================================
%% invfreqz
%% ========================================================================
nk_probe('invfreqz', 'A', 'basic_4arg',    2, @() invfreqz(hz_ref, wz_ref, 1, 2), 1e-6);
nk_probe('invfreqz', 'A', 'wt_iter',       2, @() invfreqz(hz_ref, wz_ref, 1, 2, ones(size(wz_ref)), 20, 1e-4), 1e-6);
nk_probe('invfreqz', 'B', 'complex_chr',   2, @() invfreqz(hz_ref, wz_ref, 'complex', 1, 2), 1e-6);
nk_probe_err('invfreqz', 'E', 'arg3_err',  2, @() invfreqz(hz_ref, wz_ref, 1));

%% ========================================================================
%% prony
%% ========================================================================
nk_probe('prony', 'A', 'ord_4_4',          2, @() prony(h_imp, 4, 4), 1e-7);
nk_probe('prony', 'A', 'ord_2_2',          2, @() prony(h_imp, 2, 2), 1e-7);
nk_probe('prony', 'C', 'out1_b',           1, @() prony(h_imp, 2, 2), 1e-7);
nk_probe_err('prony', 'E', 'arg2_err',     2, @() prony(h_imp, 2));

%% ========================================================================
%% stmcb
%% ========================================================================
nk_probe('stmcb', 'A', 'imp_3arg',         2, @() stmcb(h_imp, 2, 2), 1e-6);
nk_probe('stmcb', 'A', 'imp_niter',        2, @() stmcb(h_imp, 3, 3, 10), 1e-6);
nk_probe('stmcb', 'A', 'io_form',          2, @() stmcb(filter([1, 0.5], [1, -0.4, 0.1], sig(1:32)), sig(1:32), 1, 2, 10), 1e-6);
nk_probe_err('stmcb', 'E', 'arg2_err',     2, @() stmcb(h_imp, 2));

%% ========================================================================
%% polystab
%% ========================================================================
nk_probe('polystab', 'A', 'unstab_real',   1, @() polystab([1, -2.5, 1]), 1e-8);
nk_probe('polystab', 'A', 'already_stab',  1, @() polystab(a_iir), 1e-8);
nk_probe('polystab', 'D', 'cplx_poly',     1, @() polystab([1, -1.5 + 0.5i, 0.4i]), 1e-8);
nk_probe_err('polystab', 'E', 'arg0_err',  1, @() polystab());

%% ========================================================================
%% polyscale
%% ========================================================================
nk_probe('polyscale', 'A', 'real_alpha',   1, @() polyscale([1, -0.8, 0.15], 0.9), 1e-8);
nk_probe('polyscale', 'A', 'cplx_alpha',   1, @() polyscale([1, -0.8, 0.15], 0.85 * exp(1i * 0.2)), 1e-8);
nk_probe('polyscale', 'D', 'col_poly',     1, @() polyscale([1; -0.5; 0.2], 0.5), 1e-8);
nk_probe_err('polyscale', 'E', 'arg1_err', 1, @() polyscale([1, -0.5]));

%% ========================================================================
%% filternorm
%% ========================================================================
nk_probe('filternorm', 'A', 'l2_def',      1, @() filternorm(b_iir, a_iir), 1e-7);
nk_probe('filternorm', 'A', 'l2_explicit', 1, @() filternorm(b_iir, a_iir, 2), 1e-7);
nk_probe('filternorm', 'A', 'linf_norm',   1, @() filternorm(b_iir, a_iir, inf), 1e-7);
nk_probe('filternorm', 'A', 'l2_tol',      1, @() filternorm(b_iir, a_iir, 2, 1e-6), 1e-7);
nk_probe_err('filternorm', 'E', 'bad_p',   1, @() filternorm(b_iir, a_iir, 3));

%% ========================================================================
%% filtord
%% ========================================================================
nk_probe('filtord', 'A', 'fir_1arg',       1, @() filtord(b_fir));
nk_probe('filtord', 'A', 'tf_2arg',        1, @() filtord(b_iir, a_iir));
nk_probe('filtord', 'A', 'sos_1arg',       1, @() filtord(sos_mat));
nk_probe('filtord', 'B', 'ctf_chr',        1, @() filtord(B_ctf, A_ctf, 'ctf'));
nk_probe_err('filtord', 'E', 'arg0_err',   1, @() filtord());

%% ========================================================================
%% firtype
%% ========================================================================
nk_probe('firtype', 'A', 'type1_evensym',  1, @() firtype([0.1, 0.3, 0.5, 0.3, 0.1]));
nk_probe('firtype', 'A', 'type2_oddsym',   1, @() firtype([0.1, 0.4, 0.4, 0.1]));
nk_probe('firtype', 'A', 'type3_evenasym', 1, @() firtype([-0.2, -0.4, 0, 0.4, 0.2]));
nk_probe('firtype', 'A', 'type4_oddasym',  1, @() firtype([-0.2, -0.5, 0.5, 0.2]));
nk_probe_err('firtype', 'E', 'nonlin_err', 1, @() firtype([1, 2, 0.5]));

%% ========================================================================
%% isallpass
%% ========================================================================
nk_probe('isallpass', 'A', 'true_ap',      1, @() isallpass([0.2, -0.5, 1.0], [1.0, -0.5, 0.2]));
nk_probe('isallpass', 'A', 'false_iir',    1, @() isallpass(b_iir, a_iir));
nk_probe('isallpass', 'A', 'with_tol',     1, @() isallpass([0.2, -0.5, 1.0], [1.0, -0.5, 0.2], 1e-8));
nk_probe('isallpass', 'D', 'cplx_ap',      1, @() isallpass([-0.3i, 1.0], [1.0, 0.3i]));
nk_probe_err('isallpass', 'E', 'arg0_err', 1, @() isallpass());

%% ========================================================================
%% islinphase
%% ========================================================================
nk_probe('islinphase', 'A', 'true_fir',    1, @() islinphase(b_fir));
nk_probe('islinphase', 'A', 'false_iir',   1, @() islinphase(b_iir, a_iir));
nk_probe('islinphase', 'A', 'with_tol',    1, @() islinphase(b_fir, 1, 1e-8));
nk_probe('islinphase', 'A', 'sos_1arg',    1, @() islinphase(sos_mat));
nk_probe('islinphase', 'B', 'ctf_chr',     1, @() islinphase(B_ctf, A_ctf, 'ctf'));
nk_probe_err('islinphase', 'E', 'arg0',    1, @() islinphase());

%% ========================================================================
%% isminphase
%% ========================================================================
nk_probe('isminphase', 'A', 'true_mp',     1, @() isminphase([1.0, 0.4], [1.0, -0.3]));
nk_probe('isminphase', 'A', 'false_nmp',   1, @() isminphase([1.0, 2.0], 1));
nk_probe('isminphase', 'A', 'with_tol',    1, @() isminphase([1.0, 0.4], [1.0, -0.3], 1e-8));
nk_probe('isminphase', 'A', 'sos_1arg',    1, @() isminphase(sos_mat));
nk_probe('isminphase', 'B', 'ctf_chr',     1, @() isminphase(B_ctf, A_ctf, 'ctf'));
nk_probe_err('isminphase', 'E', 'arg0',    1, @() isminphase());

%% ========================================================================
%% ismaxphase
%% ========================================================================
nk_probe('ismaxphase', 'A', 'true_maxp',   1, @() ismaxphase([1.0, 2.5], 1));
nk_probe('ismaxphase', 'A', 'false_minp',  1, @() ismaxphase([1.0, 0.3], 1));
nk_probe('ismaxphase', 'A', 'tf_2arg',     1, @() ismaxphase([1.0, 2.0], [1.0, -0.3]));
nk_probe('ismaxphase', 'A', 'with_tol',    1, @() ismaxphase([1.0, 2.5], 1, 1e-8));
nk_probe('ismaxphase', 'B', 'ctf_chr',     1, @() ismaxphase(B_ctf, A_ctf, 'ctf'));
nk_probe_err('ismaxphase', 'E', 'arg0',    1, @() ismaxphase());

%% ========================================================================
%% isstable
%% ========================================================================
nk_probe('isstable', 'A', 'true_iir',      1, @() isstable(b_iir, a_iir));
nk_probe('isstable', 'A', 'false_unstab',  1, @() isstable(1, [1.0, -2.5, 1.2]));
nk_probe('isstable', 'A', 'sos_1arg',      1, @() isstable(sos_mat));
nk_probe('isstable', 'B', 'ctf_chr',       1, @() isstable(B_ctf, A_ctf, 'ctf'));
nk_probe_err('isstable', 'E', 'arg0_err',  1, @() isstable());
