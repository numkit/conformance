% SPDX-License-Identifier: 0BSD
% Clean-room 5-Axis MATLAB R2025b API conformance probes:
% Signal 03 — Spectral Transforms, Cepstrum, Windows & Linear Prediction / AR Modeling.

F = nk_api_fixtures();

% Compact deterministic signals & modeling fixtures
t32      = (0:31)' / 1000;
sig32    = sin(2 * pi * 60 * t32) + 0.45 * cos(2 * pi * 190 * t32) + 0.15 * sin(2 * pi * 310 * t32);
sig16    = sig32(1:16);
sig8     = sig32(1:8);
cplx16   = sig16 + 0.3i * cos(2 * pi * 110 * t32(1:16));

% Strictly minimum-phase damped sequence for branch-cut-free cepstrum
x_cep    = (0.5 .^ (0:7)).';

% Strictly SPD autocorrelation, minimum-phase LPC poly, reflection coeffs (|k| < 1), LSF in (0, pi)
r_ac     = [4.0; 1.5; 0.5; 0.1];
a_lpc    = [1.0, -0.75, 0.35, -0.1];
k_rc     = [-0.6; 0.3; -0.15];
lsf_vec  = [0.4; 1.2; 2.3];
is_vec   = [0.25; -0.15; 0.1];

%% ========================================================================
%% fft & ifft
%% ========================================================================
nk_probe('fft', 'A', 'vec_def',             1, @() fft(sig8), 1e-9);
nk_probe('fft', 'A', 'vec_pad16',           1, @() fft(sig8, 16), 1e-9);
nk_probe('fft', 'A', 'mat_dim2',            1, @() fft(F.mat, 4, 2), 1e-9);
nk_probe('fft', 'D', 'single_cplx',         1, @() fft(single(F.cplx_row)), 1e-5);
nk_probe('fft', 'D', 'empty_03',            1, @() fft(F.e03));
nk_probe_err('fft', 'E', 'neg_n_err',       1, @() fft(sig8, -2));

nk_probe('ifft', 'A', 'vec_def',            1, @() ifft(fft(sig8)), 1e-9);
nk_probe('ifft', 'A', 'vec_n16',            1, @() ifft(fft(sig8), 16), 1e-9);
nk_probe('ifft', 'A', 'mat_dim2',           1, @() ifft(fft(F.mat, [], 2), [], 2), 1e-9);
nk_probe('ifft', 'B', 'sym_chr',            1, @() ifft(fft(F.row), 'symmetric'), 1e-9);
nk_probe('ifft', 'B', 'nonsym_str',         1, @() ifft(fft(F.cplx_row), "nonsymmetric"), 1e-9);
nk_probe_err('ifft', 'E', 'neg_n_err',      1, @() ifft(sig8, -2));

%% ========================================================================
%% fft2 & ifft2
%% ========================================================================
nk_probe('fft2', 'A', 'mat_def',            1, @() fft2(F.mat), 1e-9);
nk_probe('fft2', 'A', 'mat_pad',            1, @() fft2(F.mat, 4, 6), 1e-9);
nk_probe('fft2', 'D', 'cplx_mat',           1, @() fft2(F.cplx), 1e-9);
nk_probe('fft2', 'D', 'single_mat',         1, @() fft2(F.sng), 1e-5);
nk_probe_err('fft2', 'E', 'neg_m_err',      1, @() fft2(F.mat, -1, 4));

nk_probe('ifft2', 'A', 'mat_def',           1, @() ifft2(fft2(F.mat)), 1e-9);
nk_probe('ifft2', 'A', 'mat_pad',           1, @() ifft2(fft2(F.mat), 4, 6), 1e-9);
nk_probe('ifft2', 'B', 'sym_chr',           1, @() ifft2(fft2(F.mat), 'symmetric'), 1e-9);
nk_probe('ifft2', 'B', 'nonsym_str',        1, @() ifft2(fft2(F.cplx), "nonsymmetric"), 1e-9);
nk_probe_err('ifft2', 'E', 'bad_flag',     1, @() ifft2(F.mat, '__bad__'));

%% ========================================================================
%% fftn & ifftn
%% ========================================================================
nk_probe('fftn', 'A', 'nd3_def',            1, @() fftn(F.nd3), 1e-9);
nk_probe('fftn', 'A', 'nd3_sz',             1, @() fftn(F.nd3, [4, 4, 2]), 1e-9);
nk_probe('fftn', 'D', 'single_mat',         1, @() fftn(F.sng), 1e-5);
nk_probe_err('fftn', 'E', 'neg_sz_err',     1, @() fftn(F.nd3, [-1, 2, 2]));

nk_probe('ifftn', 'A', 'nd3_def',           1, @() ifftn(fftn(F.nd3)), 1e-9);
nk_probe('ifftn', 'A', 'nd3_sz',            1, @() ifftn(fftn(F.nd3), [4, 4, 2]), 1e-9);
nk_probe('ifftn', 'B', 'sym_chr',           1, @() ifftn(fftn(F.nd3), 'symmetric'), 1e-9);
nk_probe('ifftn', 'B', 'nonsym_str',        1, @() ifftn(fftn(F.cplx), "nonsymmetric"), 1e-9);
nk_probe_err('ifftn', 'E', 'neg_sz_err',    1, @() ifftn(F.nd3, [-1, 2, 2]));

%% ========================================================================
%% fftshift & ifftshift
%% ========================================================================
nk_probe('fftshift', 'A', 'odd_row',        1, @() fftshift(F.row));
nk_probe('fftshift', 'A', 'even_col',       1, @() fftshift((1:6).'));
nk_probe('fftshift', 'A', 'mat_dim2',       1, @() fftshift(F.mat, 2));
nk_probe('fftshift', 'D', 'nd3_all',        1, @() fftshift(F.nd3));
nk_probe_err('fftshift', 'E', 'bad_dim',    1, @() fftshift(F.mat, 0));

nk_probe('ifftshift', 'A', 'odd_row',       1, @() ifftshift(fftshift(F.row)));
nk_probe('ifftshift', 'A', 'even_col',      1, @() ifftshift((1:6).'));
nk_probe('ifftshift', 'A', 'mat_dim1',      1, @() ifftshift(F.mat, 1));
nk_probe('ifftshift', 'D', 'nd3_all',       1, @() ifftshift(fftshift(F.nd3)));
nk_probe_err('ifftshift', 'E', 'bad_dim',   1, @() ifftshift(F.mat, -1));

%% ========================================================================
%% dftmtx
%% ========================================================================
nk_probe('dftmtx', 'A', 'n1',               1, @() dftmtx(1), 1e-9);
nk_probe('dftmtx', 'A', 'n4',               1, @() dftmtx(4), 1e-9);
nk_probe('dftmtx', 'A', 'n8',               1, @() dftmtx(8), 1e-9);
nk_probe_err('dftmtx', 'E', 'nan_err',      1, @() dftmtx(NaN));
nk_probe_err('dftmtx', 'E', 'arg0_err',     1, @() dftmtx());

%% ========================================================================
%% dct & idct
%% ========================================================================
nk_probe('dct', 'A', 'col_def',             1, @() dct(sig8), 1e-9);
nk_probe('dct', 'A', 'pad_n12',             1, @() dct(sig8, 12), 1e-9);
nk_probe('dct', 'A', 'mat_dim2',            1, @() dct(F.mat, [], 2), 1e-9);
nk_probe('dct', 'B', 'type1_nv',            1, @() dct(sig8, 'Type', 1), 1e-9);
nk_probe('dct', 'B', 'type2_nv',            1, @() dct(sig8, 'Type', 2), 1e-9);
nk_probe('dct', 'B', 'type3_nv',            1, @() dct(sig8, 'Type', 3), 1e-9);
nk_probe('dct', 'B', 'type4_str',           1, @() dct(sig8, "Type", 4), 1e-9);
nk_probe('dct', 'D', 'single_row',          1, @() dct(F.sng_row), 1e-5);
nk_probe_err('dct', 'E', 'bad_type',        1, @() dct(sig8, 'Type', 9));

nk_probe('idct', 'A', 'col_def',            1, @() idct(dct(sig8)), 1e-9);
nk_probe('idct', 'A', 'pad_n12',            1, @() idct(dct(sig8), 12), 1e-9);
nk_probe('idct', 'A', 'mat_dim2',           1, @() idct(dct(F.mat, [], 2), [], 2), 1e-9);
nk_probe('idct', 'B', 'type1_nv',           1, @() idct(dct(sig8, 'Type', 1), 'Type', 1), 1e-9);
nk_probe('idct', 'B', 'type4_str',          1, @() idct(dct(sig8, "Type", 4), "Type", 4), 1e-9);
nk_probe_err('idct', 'E', 'bad_type',       1, @() idct(sig8, 'Type', 9));

%% ========================================================================
%% dst & idst
%% ========================================================================
nk_probe('dst', 'A', 'col_def',             1, @() dst(sig8), 1e-9);
nk_probe('dst', 'A', 'pad_n12',             1, @() dst(sig8, 12), 1e-9);
nk_probe('dst', 'A', 'trunc_n4',            1, @() dst(sig8, 4), 1e-9);
nk_probe('dst', 'D', 'mat_cols',            1, @() dst(F.mat), 1e-9);
nk_probe_err('dst', 'E', 'arg0_err',        1, @() dst());

nk_probe('idst', 'A', 'col_roundtrip',      1, @() idst(dst(sig8)), 1e-9);
nk_probe('idst', 'A', 'pad_n12',            1, @() idst(dst(sig8), 12), 1e-9);
nk_probe('idst', 'D', 'mat_cols',           1, @() idst(dst(F.mat)), 1e-9);
nk_probe_err('idst', 'E', 'arg0_err',       1, @() idst());

%% ========================================================================
%% fwht & ifwht
%% ========================================================================
nk_probe('fwht', 'A', 'vec8_def',           1, @() fwht(sig8), 1e-9);
nk_probe('fwht', 'A', 'vec_pad16',          1, @() fwht(sig8, 16), 1e-9);
nk_probe('fwht', 'B', 'hadamard_chr',       1, @() fwht(sig8, 8, 'hadamard'), 1e-9);
nk_probe('fwht', 'B', 'dyadic_str',         1, @() fwht(sig8, 8, "dyadic"), 1e-9);
nk_probe('fwht', 'B', 'sequency_chr',       1, @() fwht(sig8, 8, 'sequency'), 1e-9);
nk_probe_err('fwht', 'E', 'not_pow2',       1, @() fwht(sig8, 6));

nk_probe('ifwht', 'A', 'vec8_roundtrip',    1, @() ifwht(fwht(sig8)), 1e-9);
nk_probe('ifwht', 'B', 'hadamard_chr',      1, @() ifwht(fwht(sig8, 8, 'hadamard'), 8, 'hadamard'), 1e-9);
nk_probe('ifwht', 'B', 'dyadic_str',        1, @() ifwht(fwht(sig8, 8, "dyadic"), 8, "dyadic"), 1e-9);
nk_probe_err('ifwht', 'E', 'not_pow2',      1, @() ifwht(sig8, 6));

%% ========================================================================
%% czt & goertzel
%% ========================================================================
nk_probe('czt', 'A', 'def_1arg',            1, @() czt(sig8), 1e-8);
nk_probe('czt', 'A', 'len_m6',              1, @() czt(sig8, 6), 1e-8);
nk_probe('czt', 'A', 'spiral_mwa',          1, @() czt(sig16, 8, 0.98 * exp(-1i * 2 * pi / 16), 1.0), 1e-8);
nk_probe('czt', 'D', 'mat_cols',            1, @() czt([sig8, 0.5 * sig8], 4), 1e-8);
nk_probe_err('czt', 'E', 'arg0_err',        1, @() czt());

nk_probe('goertzel', 'A', 'all_bins',       1, @() goertzel(sig16), 1e-8);
nk_probe('goertzel', 'A', 'sub_bins',       1, @() goertzel(sig16, [2, 5, 8]), 1e-8);
nk_probe('goertzel', 'A', 'mat_dim2',       1, @() goertzel(F.mat, [1, 3], 2), 1e-8);
nk_probe('goertzel', 'D', 'cplx_in',        1, @() goertzel(cplx16, [1, 4]), 1e-8);
nk_probe_err('goertzel', 'E', 'bad_dim',    1, @() goertzel(sig16, 1, 0));

%% ========================================================================
%% hilbert
%% ========================================================================
nk_probe('hilbert', 'A', 'col_vec',         1, @() hilbert(sig16), 1e-9);
nk_probe('hilbert', 'A', 'pad_n32',         1, @() hilbert(sig16, 32), 1e-9);
nk_probe('hilbert', 'A', 'trunc_n8',        1, @() hilbert(sig16, 8), 1e-9);
nk_probe('hilbert', 'D', 'row_vec',         1, @() hilbert(sig16.'), 1e-9);
nk_probe('hilbert', 'D', 'mat_cols',        1, @() hilbert([sig16, -0.5 * sig16]), 1e-9);
nk_probe('hilbert', 'D', 'single_in',       1, @() hilbert(single(sig16)), 1e-5);
nk_probe_err('hilbert', 'E', 'arg0_err',    1, @() hilbert());

%% ========================================================================
%% rceps, cceps & icceps
%% ========================================================================
nk_probe('rceps', 'A', 'out1_y',            1, @() rceps(x_cep), 1e-8);
nk_probe('rceps', 'C', 'out2_y_ym',         2, @() rceps(x_cep), 1e-8);
nk_probe('rceps', 'D', 'row_in',            2, @() rceps(x_cep.'), 1e-8);
nk_probe_err('rceps', 'E', 'arg0_err',      1, @() rceps());

nk_probe('cceps', 'A', 'def_len',           1, @() cceps(x_cep), 1e-8);
nk_probe('cceps', 'A', 'pad_n16',           1, @() cceps(x_cep, 16), 1e-8);
nk_probe('cceps', 'C', 'out2_xhat_nd',      2, @() cceps(x_cep), 1e-8);
nk_probe_err('cceps', 'E', 'arg0_err',      1, @() cceps());

nk_probe('icceps', 'A', 'def_nd0',          1, @() icceps(cceps(x_cep)), 1e-8);
nk_probe('icceps', 'A', 'explicit_nd0',     1, @() icceps(cceps(x_cep), 0), 1e-8);
nk_probe('icceps', 'D', 'row_in',           1, @() icceps(cceps(x_cep.'), 0), 1e-8);
nk_probe_err('icceps', 'E', 'arg0_err',     1, @() icceps());

%% ========================================================================
%% bitrevorder & nextpow2
%% ========================================================================
nk_probe('bitrevorder', 'A', 'col8_out1',   1, @() bitrevorder((1:8).'));
nk_probe('bitrevorder', 'C', 'col8_out2',   2, @() bitrevorder((1:8).'));
nk_probe('bitrevorder', 'D', 'mat_8x2',     1, @() bitrevorder(reshape(1:16, 8, 2)));
nk_probe_err('bitrevorder', 'E', 'not_p2',  1, @() bitrevorder(1:6));

nk_probe('nextpow2', 'A', 'scal_15',        1, @() nextpow2(15));
nk_probe('nextpow2', 'A', 'vec_mixed',      1, @() nextpow2([0, 1, 2, 3, 5, 8, 9, -12]));
nk_probe('nextpow2', 'D', 'single_mat',     1, @() nextpow2(F.sng));
nk_probe_err('nextpow2', 'E', 'arg0_err',   1, @() nextpow2());

%% ========================================================================
%% Windows (17 window generators) & enbw
%% ========================================================================
nk_probe('hamming', 'A', 'n1',              1, @() hamming(1));
nk_probe('hamming', 'A', 'n12_def',         1, @() hamming(12));
nk_probe('hamming', 'B', 'periodic_chr',    1, @() hamming(12, 'periodic'));
nk_probe('hamming', 'B', 'symmetric_str',   1, @() hamming(12, "symmetric"));
nk_probe('hamming', 'D', 'n0_empty',        1, @() hamming(0));
nk_probe_err('hamming', 'E', 'neg_len',     1, @() hamming(-3));
nk_probe_err('hamming', 'E', 'bad_flag',    1, @() hamming(8, '__bad__'));

nk_probe('hann', 'A', 'n1',                 1, @() hann(1));
nk_probe('hann', 'A', 'n12_def',            1, @() hann(12));
nk_probe('hann', 'B', 'periodic_chr',       1, @() hann(12, 'periodic'));
nk_probe('hann', 'B', 'symmetric_str',      1, @() hann(12, "symmetric"));
nk_probe('hann', 'B', 'per_single',         1, @() hann(12, 'periodic', 'single'), 1e-6);
nk_probe_err('hann', 'E', 'neg_len',        1, @() hann(-2));

nk_probe('blackman', 'A', 'n12_def',        1, @() blackman(12));
nk_probe('blackman', 'B', 'periodic_chr',   1, @() blackman(12, 'periodic'));
nk_probe('blackman', 'B', 'sym_single',     1, @() blackman(12, "symmetric", "single"), 1e-6);
nk_probe_err('blackman', 'E', 'neg_len',    1, @() blackman(-1));

nk_probe('blackmanharris', 'A', 'n12_def',  1, @() blackmanharris(12));
nk_probe('blackmanharris', 'B', 'per_chr',  1, @() blackmanharris(12, 'periodic'));
nk_probe('blackmanharris', 'B', 'sng_str',  1, @() blackmanharris(12, 'symmetric', "single"), 1e-6);
nk_probe_err('blackmanharris', 'E', 'neg',  1, @() blackmanharris(-1));

nk_probe('flattopwin', 'A', 'n12_def',      1, @() flattopwin(12));
nk_probe('flattopwin', 'B', 'per_chr',      1, @() flattopwin(12, 'periodic'));
nk_probe('flattopwin', 'B', 'sng_str',      1, @() flattopwin(12, "symmetric", "single"), 1e-6);
nk_probe_err('flattopwin', 'E', 'neg_len',  1, @() flattopwin(-2));

nk_probe('nuttallwin', 'A', 'n12_def',      1, @() nuttallwin(12));
nk_probe('nuttallwin', 'B', 'per_chr',      1, @() nuttallwin(12, 'periodic'));
nk_probe('nuttallwin', 'B', 'sym_str',      1, @() nuttallwin(12, "symmetric"));
nk_probe_err('nuttallwin', 'E', 'neg_len',  1, @() nuttallwin(-2));

nk_probe('bartlett', 'A', 'n1',             1, @() bartlett(1));
nk_probe('bartlett', 'A', 'n12_def',        1, @() bartlett(12));
nk_probe('bartlett', 'B', 'single_chr',     1, @() bartlett(12, 'single'), 1e-6);
nk_probe_err('bartlett', 'E', 'neg_len',    1, @() bartlett(-2));

nk_probe('barthannwin', 'A', 'n1',          1, @() barthannwin(1));
nk_probe('barthannwin', 'A', 'n12_def',     1, @() barthannwin(12));
nk_probe('barthannwin', 'B', 'single_str',  1, @() barthannwin(12, "single"), 1e-6);
nk_probe_err('barthannwin', 'E', 'neg_len', 1, @() barthannwin(-2));

nk_probe('bohmanwin', 'A', 'n1',            1, @() bohmanwin(1));
nk_probe('bohmanwin', 'A', 'n12_def',       1, @() bohmanwin(12));
nk_probe('bohmanwin', 'B', 'single_chr',    1, @() bohmanwin(12, 'single'), 1e-6);
nk_probe_err('bohmanwin', 'E', 'neg_len',   1, @() bohmanwin(-2));

nk_probe('parzenwin', 'A', 'n1',            1, @() parzenwin(1));
nk_probe('parzenwin', 'A', 'n12_def',       1, @() parzenwin(12));
nk_probe('parzenwin', 'B', 'single_str',    1, @() parzenwin(12, "single"), 1e-6);
nk_probe_err('parzenwin', 'E', 'neg_len',   1, @() parzenwin(-2));

nk_probe('triang', 'A', 'n1',               1, @() triang(1));
nk_probe('triang', 'A', 'n11_odd',          1, @() triang(11));
nk_probe('triang', 'A', 'n12_even',         1, @() triang(12));
nk_probe('triang', 'B', 'single_chr',       1, @() triang(12, 'single'), 1e-6);
nk_probe_err('triang', 'E', 'neg_len',      1, @() triang(-2));

nk_probe('chebwin', 'A', 'n12_def',         1, @() chebwin(12), 1e-8);
nk_probe('chebwin', 'A', 'n12_r60',         1, @() chebwin(12, 60), 1e-8);
nk_probe('chebwin', 'B', 'single_chr',      1, @() chebwin(12, 60, 'single'), 1e-5);
nk_probe_err('chebwin', 'E', 'neg_len',     1, @() chebwin(-2));

nk_probe('gausswin', 'A', 'n12_def',        1, @() gausswin(12));
nk_probe('gausswin', 'A', 'n12_a35',        1, @() gausswin(12, 3.5));
nk_probe('gausswin', 'D', 'n1',             1, @() gausswin(1));
nk_probe_err('gausswin', 'E', 'neg_len',    1, @() gausswin(-2));

nk_probe('kaiser', 'A', 'n12_def',          1, @() kaiser(12), 1e-8);
nk_probe('kaiser', 'A', 'n12_b45',          1, @() kaiser(12, 4.5), 1e-8);
nk_probe('kaiser', 'D', 'n1',               1, @() kaiser(1, 2.0));
nk_probe_err('kaiser', 'E', 'neg_len',      1, @() kaiser(-2));

nk_probe('rectwin', 'A', 'n1',              1, @() rectwin(1));
nk_probe('rectwin', 'A', 'n12',             1, @() rectwin(12));
nk_probe('rectwin', 'D', 'n0_empty',        1, @() rectwin(0));
nk_probe_err('rectwin', 'E', 'neg_len',     1, @() rectwin(-2));

nk_probe('taylorwin', 'A', 'n12_def',       1, @() taylorwin(12), 1e-8);
nk_probe('taylorwin', 'A', 'n12_nbar5',     1, @() taylorwin(12, 5), 1e-8);
nk_probe('taylorwin', 'A', 'n12_nb5_sll',   1, @() taylorwin(12, 5, -35), 1e-8);
nk_probe_err('taylorwin', 'E', 'pos_sll',   1, @() taylorwin(12, 5, 20));

nk_probe('tukeywin', 'A', 'n12_def',        1, @() tukeywin(12));
nk_probe('tukeywin', 'A', 'n12_r025',       1, @() tukeywin(12, 0.25));
nk_probe('tukeywin', 'A', 'n12_r0_rect',    1, @() tukeywin(12, 0));
nk_probe_err('tukeywin', 'E', 'neg_len',    1, @() tukeywin(-2));

nk_probe('enbw', 'A', 'norm_bins',          1, @() enbw(hamming(16)), 1e-9);
nk_probe('enbw', 'A', 'hz_fs1000',          1, @() enbw(hann(16), 1000), 1e-9);
nk_probe('enbw', 'D', 'row_win',            1, @() enbw(blackman(16).', 500), 1e-9);
nk_probe_err('enbw', 'E', 'neg_fs',         1, @() enbw(hamming(16), -100));

%% ========================================================================
%% Linear Prediction, AR Estimation & Parameter Conversions
%% ========================================================================
nk_probe('aryule', 'A', 'out1_a',           1, @() aryule(sig32, 3), 1e-8);
nk_probe('aryule', 'C', 'out2_a_e',         2, @() aryule(sig32, 3), 1e-8);
nk_probe('aryule', 'C', 'out3_a_e_k',       3, @() aryule(sig32, 3), 1e-8);
nk_probe('aryule', 'D', 'mat_cols',         2, @() aryule([sig32, 0.5 * sig32], 2), 1e-8);
nk_probe_err('aryule', 'E', 'ord_ge_len',   1, @() aryule(sig8, 12));

nk_probe('arburg', 'A', 'out1_a',           1, @() arburg(sig32, 3), 1e-8);
nk_probe('arburg', 'C', 'out3_a_e_k',       3, @() arburg(sig32, 3), 1e-8);
nk_probe('arburg', 'D', 'cplx_in',          2, @() arburg(cplx16, 3), 1e-8);
nk_probe_err('arburg', 'E', 'ord_ge_len',   1, @() arburg(sig8, 12));

nk_probe('arcov', 'A', 'out1_a',            1, @() arcov(sig32, 3), 1e-8);
nk_probe('arcov', 'C', 'out2_a_e',          2, @() arcov(sig32, 3), 1e-8);
nk_probe('arcov', 'D', 'cplx_in',           2, @() arcov(cplx16, 3), 1e-8);
nk_probe_err('arcov', 'E', 'ord_ge_len',    1, @() arcov(sig8, 12));

nk_probe('armcov', 'A', 'out1_a',           1, @() armcov(sig32, 3), 1e-8);
nk_probe('armcov', 'C', 'out2_a_e',         2, @() armcov(sig32, 3), 1e-8);
nk_probe('armcov', 'D', 'cplx_in',          2, @() armcov(cplx16, 3), 1e-8);
nk_probe_err('armcov', 'E', 'ord_ge_len',   1, @() armcov(sig8, 12));

nk_probe('lpc', 'A', 'out1_a',              1, @() lpc(sig32, 3), 1e-8);
nk_probe('lpc', 'C', 'out2_a_g',            2, @() lpc(sig32, 3), 1e-8);
nk_probe('lpc', 'D', 'mat_cols',            2, @() lpc([sig32, 0.5 * sig32], 2), 1e-8);
nk_probe_err('lpc', 'E', 'arg0_err',        1, @() lpc());

nk_probe('levinson', 'A', 'def_1arg',       1, @() levinson(r_ac), 1e-8);
nk_probe('levinson', 'A', 'ord2',           2, @() levinson(r_ac, 2), 1e-8);
nk_probe('levinson', 'C', 'out3_a_e_k',     3, @() levinson(r_ac, 3), 1e-8);
nk_probe('levinson', 'D', 'cplx_herm',      2, @() levinson([4.0; 1.0 + 0.5i; 0.2 - 0.1i], 2), 1e-8);
nk_probe_err('levinson', 'E', 'arg0_err',   1, @() levinson());

nk_probe('rlevinson', 'A', 'out1_R',        1, @() rlevinson(a_lpc, 0.5), 1e-8);
nk_probe('rlevinson', 'C', 'out3_R_U_kr',   3, @() rlevinson(a_lpc, 0.5), 1e-8);
nk_probe('rlevinson', 'C', 'out4_all',      4, @() rlevinson(a_lpc, 0.5), 1e-8);
nk_probe_err('rlevinson', 'E', 'arg1_err',  1, @() rlevinson(a_lpc));

nk_probe('schurrc', 'A', 'out1_k',          1, @() schurrc(r_ac), 1e-8);
nk_probe('schurrc', 'C', 'out2_k_e',        2, @() schurrc(r_ac), 1e-8);
nk_probe('schurrc', 'D', 'mat_cols',        2, @() schurrc([r_ac, 2 * r_ac]), 1e-8);
nk_probe_err('schurrc', 'E', 'arg0_err',    1, @() schurrc());

nk_probe('ac2poly', 'A', 'col_out1',        1, @() ac2poly(r_ac), 1e-8);
nk_probe('ac2poly', 'C', 'out2_a_ef',       2, @() ac2poly(r_ac), 1e-8);
nk_probe('ac2poly', 'D', 'row_in',          2, @() ac2poly(r_ac.'), 1e-8);
nk_probe_err('ac2poly', 'E', 'arg0_err',    1, @() ac2poly());

nk_probe('ac2rc', 'A', 'col_out1',          1, @() ac2rc(r_ac), 1e-8);
nk_probe('ac2rc', 'C', 'out2_k_r0',         2, @() ac2rc(r_ac), 1e-8);
nk_probe('ac2rc', 'D', 'row_in',            2, @() ac2rc(r_ac.'), 1e-8);
nk_probe_err('ac2rc', 'E', 'arg0_err',      1, @() ac2rc());

nk_probe('poly2ac', 'A', 'ord3_ef',         1, @() poly2ac(a_lpc, 0.5), 1e-8);
nk_probe('poly2ac', 'A', 'ord1_vec',        1, @() poly2ac([1.0, -0.5], 2.0), 1e-8);
nk_probe('poly2ac', 'D', 'cplx_poly',       1, @() poly2ac([1.0, -0.3 + 0.2i], 0.5), 1e-8);
nk_probe_err('poly2ac', 'E', 'arg0_err',    1, @() poly2ac());

nk_probe('poly2rc', 'A', 'out1_k',          1, @() poly2rc(a_lpc), 1e-8);
nk_probe('poly2rc', 'C', 'out2_k_r0',       2, @() poly2rc(a_lpc, 0.5), 1e-8);
nk_probe('poly2rc', 'D', 'cplx_poly',       1, @() poly2rc([1.0, -0.3 + 0.2i]), 1e-8);
nk_probe_err('poly2rc', 'E', 'a0_zero',     1, @() poly2rc([0, 1, 0.5]));

nk_probe('poly2lsf', 'A', 'ord3',           1, @() poly2lsf(a_lpc), 1e-8);
nk_probe('poly2lsf', 'A', 'ord2',           1, @() poly2lsf([1.0, -0.5, 0.2]), 1e-8);
nk_probe('poly2lsf', 'D', 'col_poly',       1, @() poly2lsf(a_lpc.'), 1e-8);
nk_probe_err('poly2lsf', 'E', 'unstable',   1, @() poly2lsf([1.0, -2.5, 1.2]));

nk_probe('lsf2poly', 'A', 'odd_ord3',       1, @() lsf2poly(lsf_vec), 1e-8);
nk_probe('lsf2poly', 'A', 'even_ord4',      1, @() lsf2poly([0.3; 1.0; 1.8; 2.6]), 1e-8);
nk_probe('lsf2poly', 'D', 'row_in',         1, @() lsf2poly(lsf_vec.'), 1e-8);
nk_probe_err('lsf2poly', 'E', 'gt_pi_err',  1, @() lsf2poly([0.5; 4.0]));

nk_probe('rc2ac', 'A', 'col_k',             1, @() rc2ac(k_rc, 4.0), 1e-8);
nk_probe('rc2ac', 'D', 'row_k',             1, @() rc2ac(k_rc.', 4.0), 1e-8);
nk_probe('rc2ac', 'D', 'scal_k',            1, @() rc2ac(-0.5, 2.0), 1e-8);
nk_probe_err('rc2ac', 'E', 'arg1_err',      1, @() rc2ac(k_rc));

nk_probe('rc2poly', 'A', 'out1_a',          1, @() rc2poly(k_rc), 1e-8);
nk_probe('rc2poly', 'C', 'out2_a_ef',       2, @() rc2poly(k_rc, 4.0), 1e-8);
nk_probe('rc2poly', 'D', 'row_k',           1, @() rc2poly(k_rc.'), 1e-8);
nk_probe_err('rc2poly', 'E', 'arg0_err',    1, @() rc2poly());

nk_probe('rc2is', 'A', 'col_k',             1, @() rc2is(k_rc), 1e-8);
nk_probe('rc2is', 'D', 'row_k',             1, @() rc2is(k_rc.'), 1e-8);
nk_probe('rc2is', 'D', 'zero_k',            1, @() rc2is(0), 1e-8);
nk_probe_err('rc2is', 'E', 'ge1_err',       1, @() rc2is([1.2; 0.2]));

nk_probe('is2rc', 'A', 'col_is',            1, @() is2rc(is_vec), 1e-8);
nk_probe('is2rc', 'D', 'row_is',            1, @() is2rc(is_vec.'), 1e-8);
nk_probe('is2rc', 'D', 'zero_is',           1, @() is2rc(0), 1e-8);
nk_probe_err('is2rc', 'E', 'arg0_err',      1, @() is2rc());

nk_probe('rc2lar', 'A', 'col_k',            1, @() rc2lar(k_rc), 1e-8);
nk_probe('rc2lar', 'D', 'row_k',            1, @() rc2lar(k_rc.'), 1e-8);
nk_probe('rc2lar', 'D', 'zero_k',           1, @() rc2lar(0), 1e-8);
nk_probe_err('rc2lar', 'E', 'ge1_err',      1, @() rc2lar([1.2; 0.2]));

nk_probe('lar2rc', 'A', 'col_g',            1, @() lar2rc([0.5; -0.8; 0.2]), 1e-8);
nk_probe('lar2rc', 'D', 'row_g',            1, @() lar2rc([0.5, -0.8, 0.2]), 1e-8);
nk_probe('lar2rc', 'D', 'zero_g',           1, @() lar2rc(0), 1e-8);
nk_probe_err('lar2rc', 'E', 'arg0_err',     1, @() lar2rc());

nk_probe('corrmtx', 'A', 'auto_def',        1, @() corrmtx(sig16, 3), 1e-8);
nk_probe('corrmtx', 'B', 'cov_out2',        2, @() corrmtx(sig16, 3, 'covariance'), 1e-8);
nk_probe('corrmtx', 'B', 'mod_chr',         2, @() corrmtx(sig16, 3, 'modified'), 1e-8);
nk_probe('corrmtx', 'B', 'prewin_str',      1, @() corrmtx(sig16, 3, "prewindowed"), 1e-8);
nk_probe('corrmtx', 'B', 'postwin_chr',     1, @() corrmtx(sig16, 3, 'postwindowed'), 1e-8);
nk_probe('corrmtx', 'D', 'cplx_in',         2, @() corrmtx(cplx16, 2, 'modified'), 1e-8);
nk_probe_err('corrmtx', 'E', 'bad_meth',    1, @() corrmtx(sig16, 3, '__bad__'));
