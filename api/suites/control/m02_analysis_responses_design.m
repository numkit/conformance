% SPDX-License-Identifier: 0BSD
% Clean-room 5-Axis MATLAB R2025b API conformance probes:
% Control 02 — Stability, Frequency/Time Responses, State-Space Design & Matrix Equations (31 fns).

% Deterministic fixtures (NEVER call plot-capable functions with nout == 0!)
A_c = [-1.0,  1.0; -2.0, -3.0];
B_c = [0.0; 1.0];
C_c = [2.0, 1.0];
D_c = 0.0;
sys_ss_c = ss(A_c, B_c, C_c, D_c);

A_real = [-1.0, 0.5; 0.0, -4.0];
B_real = [1.0; 1.0];
C_real = [1.0, 2.0];
D_real = 0.0;
sys_ss_real = ss(A_real, B_real, C_real, D_real);

A_d = [0.7, 0.1; -0.2, 0.5];
B_d = [0.2; 0.8];
C_d = [1.0, 0.5];
D_d = 0.0;
sys_ss_d = ss(A_d, B_d, C_d, D_d, 0.1);

sys_tf_mp   = tf([1.0, 3.0], [1.0, 4.0, 3.0]);           % minimum-phase real poles -1, -3, zero -3? wait: use non-canceling!
sys_tf_siso = tf([2.0, 6.0], [1.0, 5.0, 6.0]);           % 2(s+3)/((s+2)(s+3))? Use 2(s+4)/((s+1)(s+3)):
sys_tf_clean = tf([2.0, 8.0], [1.0, 4.0, 3.0]);          % zero -4, poles -1, -3
sys_tf_osc   = tf([4.0], [1.0, 2.0, 4.0]);               % wn=2, zeta=0.5, poles -1 +/- sqrt(3)i
sys_tf_3rd   = tf([10.0], [1.0, 6.0, 11.0, 6.0]);        % 10/((s+1)(s+2)(s+3)), finite Gm & Pm!

A_mimo = [-2.0, 0.3; 0.0, -3.0];
B_mimo = [1.0, 0.0; 0.5, 1.0];
C_mimo = [1.0, 0.0; 0.0, 1.0];
D_mimo = zeros(2, 2);
sys_mimo = ss(A_mimo, B_mimo, C_mimo, D_mimo);

t_ct = (0:0.1:2.0)';
t_dt = (0:0.1:2.0)';
w_vec = [0.1; 0.5; 1.0; 2.0; 10.0];

%% ========================================================================
%% pole, zero, tzero, pzmap, damp
%% ========================================================================
nk_probe('pole', 'A', 'tf_real_poles',  1, @() h_sort_cplx(pole(sys_tf_clean)));
nk_probe('pole', 'A', 'tf_cplx_poles',  1, @() h_sort_cplx(pole(sys_tf_osc)));
nk_probe('pole', 'D', 'mimo_ss_poles',  1, @() h_sort_cplx(pole(sys_mimo)));
nk_probe('pole', 'D', 'dt_ss_poles',    1, @() h_sort_cplx(pole(sys_ss_d)));
nk_probe_err('pole', 'E', 'frd_err',    1, @() pole(frd(sys_tf_clean, w_vec)));
nk_probe_err('pole', 'E', 'too_many_out', 2, @() pole(sys_tf_clean));

nk_probe('zero', 'A', 'siso_zero',      1, @() h_sort_cplx(zero(sys_tf_clean)));
nk_probe('zero', 'C', 'nout2_gain',     2, @() h_zero_gain_sorted(sys_tf_clean));
nk_probe('zero', 'D', 'no_finite_zero', 1, @() h_sort_cplx(zero(sys_tf_osc)));
nk_probe('zero', 'D', 'cplx_zeros',     1, @() h_sort_cplx(zero(tf([1.0, 2.0, 5.0], [1.0, 4.0, 3.0]))));
nk_probe_err('zero', 'E', 'arg0_err',   1, @() zero());

nk_probe('tzero', 'A', 'lti_ss',        1, @() h_sort_cplx(tzero(sys_ss_c)));
nk_probe('tzero', 'A', 'abcd_4arg',     1, @() h_sort_cplx(tzero(A_c, B_c, C_c, D_c)));
nk_probe('tzero', 'D', 'mimo_tzero',    1, @() h_sort_cplx(tzero(A_mimo, B_mimo, C_mimo, eye(2))));
nk_probe_err('tzero', 'E', 'arg0_err',  1, @() tzero());

nk_probe('pzmap', 'A', 'siso_nout2',    2, @() h_pzmap_sorted(sys_tf_clean));
nk_probe('pzmap', 'C', 'nout1_poles',   1, @() h_sort_cplx(pzmap(sys_tf_osc)));
nk_probe('pzmap', 'D', 'dt_ss_nout2',   2, @() h_pzmap_sorted(sys_ss_d));
nk_probe_err('pzmap', 'E', 'arg0_err',  1, @() pzmap());

nk_probe('damp', 'A', 'ct_osc_box',     1, @() h_damp_sorted(sys_tf_osc));
nk_probe('damp', 'C', 'nout2_wn_zeta',  2, @() h_damp_2_sorted(sys_tf_clean));
nk_probe('damp', 'C', 'nout3_dt_sys',   3, @() h_damp_3_sorted(sys_ss_d));
nk_probe('damp', 'D', 'matrix_eig_in',  1, @() h_damp_sorted(A_c));
nk_probe_err('damp', 'E', 'arg0_err',   1, @() damp());

%% ========================================================================
%% dcgain, evalfr, freqresp
%% ========================================================================
nk_probe('dcgain', 'A', 'ct_tf',        1, @() dcgain(sys_tf_clean));
nk_probe('dcgain', 'A', 'dt_ss',        1, @() dcgain(sys_ss_d));
nk_probe('dcgain', 'D', 'mimo_2x2',     1, @() dcgain(sys_mimo));
nk_probe('dcgain', 'D', 'integrator_inf', 1, @() isinf(dcgain(tf(1.0, [1.0, 0.0]))));
nk_probe_err('dcgain', 'E', 'arg0_err', 1, @() dcgain());
nk_probe_err('dcgain', 'E', 'too_many_out', 4, @() dcgain(sys_tf_clean));

nk_probe('evalfr', 'A', 'ct_imag_jw',   1, @() evalfr(sys_tf_clean, 1.5i));
nk_probe('evalfr', 'A', 'ct_general_s', 1, @() evalfr(sys_ss_c, -0.5 + 2.0i));
nk_probe('evalfr', 'D', 'dt_unit_circ', 1, @() evalfr(sys_ss_d, exp(0.2i)));
nk_probe('evalfr', 'D', 'mimo_evalfr',  1, @() evalfr(sys_mimo, 2.0i));
nk_probe_err('evalfr', 'E', 'vec_freq_err', 1, @() evalfr(sys_tf_clean, [1i, 2i]));
nk_probe_err('evalfr', 'E', 'arg1_err', 1, @() evalfr(sys_tf_clean));

nk_probe('freqresp', 'A', 'siso_wvec',  1, @() freqresp(sys_tf_clean, w_vec));
nk_probe('freqresp', 'C', 'nout2_wout', 2, @() freqresp(sys_ss_c, w_vec));
nk_probe('freqresp', 'D', 'dt_wvec',    1, @() freqresp(sys_ss_d, [0.5; 1.0; 2.0]));
nk_probe('freqresp', 'D', 'mimo_3d',    1, @() freqresp(sys_mimo, w_vec));
nk_probe_err('freqresp', 'E', 'arg0_err', 1, @() freqresp());

%% ========================================================================
%% bode, nyquist, margin, allmargin, rlocus, hinfnorm, covar
%% ========================================================================
nk_probe('bode', 'A', 'siso_mag_only',  1, @() bode(sys_tf_clean, w_vec));
nk_probe('bode', 'C', 'siso_nout2',     2, @() bode(sys_tf_clean, w_vec));
nk_probe('bode', 'C', 'siso_nout3',     3, @() bode(sys_tf_clean, w_vec));
nk_probe('bode', 'D', 'dt_mimo_nout2',  2, @() bode(sys_mimo, w_vec));
nk_probe_err('bode', 'E', 'too_many_out', 6, @() bode(sys_tf_clean, w_vec));

nk_probe('nyquist', 'A', 'siso_nout2',  2, @() nyquist(sys_tf_clean, w_vec));
nk_probe('nyquist', 'C', 'siso_nout3',  3, @() nyquist(sys_tf_clean, w_vec));
nk_probe('nyquist', 'D', 'mimo_nout2',  2, @() nyquist(sys_mimo, w_vec));
nk_probe('nyquist', 'D', 'dt_nout2',    2, @() nyquist(sys_ss_d, [0.2; 1.0; 2.5]));
nk_probe_err('nyquist', 'E', 'too_many_out', 6, @() nyquist(sys_tf_clean, w_vec));

nk_probe('margin', 'A', 'lti_3rd_nout4', 4, @() margin(sys_tf_3rd), 1e-5);
nk_probe('margin', 'A', 'mag_ph_w_in',   4, @() h_margin_from_bode(sys_tf_3rd), 1e-4);
nk_probe('margin', 'C', 'nout2_gm_pm',   2, @() margin(sys_tf_3rd), 1e-5);
nk_probe('margin', 'D', 'first_ord_inf', 1, @() isinf(margin(tf(1.0, [1.0, 1.0]))));
nk_probe_err('margin', 'E', 'mimo_err',  2, @() margin(sys_mimo));

nk_probe('allmargin', 'A', 'lti_3rd',    1, @() h_unbox_allmargin(allmargin(sys_tf_3rd)), 1e-5);
nk_probe('allmargin', 'D', 'dt_lti',     1, @() h_unbox_allmargin(allmargin(c2d(sys_tf_3rd, 0.05))), 1e-4);
nk_probe('allmargin', 'D', 'sq_mimo_2x1_struct', 1, @() size(allmargin(sys_mimo)));
nk_probe_err('allmargin', 'E', 'nonsq_mimo_err', 1, @() allmargin(ss(-1.0, [1.0, 2.0], 1.0, [0.0, 0.0])));
nk_probe_err('allmargin', 'E', 'arg0_err', 1, @() allmargin());

k_gains = [0.0, 0.5, 1.0, 2.0, 5.0];
nk_probe('rlocus', 'A', 'ord1_exact',   1, @() rlocus(tf([1.0], [1.0, 2.0]), k_gains));
nk_probe('rlocus', 'A', 'ord2_sorted',  1, @() h_rlocus_sorted(sys_tf_clean, k_gains));
nk_probe('rlocus', 'C', 'nout2_kout',   2, @() h_rlocus_2_sorted(tf([1.0], [1.0, 3.0]), k_gains));
nk_probe('rlocus', 'D', 'dt_rlocus',    1, @() h_rlocus_sorted(tf([0.2], [1.0, -1.1, 0.3], 0.1), [0.0, 0.5, 1.0]));
nk_probe_err('rlocus', 'E', 'mimo_err', 1, @() rlocus(sys_mimo, k_gains));

nk_probe('hinfnorm', 'A', 'ord1_lowpass', 1, @() hinfnorm(tf([3.0], [1.0, 2.0])), 1e-5);
nk_probe('hinfnorm', 'B', 'custom_tol',   1, @() hinfnorm(sys_tf_osc, 1e-6), 1e-4);
nk_probe('hinfnorm', 'C', 'nout2_fpeak',  2, @() hinfnorm(sys_tf_osc, 1e-6), 1e-4);
nk_probe('hinfnorm', 'D', 'mimo_norm',    1, @() hinfnorm(sys_mimo, 1e-6), 1e-4);
nk_probe('hinfnorm', 'D', 'unstable_inf', 1, @() isinf(hinfnorm(tf([1.0], [1.0, -1.0]))));
nk_probe_err('hinfnorm', 'E', 'bad_tol_neg', 1, @() hinfnorm(sys_tf_clean, -1e-3));

nk_probe('covar', 'A', 'ct_tf_outcov',   1, @() covar(sys_tf_clean, 2.0));
nk_probe('covar', 'C', 'ct_ss_nout2',    2, @() covar(sys_ss_c, 1.5));
nk_probe('covar', 'D', 'dt_ss_nout2',    2, @() covar(sys_ss_d, 1.0));
nk_probe('covar', 'D', 'mimo_wn_mat',    1, @() covar(sys_mimo, [1.0, 0.2; 0.2, 2.0]));
nk_probe_err('covar', 'E', 'neg_w_err',  1, @() covar(sys_tf_clean, -1.0));

%% ========================================================================
%% step, stepinfo, impulse, initial, lsim
%% ========================================================================
nk_probe('step', 'A', 'ct_tf_tvec',     1, @() step(sys_tf_clean, t_ct));
nk_probe('step', 'C', 'ct_tf_nout2',    2, @() step(sys_tf_clean, t_ct));
nk_probe('step', 'C', 'ct_ss_nout3_x',  3, @() step(sys_ss_c, t_ct));
nk_probe('step', 'D', 'dt_ss_tvec',     2, @() step(sys_ss_d, t_dt));
nk_probe('step', 'D', 'mimo_step_3d',   1, @() step(sys_mimo, t_ct));
nk_probe_err('step', 'E', 'too_many_out', 5, @() step(sys_tf_clean, t_ct));

t_si = (0:0.02:10.0)';
y_si = step(sys_tf_osc, t_si);
nk_probe('stepinfo', 'A', 'from_y_t',        1, @() h_unbox_stepinfo(stepinfo(y_si, t_si)), 1e-6);
nk_probe('stepinfo', 'A', 'from_y_t_yfinal', 1, @() h_unbox_stepinfo(stepinfo(y_si, t_si, 1.0)), 1e-6);
nk_probe('stepinfo', 'A', 'from_lti_sys',    1, @() h_unbox_stepinfo(stepinfo(sys_tf_osc)), 1e-2);
nk_probe('stepinfo', 'B', 'nv_risetime',     1, @() h_unbox_stepinfo(stepinfo(y_si, t_si, 1.0, 'RiseTimeLimits', [0.05, 0.95])), 1e-6);
nk_probe('stepinfo', 'B', 'nv_settling',     1, @() h_unbox_stepinfo(stepinfo(y_si, t_si, 1.0, 'SettlingTimeThreshold', 0.05)), 1e-6);
nk_probe_err('stepinfo', 'E', 'len_mismatch', 1, @() stepinfo(y_si, t_si(1:5)));

nk_probe('impulse', 'A', 'ct_tf_tvec',    1, @() impulse(sys_tf_clean, t_ct));
nk_probe('impulse', 'C', 'ct_tf_nout2',   2, @() impulse(sys_tf_clean, t_ct));
nk_probe('impulse', 'C', 'ct_ss_nout3_x', 3, @() impulse(sys_ss_c, t_ct));
nk_probe('impulse', 'D', 'dt_ss_tvec',    2, @() impulse(sys_ss_d, t_dt));
nk_probe('impulse', 'D', 'mimo_imp_3d',   1, @() impulse(sys_mimo, t_ct));
nk_probe_err('impulse', 'E', 'improper_err', 1, @() impulse(tf([1.0, 2.0], [1.0]), t_ct));

x0_vec = [1.0; -0.5];
nk_probe('initial', 'A', 'ct_ss_tvec',    1, @() initial(sys_ss_c, x0_vec, t_ct));
nk_probe('initial', 'C', 'ct_ss_nout2',   2, @() initial(sys_ss_c, x0_vec, t_ct));
nk_probe('initial', 'C', 'ct_ss_nout3_x', 3, @() initial(sys_ss_c, x0_vec, t_ct));
nk_probe('initial', 'D', 'dt_ss_tvec',    2, @() initial(sys_ss_d, x0_vec, t_dt));
nk_probe('initial', 'D', 'mimo_ss_init',  1, @() initial(sys_mimo, x0_vec, t_ct));
nk_probe_err('initial', 'E', 'tf_err',    1, @() initial(sys_tf_clean, [1.0; 0.0], t_ct));
nk_probe_err('initial', 'E', 'x0_dim_err', 1, @() initial(sys_ss_c, [1.0; 2.0; 3.0], t_ct));

u_sin = sin(2.0 * t_ct);
u_mimo = [sin(t_ct), cos(t_ct)];
nk_probe('lsim', 'A', 'ct_tf_u_t',       1, @() lsim(sys_tf_clean, u_sin, t_ct), 1e-8);
nk_probe('lsim', 'A', 'ct_ss_with_x0',   1, @() lsim(sys_ss_c, u_sin, t_ct, x0_vec), 1e-8);
nk_probe('lsim', 'B', 'method_zoh_ct',   1, @() lsim(sys_ss_c, u_sin, t_ct, x0_vec, 'zoh'), 1e-8);
nk_probe('lsim', 'B', 'method_foh_ct',   1, @() lsim(sys_ss_c, u_sin, t_ct, x0_vec, 'foh'), 1e-8);
nk_probe('lsim', 'C', 'ct_ss_nout3_x',   3, @() lsim(sys_ss_c, u_sin, t_ct, x0_vec, 'zoh'), 1e-8);
nk_probe('lsim', 'D', 'dt_ss_lsim',      2, @() lsim(sys_ss_d, u_sin, t_dt, x0_vec));
nk_probe('lsim', 'D', 'mimo_lsim',       1, @() lsim(sys_mimo, u_mimo, t_ct), 1e-8);
nk_probe_err('lsim', 'E', 'u_len_err',   1, @() lsim(sys_tf_clean, [1.0; 2.0], t_ct));

%% ========================================================================
%% ctrb, obsv, gram, acker, place
%% ========================================================================
nk_probe('ctrb', 'A', 'ab_matrices',    1, @() ctrb(A_c, B_c));
nk_probe('ctrb', 'A', 'ss_model',       1, @() ctrb(sys_ss_c));
nk_probe('ctrb', 'D', 'mimo_ab',        1, @() ctrb(A_mimo, B_mimo));
nk_probe_err('ctrb', 'E', 'row_mismatch', 1, @() ctrb(A_c, [1.0; 2.0; 3.0]));
nk_probe_err('ctrb', 'E', 'too_many_out', 2, @() ctrb(A_c, B_c));

nk_probe('obsv', 'A', 'ac_matrices',    1, @() obsv(A_c, C_c));
nk_probe('obsv', 'A', 'ss_model',       1, @() obsv(sys_ss_c));
nk_probe('obsv', 'D', 'mimo_ac',        1, @() obsv(A_mimo, C_mimo));
nk_probe_err('obsv', 'E', 'col_mismatch', 1, @() obsv(A_c, [1.0, 2.0, 3.0]));
nk_probe_err('obsv', 'E', 'too_many_out', 2, @() obsv(A_c, C_c));

nk_probe('gram', 'A', 'ct_ctrb_c',      1, @() gram(sys_ss_c, 'c'));
nk_probe('gram', 'B', 'ct_obsv_o',      1, @() gram(sys_ss_c, 'o'));
nk_probe('gram', 'B', 'chol_cf_valid',  1, @() h_gram_chol_check(sys_ss_c, 'cf', 'c'));
nk_probe('gram', 'B', 'chol_of_valid',  1, @() h_gram_chol_check(sys_ss_c, 'of', 'o'));
nk_probe('gram', 'D', 'dt_gram_c',      1, @() gram(sys_ss_d, 'c'));
nk_probe_err('gram', 'E', 'unstable_err', 1, @() gram(ss([1.0, 0.0; 0.0, -1.0], [1.0; 1.0], [1.0, 1.0], 0.0), 'c'));
nk_probe_err('gram', 'E', 'bad_flag',   1, @() gram(sys_ss_c, '__bad__'));

nk_probe('acker', 'A', 'real_poles',    1, @() acker(A_c, B_c, [-4.0, -5.0]));
nk_probe('acker', 'D', 'cplx_conj_poles', 1, @() acker(A_c, B_c, [-3.0 + 2.0i, -3.0 - 2.0i]));
nk_probe('acker', 'D', 'repeated_poles', 1, @() acker(A_c, B_c, [-4.0, -4.0]));
nk_probe_err('acker', 'E', 'mimo_err',  1, @() acker(A_mimo, B_mimo, [-3.0, -4.0]));
nk_probe_err('acker', 'E', 'p_len_err', 1, @() acker(A_c, B_c, [-2.0, -3.0, -4.0]));

nk_probe('place', 'A', 'siso_real_poles', 1, @() place(A_c, B_c, [-4.0, -6.0]));
nk_probe('place', 'A', 'siso_cplx_poles', 1, @() place(A_c, B_c, [-3.0 + 2.0i, -3.0 - 2.0i]));
nk_probe('place', 'C', 'nout2_prec_box',  1, @() h_place_nout2_box(A_c, B_c, [-4.0, -6.0]));
nk_probe('place', 'D', 'mimo_eig_verify', 1, @() h_place_mimo_verify(A_mimo, B_mimo, [-5.0, -7.0]));
nk_probe_err('place', 'E', 'siso_rep_err', 1, @() place(A_c, B_c, [-4.0, -4.0]));
nk_probe_err('place', 'E', 'p_len_err',   1, @() place(A_c, B_c, [-4.0]));

%% ========================================================================
%% lqr, dlqr, lyap, dlyap, care, dare
%% ========================================================================
Q_2 = [2.0, 0.5; 0.5, 3.0];
R_1 = 1.5;
N_21 = [0.2; -0.1];
R_2 = [1.5, 0.2; 0.2, 2.0];

nk_probe('lqr', 'A', 'abcd_4arg',       1, @() lqr(A_c, B_c, Q_2, R_1));
nk_probe('lqr', 'A', 'sys_3arg',        1, @() lqr(sys_ss_c, Q_2, R_1));
nk_probe('lqr', 'A', 'cross_term_5arg', 1, @() lqr(A_c, B_c, Q_2, R_1, N_21));
nk_probe('lqr', 'C', 'nout3_sorted_e',  1, @() h_lqr_3_sorted(A_c, B_c, Q_2, R_1));
nk_probe('lqr', 'D', 'mimo_lqr',        1, @() lqr(A_mimo, B_mimo, Q_2, R_2));
nk_probe_err('lqr', 'E', 'dim_mismatch',  1, @() lqr(ones(2, 3), B_c, Q_2, R_1));

nk_probe('dlqr', 'A', 'abcd_4arg',       1, @() dlqr(A_d, B_d, Q_2, R_1));
nk_probe('dlqr', 'A', 'cross_term_5arg', 1, @() dlqr(A_d, B_d, Q_2, R_1, N_21));
nk_probe('dlqr', 'C', 'nout3_sorted_e',  1, @() h_dlqr_3_sorted(A_d, B_d, Q_2, R_1));
nk_probe('dlqr', 'D', 'mimo_dlqr',       1, @() dlqr([0.6, 0.1; 0.0, 0.5], B_mimo, Q_2, R_2));
nk_probe_err('dlqr', 'E', 'dim_mismatch',  1, @() dlqr(ones(2, 3), B_d, Q_2, R_1));

nk_probe('lyap', 'A', 'lyapunov_2arg',   1, @() lyap(A_c, Q_2));
nk_probe('lyap', 'A', 'sylvester_3arg',  1, @() lyap(A_c, [-4.0, 0.2; 0.0, -5.0], [1.0, 2.0; -1.0, 3.0]));
nk_probe('lyap', 'D', 'rect_sylvester',  1, @() lyap(A_c, [-2.0, 1.0, 0.0; 0.0, -3.0, 1.0; 0.0, 0.0, -4.0], ones(2, 3)));
nk_probe_err('lyap', 'E', 'nonsquare_a', 1, @() lyap([1.0, 2.0, 3.0; 4.0, 5.0, 6.0], eye(2)));

nk_probe('dlyap', 'A', 'discrete_2arg',  1, @() dlyap(A_d, Q_2));
nk_probe('dlyap', 'A', 'sylvester_3arg', 1, @() dlyap(A_d, [0.3, 0.1; 0.0, 0.4], [1.0, -0.5; 2.0, 1.0]));
nk_probe('dlyap', 'D', 'scalar_dlyap',   1, @() dlyap(0.5, 3.0)); % 0.25*X - X + 3 = 0 -> X = 4
nk_probe_err('dlyap', 'E', 'nonsquare_a', 1, @() dlyap([0.5, 0.1, 0.2], 1.0));

nk_probe('care', 'A', 'basic_3arg',      1, @() care(A_c, B_c, Q_2));
nk_probe('care', 'A', 'with_r_4arg',     1, @() care(A_c, B_c, Q_2, R_1));
nk_probe('care', 'A', 'general_6arg_se', 1, @() care(A_c, B_c, Q_2, R_1, N_21, diag([1.0, 2.0])));
nk_probe('care', 'C', 'nout3_sorted',    1, @() h_care_3_sorted(A_c, B_c, Q_2, R_1));
nk_probe('care', 'D', 'mimo_care',       1, @() care(A_mimo, B_mimo, Q_2, R_2));
nk_probe_err('care', 'E', 'dim_mismatch', 1, @() care(A_c, B_c, eye(3)));

nk_probe('dare', 'A', 'basic_3arg',      1, @() dare(A_d, B_d, Q_2));
nk_probe('dare', 'A', 'with_r_4arg',     1, @() dare(A_d, B_d, Q_2, R_1));
nk_probe('dare', 'A', 'general_6arg_se', 1, @() dare(A_d, B_d, Q_2, R_1, N_21, diag([1.0, 1.5])));
nk_probe('dare', 'C', 'nout3_sorted',    1, @() h_dare_3_sorted(A_d, B_d, Q_2, R_1));
nk_probe('dare', 'D', 'mimo_dare',       1, @() dare([0.6, 0.1; 0.0, 0.5], B_mimo, Q_2, R_2));
nk_probe_err('dare', 'E', 'dim_mismatch', 1, @() dare(A_d, B_d, eye(3)));

%% ========================================================================
%% Local Canonical Helpers
%% ========================================================================
function p_sorted = h_sort_cplx(p)
    p = p(:);
    if isempty(p)
        p_sorted = zeros(0, 1);
        return;
    end
    keys = [round(real(p), 9), round(imag(p), 9)];
    [~, idx] = sortrows(keys);
    p_sorted = p(idx);
end

function [z, g] = h_zero_gain_sorted(sys)
    [z, g] = zero(sys);
    z = h_sort_cplx(z);
end

function [p, z] = h_pzmap_sorted(sys)
    [p, z] = pzmap(sys);
    p = h_sort_cplx(p);
    z = h_sort_cplx(z);
end

function out = h_damp_sorted(arg)
    [wn, zeta, p] = damp(arg);
    keys = [round(real(p(:)), 9), round(imag(p(:)), 9)];
    [~, idx] = sortrows(keys);
    out = {wn(idx), zeta(idx), p(idx)};
end

function [wn, zeta] = h_damp_2_sorted(sys)
    [wn, zeta] = damp(sys);
    [wn, idx] = sort(wn(:));
    zeta = zeta(idx);
end

function [wn, zeta, p] = h_damp_3_sorted(sys)
    [wn, zeta, p] = damp(sys);
    keys = [round(real(p(:)), 9), round(imag(p(:)), 9)];
    [~, idx] = sortrows(keys);
    wn = wn(idx);
    zeta = zeta(idx);
    p = p(idx);
end

function [Gm, Pm, Wcg, Wcp] = h_margin_from_bode(sys)
    w = logspace(-1, 2, 400)';
    [mag, ph] = bode(sys, w);
    [Gm, Pm, Wcg, Wcp] = margin(squeeze(mag), squeeze(ph), w);
end

function out = h_unbox_allmargin(S)
    out = {sort(S.GainMargin(:)), sort(S.GMFrequency(:)), ...
           sort(S.PhaseMargin(:)), sort(S.PMFrequency(:)), ...
           sort(S.DelayMargin(:)), sort(S.DMFrequency(:)), logical(S.Stable)};
end

function r_sorted = h_rlocus_sorted(sys, k)
    r = rlocus(sys, k);
    r_sorted = zeros(size(r));
    for j = 1:size(r, 2)
        r_sorted(:, j) = h_sort_cplx(r(:, j));
    end
end

function [r_sorted, kout] = h_rlocus_2_sorted(sys, k)
    [r, kout] = rlocus(sys, k);
    r_sorted = zeros(size(r));
    for j = 1:size(r, 2)
        r_sorted(:, j) = h_sort_cplx(r(:, j));
    end
end

function out = h_unbox_stepinfo(S)
    out = [S.RiseTime, S.SettlingTime, S.SettlingMin, S.SettlingMax, ...
           S.Overshoot, S.Undershoot, S.Peak, S.PeakTime];
end

function ok = h_gram_chol_check(sys, chol_flag, full_flag)
    R = gram(sys, chol_flag);
    W = gram(sys, full_flag);
    ok = norm(R' * R - W, 'fro') < 1e-10;
end

function out = h_place_nout2_box(A, B, p)
    [K, prec] = place(A, B, p);
    out = {K, logical(isfinite(prec) && prec > 0)};
end

function out = h_place_mimo_verify(A, B, p)
    K = place(A, B, p);
    out = {size(K), h_sort_cplx(eig(A - B * K))};
end

function out = h_lqr_3_sorted(A, B, Q, R)
    [K, S, e] = lqr(A, B, Q, R);
    out = {K, S, h_sort_cplx(e)};
end

function out = h_dlqr_3_sorted(A, B, Q, R)
    [K, S, e] = dlqr(A, B, Q, R);
    out = {K, S, h_sort_cplx(e)};
end

function out = h_care_3_sorted(A, B, Q, R)
    [X, L, G] = care(A, B, Q, R);
    out = {X, h_sort_cplx(L), G};
end

function out = h_dare_3_sorted(A, B, Q, R)
    [X, L, G] = dare(A, B, Q, R);
    out = {X, h_sort_cplx(L), G};
end
