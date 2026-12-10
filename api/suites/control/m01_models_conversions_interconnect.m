% SPDX-License-Identifier: 0BSD
% Clean-room 5-Axis MATLAB R2025b API conformance probes:
% Control 01 — LTI Models, Data Extraction, Conversions, Interconnections & Predicates (21 fns).

% Deterministic continuous & discrete LTI fixtures
A_c = [-2.0, 1.0; 0.0, -3.0];
B_c = [1.0; 1.0];
C_c = [1.0, 0.5];
D_c = 0.0;
try; sys_ss_c = ss(A_c, B_c, C_c, D_c); catch; end

A_d = [0.6, 0.2; 0.0, 0.4];
B_d = [0.5; 1.0];
C_d = [1.0, -0.5];
D_d = 0.1;
try; sys_ss_d = ss(A_d, B_d, C_d, D_d, 0.1); catch; end

try; sys_tf_c  = tf([1.0, 2.0], [1.0, 5.0, 6.0]); catch; end
try; sys_tf_c2 = tf([2.0], [1.0, 4.0]); catch; end
try; sys_tf_d  = tf([0.5, 0.25], [1.0, -0.7, 0.1], 0.1); catch; end

A_mimo = [-1.0, 0.2; 0.0, -2.0];
B_mimo = [1.0, 0.0; 0.5, 1.0];
C_mimo = [1.0, 0.0; 0.0, 1.0];
D_mimo = [0.0, 0.1; 0.0, 0.0];
try; sys_mimo = ss(A_mimo, B_mimo, C_mimo, D_mimo); catch; end

w_grid = [0.2; 1.0; 4.0];

%% ========================================================================
%% tf
%% ========================================================================
nk_probe('tf', 'A', 'siso_ct',          1, @() h_unbox_tf(tf([1.0, 3.0], [1.0, 5.0, 6.0])));
nk_probe('tf', 'A', 'siso_dt',          1, @() h_unbox_tf(tf([0.4, 0.2], [1.0, -0.6], 0.1)));
nk_probe('tf', 'A', 'static_gain',      1, @() h_unbox_tf(tf([2.5, -1.0; 0.5, 3.0])));
nk_probe('tf', 'A', 'from_ss',          1, @() h_unbox_tf(tf(sys_ss_c)));
nk_probe('tf', 'B', 'var_s_op',         1, @() h_unbox_tf(1 / (tf('s') + 2)));
nk_probe('tf', 'B', 'var_z_op',         1, @() h_unbox_tf(1 / (tf('z', 0.2) - 0.5)));
nk_probe('tf', 'B', 'nv_variable_zinv', 1, @() h_unbox_lti_resp(tf([1.0, 0.5], [1.0, -0.4], 0.1, 'Variable', 'z^-1')));
nk_probe('tf', 'D', 'mimo_cell',        1, @() h_unbox_tf(tf({[1, 2], [1]; [3], [1, 0]}, {[1, 3, 2], [1, 1]; [1, 4], [1, 2]})));
nk_probe('tf', 'D', 'improper_tf',      1, @() h_unbox_tf(tf([1.0, 2.0, 1.0], [1.0, 1.0])));
nk_probe_err('tf', 'E', 'zero_den',     1, @() tf([1.0, 2.0], [0.0, 0.0]));
nk_probe_err('tf', 'E', 'neg_ts_bad',   1, @() tf([1.0], [1.0, 1.0], -2.5));
nk_probe_err('tf', 'E', 'too_many_out', 2, @() tf([1.0], [1.0, 1.0]));

%% ========================================================================
%% tfdata
%% ========================================================================
nk_probe('tfdata', 'A', 'cell_siso',    2, @() tfdata(sys_tf_c));
nk_probe('tfdata', 'B', 'vec_flag_v',   2, @() tfdata(sys_tf_c, 'v'));
nk_probe('tfdata', 'C', 'nout3_dt_vec', 3, @() tfdata(sys_tf_d, 'v'));
nk_probe('tfdata', 'D', 'from_mimo_ss', 3, @() tfdata(sys_mimo));
nk_probe_err('tfdata', 'E', 'arg0_err', 1, @() tfdata());
nk_probe_err('tfdata', 'E', 'too_many_out', 6, @() tfdata(sys_tf_c));

%% ========================================================================
%% zpk
%% ========================================================================
nk_probe('zpk', 'A', 'siso_ct',         1, @() h_unbox_lti_resp(zpk([-2.0], [-1.0; -3.0], 2.5)));
nk_probe('zpk', 'A', 'siso_dt',         1, @() h_unbox_lti_resp(zpk([0.2], [0.5; -0.3], 1.5, 0.1)));
nk_probe('zpk', 'A', 'static_gain',     1, @() h_unbox_lti_resp(zpk(4.0)));
nk_probe('zpk', 'A', 'from_tf',         1, @() h_unbox_lti_resp(zpk(sys_tf_c)));
nk_probe('zpk', 'B', 'var_s_op',        1, @() h_unbox_lti_resp((zpk('s') + 1) / ((zpk('s') + 2) * (zpk('s') + 4))));
nk_probe('zpk', 'D', 'cplx_conj_poles', 1, @() h_unbox_lti_resp(zpk([], [-1.0 + 2.0i; -1.0 - 2.0i], 5.0)));
nk_probe('zpk', 'D', 'mimo_cell',       1, @() h_unbox_lti_resp(zpk({[-1], []; [], [0]}, {[-2; -3], [-1]; [-4], [-1; -2]}, [1.0, 0.5; -1.0, 2.0])));
nk_probe_err('zpk', 'E', 'unpaired_cx', 1, @() zpk([], [-1.0 + 2.0i; -1.0 - 2.0i], [1, 2]));
nk_probe_err('zpk', 'E', 'too_many_out', 2, @() zpk([-1], [-2], 1));

%% ========================================================================
%% zpkdata
%% ========================================================================
nk_probe('zpkdata', 'A', 'real_pz_cell', 3, @() zpkdata(zpk([-1.5], [-3.0], 2.0)));
nk_probe('zpkdata', 'B', 'flag_v_vec',   3, @() h_zpkdata_v_sorted(zpk([-1.0; -4.0], [-2.0; -5.0], 3.0)));
nk_probe('zpkdata', 'C', 'nout4_ts',     4, @() h_zpkdata_4_sorted(zpk([0.1], [0.4; 0.7], 1.25, 0.05)));
nk_probe('zpkdata', 'D', 'cplx_sorted',  1, @() h_zpkdata_cplx_box(zpk([-1+1i; -1-1i], [-2+3i; -2-3i], 2.0)));
nk_probe_err('zpkdata', 'E', 'arg0_err', 1, @() zpkdata());

%% ========================================================================
%% ss
%% ========================================================================
nk_probe('ss', 'A', 'ct_abcd',          1, @() h_unbox_ss_exact(ss(A_c, B_c, C_c, D_c)));
nk_probe('ss', 'A', 'dt_abcd_ts',       1, @() h_unbox_ss_exact(ss(A_d, B_d, C_d, D_d, 0.1)));
nk_probe('ss', 'A', 'static_gain',      1, @() h_unbox_lti_resp(ss([2.0, -1.0; 0.5, 3.0])));
nk_probe('ss', 'A', 'from_tf',          1, @() h_unbox_lti_resp(ss(sys_tf_c)));
nk_probe('ss', 'D', 'mimo_2x2',         1, @() h_unbox_lti_resp(sys_mimo));
nk_probe('ss', 'D', 'zero_d_empty',     1, @() h_unbox_lti_resp(ss(A_c, B_c, C_c, [])));
nk_probe_err('ss', 'E', 'nonsquare_a',  1, @() ss([1, 2, 3; 4, 5, 6], [1; 1], [1, 1], 0));
nk_probe_err('ss', 'E', 'dim_mismatch', 1, @() ss(A_c, [1; 2; 3], C_c, D_c));
nk_probe_err('ss', 'E', 'too_many_out', 2, @() ss(A_c, B_c, C_c, D_c));

%% ========================================================================
%% ssdata
%% ========================================================================
nk_probe('ssdata', 'A', 'ct_nout4',     4, @() ssdata(sys_ss_c));
nk_probe('ssdata', 'C', 'dt_nout5_ts',  5, @() ssdata(sys_ss_d));
nk_probe('ssdata', 'D', 'mimo_nout4',   4, @() ssdata(sys_mimo));
nk_probe('ssdata', 'D', 'static_gain',  4, @() ssdata(ss(2.5)));
nk_probe_err('ssdata', 'E', 'arg0_err', 1, @() ssdata());
nk_probe_err('ssdata', 'E', 'non_lti_err', 1, @() ssdata('not_a_sys'));

%% ========================================================================
%% frd
%% ========================================================================
nk_probe('frd', 'A', 'siso_vec',        1, @() h_unbox_frd(frd([1.0-0.2i; 0.5-0.5i; 0.1-0.2i], w_grid)));
nk_probe('frd', 'A', 'siso_dt_ts',      1, @() h_unbox_frd(frd([0.9-0.1i; 0.6-0.3i; 0.2-0.1i], w_grid, 0.1)));
nk_probe('frd', 'A', 'from_lti_sys',    1, @() h_unbox_frd(frd(sys_tf_c, w_grid)));
nk_probe('frd', 'B', 'nv_frequnit_hz',  1, @() h_unbox_frd(frd([1.0; 0.5; 0.25], [1.0; 5.0; 10.0], 'FrequencyUnit', 'Hz')));
nk_probe('frd', 'D', 'mimo_3d_resp',    1, @() h_unbox_frd(frd(freqresp(sys_mimo, w_grid), w_grid)));
nk_probe_err('frd', 'E', 'len_mismatch', 1, @() frd([1.0; 2.0], [0.1; 1.0; 10.0]));
nk_probe_err('frd', 'E', 'too_many_out', 2, @() frd([1.0; 0.5], [1.0; 2.0]));

%% ========================================================================
%% frdata
%% ========================================================================
nk_probe('frdata', 'A', 'nout2_3d',     2, @() frdata(frd(sys_tf_c, w_grid)));
nk_probe('frdata', 'B', 'flag_v_vec',   2, @() frdata(frd(sys_tf_c, w_grid), 'v'));
nk_probe('frdata', 'C', 'nout3_dt_ts',  3, @() frdata(frd(sys_tf_d, [0.2; 1.0; 2.0]), 'v'));
nk_probe('frdata', 'D', 'mimo_nout3',   3, @() frdata(frd(sys_mimo, w_grid)));
nk_probe_err('frdata', 'E', 'non_frd',  2, @() frdata(sys_tf_c));
nk_probe_err('frdata', 'E', 'arg0_err', 1, @() frdata());

%% ========================================================================
%% filt
%% ========================================================================
nk_probe('filt', 'A', 'siso_unspec_ts', 1, @() h_unbox_filt(filt([1.0, 0.5], [1.0, -0.4, 0.1])));
nk_probe('filt', 'A', 'siso_explicit_ts', 1, @() h_unbox_lti_resp(filt([0.8, 0.2], [1.0, -0.5], 0.1)));
nk_probe('filt', 'D', 'mimo_cell_ts',   1, @() h_unbox_lti_resp(filt({[1, 0.2], [0.5]; [0], [1, -0.1]}, {[1, -0.4], [1, -0.2]; [1], [1, -0.6]}, 0.05)));
nk_probe('filt', 'D', 'fir_den1',       1, @() h_unbox_lti_resp(filt([0.25, 0.5, 0.25], 1.0, 0.1)));
nk_probe_err('filt', 'E', 'zero_den',   1, @() filt([1.0, 0.5], [0.0, 0.0], 0.1));
nk_probe_err('filt', 'E', 'too_many_out', 2, @() filt([1.0], [1.0, -0.5], 0.1));

%% ========================================================================
%% c2d
%% ========================================================================
nk_probe('c2d', 'A', 'default_zoh_tf',  1, @() h_unbox_lti_resp(c2d(sys_tf_c, 0.1)));
nk_probe('c2d', 'A', 'default_zoh_ss',  1, @() h_unbox_lti_resp(c2d(sys_ss_c, 0.05)));
nk_probe('c2d', 'B', 'method_zoh',      1, @() h_unbox_lti_resp(c2d(sys_tf_c, 0.1, 'zoh')));
nk_probe('c2d', 'B', 'method_foh',      1, @() h_unbox_lti_resp(c2d(sys_tf_c, 0.1, 'foh')));
nk_probe('c2d', 'B', 'method_tustin',   1, @() h_unbox_lti_resp(c2d(sys_tf_c, 0.1, 'tustin')));
nk_probe('c2d', 'B', 'method_matched',  1, @() h_unbox_lti_resp(c2d(sys_tf_c, 0.1, 'matched')));
nk_probe('c2d', 'D', 'mimo_tustin',     1, @() h_unbox_lti_resp(c2d(sys_mimo, 0.1, 'tustin')));
nk_probe_err('c2d', 'E', 'already_dt',  1, @() c2d(sys_tf_d, 0.2));
nk_probe_err('c2d', 'E', 'bad_ts_neg',  1, @() c2d(sys_tf_c, -0.1));
nk_probe_err('c2d', 'E', 'bad_method',  1, @() c2d(sys_tf_c, 0.1, '__bad_method__'));

%% ========================================================================
%% d2c
%% ========================================================================
nk_probe('d2c', 'A', 'default_zoh_tf',  1, @() h_unbox_lti_resp(d2c(c2d(sys_tf_c, 0.05))));
nk_probe('d2c', 'A', 'default_zoh_ss',  1, @() h_unbox_lti_resp(d2c(sys_ss_d)));
nk_probe('d2c', 'B', 'method_tustin',   1, @() h_unbox_lti_resp(d2c(sys_tf_d, 'tustin')));
nk_probe('d2c', 'B', 'method_matched',  1, @() h_unbox_lti_resp(d2c(tf([0.5], [1.0, -0.6], 0.1), 'matched')));
nk_probe('d2c', 'D', 'mimo_zoh',        1, @() h_unbox_lti_resp(d2c(c2d(sys_mimo, 0.05, 'zoh'), 'zoh')));
nk_probe_err('d2c', 'E', 'already_ct',  1, @() d2c(sys_tf_c));
nk_probe_err('d2c', 'E', 'bad_method',  1, @() d2c(sys_tf_d, '__bad_method__'));

%% ========================================================================
%% ss2ss
%% ========================================================================
T_xform = [2.0, 1.0; 1.0, 1.0];
nk_probe('ss2ss', 'A', 'ct_exact_abcd', 1, @() h_unbox_ss_exact(ss2ss(sys_ss_c, T_xform)));
nk_probe('ss2ss', 'A', 'ct_invariants', 1, @() h_unbox_lti_resp(ss2ss(sys_ss_c, T_xform)));
nk_probe('ss2ss', 'D', 'dt_mimo_xform', 1, @() h_unbox_ss_exact(ss2ss(sys_ss_d, T_xform)));
nk_probe_err('ss2ss', 'E', 'singular_t', 1, @() ss2ss(sys_ss_c, [1.0, 2.0; 2.0, 4.0]));
nk_probe_err('ss2ss', 'E', 'dim_err',   1, @() ss2ss(sys_ss_c, eye(3)));

%% ========================================================================
%% minreal
%% ========================================================================
sys_nonmin_tf = tf([1.0, 3.0, 2.0], [1.0, 6.0, 11.0, 6.0]); % cancels (s+1)(s+2) -> 1/(s+3)
A_nm = [-1.0, 0.0; 0.0, -2.0];
B_nm = [1.0; 0.0]; % second state uncontrollable
C_nm = [1.0, 5.0];
sys_nonmin_ss = ss(A_nm, B_nm, C_nm, 0.0);
nk_probe('minreal', 'A', 'tf_cancel',   1, @() h_unbox_tf(minreal(sys_nonmin_tf)), 1e-9);
nk_probe('minreal', 'A', 'ss_unobs_unctrb', 1, @() h_unbox_lti_resp(minreal(sys_nonmin_ss)), 1e-9);
nk_probe('minreal', 'B', 'custom_tol',  1, @() h_unbox_tf(minreal(tf([1.0, 1.00001], [1.0, 3.0, 2.0]), 1e-3)), 1e-6);
nk_probe('minreal', 'D', 'already_min', 1, @() h_unbox_lti_resp(minreal(sys_ss_c)));
nk_probe_err('minreal', 'E', 'arg0_err', 1, @() minreal());

%% ========================================================================
%% series
%% ========================================================================
nk_probe('series', 'A', 'siso_tf',      1, @() h_unbox_tf(series(sys_tf_c, sys_tf_c2)));
nk_probe('series', 'A', 'siso_ss',      1, @() h_unbox_lti_resp(series(sys_ss_c, ss(sys_tf_c2))));
nk_probe('series', 'A', 'subchan_idx',  1, @() h_unbox_lti_resp(series(sys_mimo, sys_mimo, [2], [1])));
nk_probe('series', 'D', 'mimo_full',    1, @() h_unbox_lti_resp(series(sys_mimo, sys_mimo)));
nk_probe_err('series', 'E', 'ts_mismatch', 1, @() series(sys_tf_c, sys_tf_d));
nk_probe_err('series', 'E', 'io_mismatch', 1, @() series(sys_mimo, ss(-eye(3), ones(3, 3), eye(3), zeros(3, 3))));

%% ========================================================================
%% parallel
%% ========================================================================
nk_probe('parallel', 'A', 'siso_tf',    1, @() h_unbox_tf(parallel(sys_tf_c, sys_tf_c2)));
nk_probe('parallel', 'A', 'siso_ss',    1, @() h_unbox_lti_resp(parallel(sys_ss_c, ss(sys_tf_c2))));
nk_probe('parallel', 'A', 'subchan_6arg', 1, @() h_unbox_lti_resp(parallel(sys_mimo, sys_mimo, 1, 1, 2, 2)));
nk_probe('parallel', 'D', 'mimo_full',  1, @() h_unbox_lti_resp(parallel(sys_mimo, sys_mimo)));
nk_probe_err('parallel', 'E', 'ts_mismatch', 1, @() parallel(sys_tf_c, sys_tf_d));
nk_probe_err('parallel', 'E', 'io_mismatch', 1, @() parallel(sys_mimo, ss(-eye(3), ones(3, 3), eye(3), zeros(3, 3))));

%% ========================================================================
%% feedback
%% ========================================================================
nk_probe('feedback', 'A', 'neg_default_tf', 1, @() h_unbox_tf(feedback(sys_tf_c, 1.0)));
nk_probe('feedback', 'A', 'two_lti_ss',     1, @() h_unbox_lti_resp(feedback(sys_ss_c, sys_tf_c2)));
nk_probe('feedback', 'B', 'pos_sign_plus1', 1, @() h_unbox_tf(feedback(sys_tf_c, 0.5, +1)));
nk_probe('feedback', 'A', 'subchan_5arg',   1, @() h_unbox_lti_resp(feedback(sys_mimo, tf(0.5, [1, 2]), [1], [2], -1)));
nk_probe('feedback', 'D', 'mimo_unity',     1, @() h_unbox_lti_resp(feedback(sys_mimo, eye(2))));
nk_probe_err('feedback', 'E', 'ts_mismatch', 1, @() feedback(sys_tf_c, sys_tf_d));
nk_probe_err('feedback', 'E', 'alg_loop_singular', 1, @() feedback(tf(1), tf(-1), -1));

%% ========================================================================
%% isct, isdt, isproper, isstable, order
%% ========================================================================
nk_probe('isct', 'A', 'ct_true',        1, @() isct(sys_tf_c));
nk_probe('isct', 'A', 'dt_false',       1, @() isct(sys_tf_d));
nk_probe('isct', 'D', 'frd_ct',         1, @() isct(frd(sys_tf_c, w_grid)));
nk_probe_err('isct', 'E', 'arg0_err',   1, @() isct());
nk_probe_err('isct', 'E', 'too_many_out', 2, @() isct(sys_tf_c));

nk_probe('isdt', 'A', 'dt_true',        1, @() isdt(sys_tf_d));
nk_probe('isdt', 'A', 'ct_false',       1, @() isdt(sys_ss_c));
nk_probe('isdt', 'D', 'filt_unspec_ts', 1, @() isdt(filt([1, 0.5], [1, -0.3])));
nk_probe_err('isdt', 'E', 'arg0_err',   1, @() isdt());
nk_probe_err('isdt', 'E', 'too_many_out', 2, @() isdt(sys_tf_d));

nk_probe('isproper', 'A', 'proper_tf',   1, @() isproper(sys_tf_c));
nk_probe('isproper', 'A', 'improper_tf', 1, @() isproper(tf([1.0, 2.0, 3.0], [1.0, 1.0])));
nk_probe('isproper', 'D', 'ss_proper',   1, @() isproper(sys_mimo));
nk_probe_err('isproper', 'E', 'arg0_err', 1, @() isproper());

nk_probe('isstable', 'A', 'ct_stable',   1, @() isstable(sys_tf_c));
nk_probe('isstable', 'A', 'ct_unstable', 1, @() isstable(tf([1.0], [1.0, -2.0])));
nk_probe('isstable', 'A', 'ct_marginal', 1, @() isstable(tf([1.0], [1.0, 0.0, 1.0])));
nk_probe('isstable', 'D', 'dt_stable',   1, @() isstable(sys_ss_d));
nk_probe('isstable', 'D', 'dt_unstable', 1, @() isstable(tf([1.0], [1.0, -1.2], 0.1)));
nk_probe_err('isstable', 'E', 'frd_err', 1, @() isstable(frd(sys_tf_c, w_grid)));
nk_probe_err('isstable', 'E', 'arg0_err', 1, @() isstable());

nk_probe('order', 'A', 'tf_ord2',       1, @() order(sys_tf_c));
nk_probe('order', 'A', 'ss_ord2',       1, @() order(sys_ss_c));
nk_probe('order', 'D', 'static_ord0',   1, @() order(tf(5.0)));
nk_probe('order', 'D', 'mimo_ss_ord',   1, @() order(sys_mimo));
nk_probe_err('order', 'E', 'arg0_err',  1, @() order());
nk_probe_err('order', 'E', 'too_many_out', 2, @() order(sys_tf_c));

%% ========================================================================
%% Local Canonical Unboxing Helpers
%% ========================================================================
function out = h_unbox_tf(sys)
    [numC, denC] = tfdata(sys);
    ts = sys.Ts;
    for k = 1:numel(denC)
        d = denC{k};
        n = numC{k};
        idx = find(abs(d) > 1e-14, 1, 'first');
        if ~isempty(idx)
            n = n / d(idx);
            d = d / d(idx);
        end
        numC{k} = n;
        denC{k} = d;
    end
    if isscalar(numC)
        out = {class(sys), size(sys), double(ts), numC{1}, denC{1}};
    else
        out = {class(sys), size(sys), double(ts), numC, denC};
    end
end

function out = h_unbox_filt(sys)
    [num, den] = tfdata(sys, 'v');
    ts = sys.Ts;
    out = {class(sys), size(sys), double(ts), isdt(sys), numel(num), numel(den)};
end

function out = h_unbox_ss_exact(sys)
    [a, b, c, d] = ssdata(sys);
    ts = sys.Ts;
    out = {class(sys), size(sys), double(ts), a, b, c, d};
end

function out = h_unbox_frd(sys)
    [resp, freq] = frdata(sys);
    ts = sys.Ts;
    out = {class(sys), size(sys), double(ts), reshape(resp, 1, []), freq(:)};
end

function out = h_unbox_lti_resp(sys)
    H = freqresp(sys, [0.2, 1.0, 4.0]);
    out = {size(sys), double(sys.Ts), isct(sys), order(sys), reshape(H, 1, [])};
end

function p_sorted = h_sort_cplx(p)
    p = p(:);
    if isempty(p)
        p_sorted = p;
        return;
    end
    keys = [round(real(p), 9), round(imag(p), 9)];
    [~, idx] = sortrows(keys);
    p_sorted = p(idx);
end

function [z, p, k] = h_zpkdata_v_sorted(sys)
    [z, p, k] = zpkdata(sys, 'v');
    z = h_sort_cplx(z);
    p = h_sort_cplx(p);
end

function [z, p, k, ts] = h_zpkdata_4_sorted(sys)
    [z, p, k, ts] = zpkdata(sys, 'v');
    z = h_sort_cplx(z);
    p = h_sort_cplx(p);
end

function out = h_zpkdata_cplx_box(sys)
    [z, p, k, ts] = zpkdata(sys, 'v');
    out = {h_sort_cplx(z), h_sort_cplx(p), k, double(ts)};
end
