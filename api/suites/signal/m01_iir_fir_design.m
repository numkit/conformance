% SPDX-License-Identifier: 0BSD
% Clean-room 5-Axis MATLAB R2025b API conformance probes:
% Signal 01 — Digital & Analog IIR/FIR Filter Design, Order Selection, Prototypes & Frequency Transformations.

F = nk_api_fixtures();

% Deterministic analog prototype and TF/ZPK/SS fixtures for transformations
try; [ba, aa]     = butter(2, 10, 's'); catch; end
try; [za, pa, ka] = buttap(2);          catch; end
try; [ba1, aa1]   = butter(2, 1, 's');  catch; end

%% ========================================================================
%% butter
%% ========================================================================
nk_probe('butter', 'A', 'lp_tf',          2, @() butter(4, 0.3), 1e-8);
nk_probe('butter', 'A', 'bp_tf',          2, @() butter(3, [0.2, 0.5]), 1e-8);
nk_probe('butter', 'B', 'high_chr',       2, @() butter(4, 0.4, 'high'), 1e-8);
nk_probe('butter', 'B', 'stop_str',       2, @() butter(2, [0.25, 0.6], "stop"), 1e-8);
nk_probe('butter', 'B', 'analog_s',       2, @() butter(3, 100, 's'), 1e-8);
nk_probe('butter', 'B', 'analog_high_s',  2, @() butter(2, 50, 'high', 's'), 1e-8);
nk_probe('butter', 'C', 'zpk_out3',       3, @() butter(3, 0.35), 1e-8);
nk_probe('butter', 'C', 'abcd_out4',      4, @() butter(3, 0.35), 1e-8);
nk_probe_err('butter', 'E', 'wn_ge1',     2, @() butter(4, 1.2));
nk_probe_err('butter', 'E', 'wn_le0',     2, @() butter(4, 0));
nk_probe_err('butter', 'E', 'bad_ord',    2, @() butter(0, 0.3));
nk_probe_err('butter', 'E', 'bad_flag',   2, @() butter(3, 0.3, '__bad__'));

%% ========================================================================
%% buttord
%% ========================================================================
nk_probe('buttord', 'A', 'lp_out1',       1, @() buttord(0.2, 0.4, 3, 40), 1e-8);
nk_probe('buttord', 'A', 'bp_out2',       2, @() buttord([0.2, 0.5], [0.1, 0.6], 3, 35), 1e-8);
nk_probe('buttord', 'B', 'analog_s_chr',  2, @() buttord(100, 250, 3, 30, 's'), 1e-8);
nk_probe('buttord', 'B', 'analog_s_str',  2, @() buttord(250, 100, 3, 30, "s"), 1e-8);
nk_probe('buttord', 'C', 'hp_out2',       2, @() buttord(0.35, 0.15, 2, 30), 1e-8);
nk_probe_err('buttord', 'E', 'wn_ge1',    2, @() buttord(0.5, 1.1, 3, 40));

%% ========================================================================
%% buttap
%% ========================================================================
nk_probe('buttap', 'A', 'ord1_out3',      3, @() buttap(1), 1e-8);
nk_probe('buttap', 'A', 'ord4_out3',      3, @() buttap(4), 1e-8);
nk_probe('buttap', 'C', 'ord3_out2',      2, @() buttap(3), 1e-8);
nk_probe_err('buttap', 'E', 'ord0_err',   3, @() buttap(0));

%% ========================================================================
%% cheby1
%% ========================================================================
nk_probe('cheby1', 'A', 'lp_tf',          2, @() cheby1(4, 1.0, 0.3), 1e-8);
nk_probe('cheby1', 'A', 'bp_tf',          2, @() cheby1(2, 0.5, [0.2, 0.6]), 1e-8);
nk_probe('cheby1', 'B', 'high_chr',       2, @() cheby1(3, 1.5, 0.45, 'high'), 1e-8);
nk_probe('cheby1', 'B', 'stop_str',       2, @() cheby1(2, 1.0, [0.25, 0.55], "stop"), 1e-8);
nk_probe('cheby1', 'B', 'analog_s',       2, @() cheby1(3, 1.0, 100, 's'), 1e-8);
nk_probe('cheby1', 'C', 'zpk_out3',       3, @() cheby1(3, 1.0, 0.3), 1e-8);
nk_probe('cheby1', 'C', 'abcd_out4',      4, @() cheby1(2, 1.0, 0.3), 1e-8);
nk_probe_err('cheby1', 'E', 'neg_rp',     2, @() cheby1(3, -1, 0.3));
nk_probe_err('cheby1', 'E', 'wn_ge1',     2, @() cheby1(3, 1.0, 1.0));

%% ========================================================================
%% cheb1ord
%% ========================================================================
nk_probe('cheb1ord', 'A', 'lp_out1',      1, @() cheb1ord(0.2, 0.35, 1, 35), 1e-8);
nk_probe('cheb1ord', 'A', 'bp_out2',      2, @() cheb1ord([0.2, 0.5], [0.1, 0.6], 1, 30), 1e-8);
nk_probe('cheb1ord', 'B', 'analog_s',     2, @() cheb1ord(100, 200, 1, 30, 's'), 1e-8);
nk_probe('cheb1ord', 'C', 'hp_out2',      2, @() cheb1ord(0.4, 0.2, 1, 35), 1e-8);
nk_probe_err('cheb1ord', 'E', 'wn_ge1',   2, @() cheb1ord(0.3, 1.2, 1, 30));

%% ========================================================================
%% cheb1ap
%% ========================================================================
nk_probe('cheb1ap', 'A', 'ord2_rp1',      3, @() cheb1ap(2, 1.0), 1e-8);
nk_probe('cheb1ap', 'A', 'ord4_rp05',     3, @() cheb1ap(4, 0.5), 1e-8);
nk_probe('cheb1ap', 'C', 'ord3_out2',     2, @() cheb1ap(3, 1.0), 1e-8);
nk_probe_err('cheb1ap', 'E', 'ord0_err',  3, @() cheb1ap(0, 1.0));

%% ========================================================================
%% cheby2
%% ========================================================================
nk_probe('cheby2', 'A', 'lp_tf',          2, @() cheby2(4, 40, 0.35), 1e-8);
nk_probe('cheby2', 'A', 'bp_tf',          2, @() cheby2(2, 35, [0.2, 0.6]), 1e-8);
nk_probe('cheby2', 'B', 'high_chr',       2, @() cheby2(3, 40, 0.4, 'high'), 1e-8);
nk_probe('cheby2', 'B', 'stop_str',       2, @() cheby2(2, 30, [0.25, 0.55], "stop"), 1e-8);
nk_probe('cheby2', 'B', 'analog_s',       2, @() cheby2(3, 40, 100, 's'), 1e-8);
nk_probe('cheby2', 'C', 'zpk_out3',       3, @() cheby2(3, 40, 0.35), 1e-8);
nk_probe_err('cheby2', 'E', 'wn_le0',     2, @() cheby2(3, 40, -0.2));

%% ========================================================================
%% cheb2ord
%% ========================================================================
nk_probe('cheb2ord', 'A', 'lp_out1',      1, @() cheb2ord(0.2, 0.35, 1, 35), 1e-8);
nk_probe('cheb2ord', 'A', 'bp_out2',      2, @() cheb2ord([0.2, 0.5], [0.1, 0.6], 1, 30), 1e-8);
nk_probe('cheb2ord', 'B', 'analog_s',     2, @() cheb2ord(100, 200, 1, 35, 's'), 1e-8);
nk_probe('cheb2ord', 'C', 'hp_out2',      2, @() cheb2ord(0.4, 0.2, 1, 35), 1e-8);
nk_probe_err('cheb2ord', 'E', 'wn_ge1',   2, @() cheb2ord(0.3, 1.5, 1, 35));

%% ========================================================================
%% cheb2ap
%% ========================================================================
nk_probe('cheb2ap', 'A', 'ord2_rs30',     3, @() cheb2ap(2, 30), 1e-8);
nk_probe('cheb2ap', 'A', 'ord4_rs40',     3, @() cheb2ap(4, 40), 1e-8);
nk_probe('cheb2ap', 'C', 'ord3_out2',     2, @() cheb2ap(3, 35), 1e-8);
nk_probe_err('cheb2ap', 'E', 'ord0_err',  3, @() cheb2ap(0, 30));

%% ========================================================================
%% ellip
%% ========================================================================
nk_probe('ellip', 'A', 'lp_tf',           2, @() ellip(4, 1.0, 40, 0.3), 1e-8);
nk_probe('ellip', 'A', 'bp_tf',           2, @() ellip(2, 0.5, 35, [0.2, 0.6]), 1e-8);
nk_probe('ellip', 'B', 'high_chr',        2, @() ellip(3, 1.0, 40, 0.45, 'high'), 1e-8);
nk_probe('ellip', 'B', 'stop_str',        2, @() ellip(2, 1.0, 35, [0.25, 0.55], "stop"), 1e-8);
nk_probe('ellip', 'B', 'analog_s',        2, @() ellip(3, 1.0, 40, 100, 's'), 1e-8);
nk_probe('ellip', 'C', 'zpk_out3',        3, @() ellip(3, 1.0, 40, 0.3), 1e-8);
nk_probe_err('ellip', 'E', 'rp_gt_rs',    2, @() ellip(3, 45, 20, 0.3));
nk_probe_err('ellip', 'E', 'wn_ge1',      2, @() ellip(3, 1.0, 40, 1.1));

%% ========================================================================
%% ellipord
%% ========================================================================
nk_probe('ellipord', 'A', 'lp_out1',      1, @() ellipord(0.2, 0.35, 1, 40), 1e-8);
nk_probe('ellipord', 'A', 'bp_out2',      2, @() ellipord([0.2, 0.5], [0.1, 0.6], 1, 35), 1e-8);
nk_probe('ellipord', 'B', 'analog_s',     2, @() ellipord(100, 200, 1, 40, 's'), 1e-8);
nk_probe('ellipord', 'C', 'hp_out2',      2, @() ellipord(0.4, 0.2, 1, 40), 1e-8);
nk_probe_err('ellipord', 'E', 'wn_ge1',   2, @() ellipord(0.3, 1.2, 1, 40));

%% ========================================================================
%% ellipap
%% ========================================================================
nk_probe('ellipap', 'A', 'ord2_out3',     3, @() ellipap(2, 1.0, 40), 1e-8);
nk_probe('ellipap', 'A', 'ord4_out3',     3, @() ellipap(4, 0.5, 35), 1e-8);
nk_probe('ellipap', 'C', 'ord3_out2',     2, @() ellipap(3, 1.0, 40), 1e-8);
nk_probe_err('ellipap', 'E', 'rp_gt_rs',  3, @() ellipap(3, 40, 10));

%% ========================================================================
%% besself
%% ========================================================================
nk_probe('besself', 'A', 'lp_tf',         2, @() besself(3, 100), 1e-8);
nk_probe('besself', 'A', 'bp_tf',         2, @() besself(2, [50, 150]), 1e-8);
nk_probe('besself', 'B', 'high_chr',      2, @() besself(3, 100, 'high'), 1e-8);
nk_probe('besself', 'B', 'stop_str',      2, @() besself(2, [50, 150], "stop"), 1e-8);
nk_probe('besself', 'C', 'zpk_out3',      3, @() besself(3, 100), 1e-8);
nk_probe_err('besself', 'E', 'neg_wo',    2, @() besself(3, -10));

%% ========================================================================
%% besselap
%% ========================================================================
nk_probe('besselap', 'A', 'ord1_out3',    3, @() besselap(1), 1e-8);
nk_probe('besselap', 'A', 'ord4_out3',    3, @() besselap(4), 1e-8);
nk_probe('besselap', 'C', 'ord3_out2',    2, @() besselap(3), 1e-8);
nk_probe_err('besselap', 'E', 'ord0_err', 3, @() besselap(0));

%% ========================================================================
%% fir1
%% ========================================================================
nk_probe('fir1', 'A', 'lp_default',       1, @() fir1(16, 0.35));
nk_probe('fir1', 'A', 'bp_default',       1, @() fir1(20, [0.2, 0.55]));
nk_probe('fir1', 'B', 'high_chr',         1, @() fir1(16, 0.4, 'high'));
nk_probe('fir1', 'B', 'stop_str',         1, @() fir1(20, [0.25, 0.6], "stop"));
nk_probe('fir1', 'B', 'custom_hann',      1, @() fir1(16, 0.35, hann(17)));
nk_probe('fir1', 'B', 'noscale_chr',      1, @() fir1(16, 0.35, 'low', hamming(17), 'noscale'));
nk_probe('fir1', 'B', 'multiband_dc0',    1, @() fir1(24, [0.2, 0.45, 0.7], 'DC-0'));
nk_probe('fir1', 'B', 'multiband_dc1',    1, @() fir1(24, [0.2, 0.45, 0.7], 'DC-1'));
nk_probe_err('fir1', 'E', 'wn_ge1',       1, @() fir1(16, 1.5));
nk_probe_err('fir1', 'E', 'bad_win_len',  1, @() fir1(16, 0.35, hamming(10)));
nk_probe_err('fir1', 'E', 'bad_ord',      1, @() fir1(0, 0.35));

%% ========================================================================
%% fir2
%% ========================================================================
nk_probe('fir2', 'A', 'lp_basic',         1, @() fir2(16, [0, 0.4, 0.5, 1], [1, 1, 0, 0]), 1e-8);
nk_probe('fir2', 'A', 'custom_win',       1, @() fir2(16, [0, 0.3, 0.6, 1], [1, 0.5, 0.2, 0], hann(17)), 1e-8);
nk_probe('fir2', 'B', 'npt_lap_win',      1, @() fir2(16, [0, 0.4, 0.5, 1], [1, 1, 0, 0], 64, 4, hamming(17)), 1e-8);
nk_probe('fir2', 'D', 'odd_order',        1, @() fir2(15, [0, 0.4, 0.6, 1], [1, 1, 0, 0]), 1e-8);
nk_probe_err('fir2', 'E', 'bad_f_end',    1, @() fir2(16, [0, 0.4, 0.8], [1, 1, 0]));
nk_probe_err('fir2', 'E', 'len_mismatch', 1, @() fir2(16, [0, 0.5, 1], [1, 0]));

%% ========================================================================
%% firls
%% ========================================================================
nk_probe('firls', 'A', 'lp_basic',        1, @() firls(16, [0, 0.3, 0.5, 1], [1, 1, 0, 0]), 1e-8);
nk_probe('firls', 'A', 'lp_weighted',     1, @() firls(16, [0, 0.3, 0.5, 1], [1, 1, 0, 0], [1, 5]), 1e-8);
nk_probe('firls', 'B', 'hilbert_chr',     1, @() firls(16, [0.1, 0.9], [1, 1], 'hilbert'), 1e-8);
nk_probe('firls', 'B', 'diff_str',        1, @() firls(15, [0, 0.8], [0, 0.8 * pi], "differentiator"), 1e-8);
nk_probe_err('firls', 'E', 'odd_f_len',   1, @() firls(16, [0, 0.5, 1], [1, 0, 0]));

%% ========================================================================
%% firpm
%% ========================================================================
nk_probe('firpm', 'A', 'lp_basic',        1, @() firpm(16, [0, 0.3, 0.5, 1], [1, 1, 0, 0]), 1e-6);
nk_probe('firpm', 'A', 'lp_weighted',     1, @() firpm(16, [0, 0.3, 0.5, 1], [1, 1, 0, 0], [1, 10]), 1e-6);
nk_probe('firpm', 'B', 'hilbert_chr',     1, @() firpm(16, [0.1, 0.9], [1, 1], 'hilbert'), 1e-6);
nk_probe('firpm', 'B', 'diff_str',        1, @() firpm(15, [0.05, 0.85], [0.05, 0.85], "differentiator"), 1e-6);
nk_probe('firpm', 'C', 'out2_b_err',      2, @() firpm(16, [0, 0.3, 0.5, 1], [1, 1, 0, 0]), 1e-6);
nk_probe_err('firpm', 'E', 'bad_f_bound', 1, @() firpm(16, [0, 0.4, 0.6, 1.5], [1, 1, 0, 0]));

%% ========================================================================
%% firpmord
%% ========================================================================
nk_probe('firpmord', 'A', 'norm_out1',    1, @() firpmord([0.3, 0.5], [1, 0], [0.05, 0.01]), 1e-7);
nk_probe('firpmord', 'A', 'fs_out4',      4, @() firpmord([150, 250], [1, 0], [0.05, 0.01], 1000), 1e-7);
nk_probe('firpmord', 'B', 'cell_chr',     1, @() firpmord([150, 250], [1, 0], [0.05, 0.01], 1000, 'cell'), 1e-7);
nk_probe('firpmord', 'C', 'norm_out4',    4, @() firpmord([0.2, 0.35], [1, 0], [0.02, 0.01]), 1e-7);
nk_probe_err('firpmord', 'E', 'gt_nyq',   1, @() firpmord([300, 600], [1, 0], [0.05, 0.01], 1000));

%% ========================================================================
%% kaiserord
%% ========================================================================
nk_probe('kaiserord', 'A', 'norm_out1',   1, @() kaiserord([0.3, 0.5], [1, 0], [0.05, 0.01]), 1e-7);
nk_probe('kaiserord', 'A', 'fs_out4',     4, @() kaiserord([150, 250], [1, 0], [0.05, 0.01], 1000), 1e-7);
nk_probe('kaiserord', 'B', 'cell_chr',    1, @() kaiserord([150, 250], [1, 0], [0.05, 0.01], 1000, 'cell'), 1e-7);
nk_probe('kaiserord', 'C', 'hp_out4',     4, @() kaiserord([0.2, 0.4], [0, 1], [0.01, 0.05]), 1e-7);
nk_probe_err('kaiserord', 'E', 'gt_nyq',  1, @() kaiserord([300, 600], [1, 0], [0.05, 0.01], 1000));

%% ========================================================================
%% intfilt
%% ========================================================================
nk_probe('intfilt', 'A', 'nyq_half',      1, @() intfilt(4, 2, 0.5), 1e-8);
nk_probe('intfilt', 'A', 'nyq_wide',      1, @() intfilt(3, 4, 0.8), 1e-8);
nk_probe('intfilt', 'B', 'lagrange_chr',  1, @() intfilt(4, 3, 'Lagrange'), 1e-8);
nk_probe_err('intfilt', 'E', 'alpha_ge1', 1, @() intfilt(4, 2, 1.2));

%% ========================================================================
%% sgolay
%% ========================================================================
nk_probe('sgolay', 'A', 'ord2_len7',      1, @() sgolay(2, 7), 1e-8);
nk_probe('sgolay', 'A', 'weighted',       1, @() sgolay(2, 7, [1, 2, 3, 4, 3, 2, 1]), 1e-8);
nk_probe('sgolay', 'C', 'out2_b_g',       2, @() sgolay(3, 9), 1e-8);
nk_probe_err('sgolay', 'E', 'even_len',   1, @() sgolay(2, 6));
nk_probe_err('sgolay', 'E', 'ord_ge_len', 1, @() sgolay(7, 7));

%% ========================================================================
%% bilinear
%% ========================================================================
nk_probe('bilinear', 'A', 'tf_basic',     2, @() bilinear(ba, aa, 100), 1e-8);
nk_probe('bilinear', 'A', 'tf_prewarp',   2, @() bilinear(ba, aa, 100, 2.0), 1e-8);
nk_probe('bilinear', 'C', 'zpk_out3',     3, @() bilinear(za, pa, ka, 10), 1e-8);
nk_probe('bilinear', 'C', 'ss_out4',      4, @() h_bilinear_ss4(), 1e-8);
nk_probe_err('bilinear', 'E', 'arg2_err', 2, @() bilinear(ba, aa));

%% ========================================================================
%% impinvar
%% ========================================================================
nk_probe('impinvar', 'A', 'tf_def_fs',    2, @() impinvar(ba, aa), 1e-8);
nk_probe('impinvar', 'A', 'tf_fs100',     2, @() impinvar(ba, aa, 100), 1e-8);
nk_probe('impinvar', 'A', 'tf_tol',       2, @() impinvar(ba, aa, 100, 1e-4), 1e-8);
nk_probe_err('impinvar', 'E', 'arg1_err', 2, @() impinvar(ba));

%% ========================================================================
%% lp2lp
%% ========================================================================
nk_probe('lp2lp', 'A', 'tf_out2',         2, @() lp2lp(ba1, aa1, 50), 1e-8);
nk_probe('lp2lp', 'C', 'ss_out4',         4, @() h_lp2x_ss4(@lp2lp, 50), 1e-8);
nk_probe('lp2lp', 'D', 'ord1_tf',         2, @() lp2lp(1, [1, 1], 25), 1e-8);
nk_probe_err('lp2lp', 'E', 'arg2_err',    2, @() lp2lp(ba1, aa1));

%% ========================================================================
%% lp2hp
%% ========================================================================
nk_probe('lp2hp', 'A', 'tf_out2',         2, @() lp2hp(ba1, aa1, 50), 1e-8);
nk_probe('lp2hp', 'C', 'ss_out4',         4, @() h_lp2x_ss4(@lp2hp, 50), 1e-8);
nk_probe('lp2hp', 'D', 'ord1_tf',         2, @() lp2hp(1, [1, 1], 25), 1e-8);
nk_probe_err('lp2hp', 'E', 'arg2_err',    2, @() lp2hp(ba1, aa1));

%% ========================================================================
%% lp2bp
%% ========================================================================
nk_probe('lp2bp', 'A', 'tf_out2',         2, @() lp2bp(ba1, aa1, 100, 30), 1e-8);
nk_probe('lp2bp', 'C', 'ss_out4',         4, @() h_lp2x_ss4(@lp2bp, 100, 30), 1e-8);
nk_probe('lp2bp', 'D', 'ord1_tf',         2, @() lp2bp(1, [1, 1], 50, 20), 1e-8);
nk_probe_err('lp2bp', 'E', 'arg3_err',    2, @() lp2bp(ba1, aa1, 100));

%% ========================================================================
%% lp2bs
%% ========================================================================
nk_probe('lp2bs', 'A', 'tf_out2',         2, @() lp2bs(ba1, aa1, 100, 30), 1e-8);
nk_probe('lp2bs', 'C', 'ss_out4',         4, @() h_lp2x_ss4(@lp2bs, 100, 30), 1e-8);
nk_probe('lp2bs', 'D', 'ord1_tf',         2, @() lp2bs(1, [1, 1], 50, 20), 1e-8);
nk_probe_err('lp2bs', 'E', 'arg3_err',    2, @() lp2bs(ba1, aa1, 100));

function [Ad, Bd, Cd, Dd] = h_bilinear_ss4()
    [Aa, Ba, Ca, Da] = butter(2, 10, 's');
    [Ad, Bd, Cd, Dd] = bilinear(Aa, Ba, Ca, Da, 100);
end

function [At, Bt, Ct, Dt] = h_lp2x_ss4(xfn, varargin)
    [Aa1, Ba1, Ca1, Da1] = butter(2, 1, 's');
    [At, Bt, Ct, Dt] = xfn(Aa1, Ba1, Ca1, Da1, varargin{:});
end
