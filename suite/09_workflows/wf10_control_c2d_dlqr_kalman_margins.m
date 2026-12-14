% SPDX-License-Identifier: 0BSD
% @bench: true
% @tol: 1e-5
% Note: allmargin phase margin on L_min has exact analytical PM(1) = -175.88098097361467 deg
% (NumKit bisection err 1.3e-13); MATLAB R2025b Bode-grid interpolation differs by 4.16e-6 rel.
% @tags: workflow, control, tf, zpk, minreal, c2d, d2c, dlqr, dare, lsim, allmargin
% Digital control discretization & sampled-data tracking workflow: pole-zero
% minimal realization, stability margins, ZOH & Tustin c2d/d2c conversions,
% discrete algebraic Riccati / DLQR regulation, and discrete lsim simulation.

% 1. Cascade plant + lead-lag compensator with an exact pole-zero cancellation at s = -3
G_plant = tf([4.0, 12.0], conv([1.0, 3.0], [1.0, 1.2, 4.0])); % 4*(s+3) / ((s+3)*(s^2+1.2s+4))
C_comp  = zpk(-1.5, -6.0, 3.0);
L_raw   = series(C_comp, G_plant);
L_min   = minreal(L_raw, 1e-7);

out_raw_order = order(L_raw);
out_min_order = order(L_min);

% 2. Continuous closed-loop sensitivity & stability margins
T_ct = feedback(L_min, 1);
S_m  = allmargin(L_min);
out_ct_stable  = isstable(T_ct);
out_pm_deg     = S_m.PhaseMargin(1);
out_ct_dcgain  = dcgain(T_ct);

% 3. Discretization (`zoh` & `tustin`) + ZOH -> continuous roundtrip check
Ts = 0.05;
sys_ss_ct = ss([0, 1; -4.0, -1.2], [0; 4.0], [1, 0], 0);
sys_dt_zoh = c2d(sys_ss_ct, Ts, 'zoh');
sys_dt_tus = c2d(sys_ss_ct, Ts, 'tustin');
sys_rt_ct  = d2c(sys_dt_zoh, 'zoh');

w_chk = [0.2, 1.0, 2.0, 5.0];
fr_orig = reshape(freqresp(sys_ss_ct, w_chk), 1, []);
fr_rt   = reshape(freqresp(sys_rt_ct, w_chk), 1, []);
out_zoh_d2c_err = max(abs(fr_orig - fr_rt));
out_isdt_flag   = isdt(sys_dt_zoh) && ~isct(sys_dt_zoh);

% 4. Discrete LQR (`dlqr` / `dare`) + sampled-data reference tracking (`lsim`)
[Ad, Bd, Cd, Dd] = ssdata(sys_dt_zoh);
Qd = diag([8.0, 1.0]);
Rd = 0.25;
[Kd, Sd, ed] = dlqr(Ad, Bd, Qd, Rd);
Sd_dare = dare(Ad, Bd, Qd, Rd);

Nbar_d = 1.0 / (Cd * ((eye(2) - (Ad - Bd * Kd)) \ Bd));
sys_cl_dt = ss(Ad - Bd * Kd, Bd * Nbar_d, Cd, 0, Ts);

t_d = (0:Ts:6.0)';
u_ref = ones(size(t_d));
u_ref(t_d >= 3.0) = -0.5;
y_lsim = lsim(sys_cl_dt, u_ref, t_d);

out_dare_err     = norm(Sd - Sd_dare, 'fro');
out_dt_max_pole  = max(abs(ed));
out_track_step1  = y_lsim(t_d == 2.95);
out_track_step2  = y_lsim(end);
