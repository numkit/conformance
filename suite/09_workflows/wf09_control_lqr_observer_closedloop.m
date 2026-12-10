% SPDX-License-Identifier: 0BSD
% @bench: true
% @tol: 1e-7
% @tags: workflow, control, ss, ctrb, obsv, lqr, place, feedback, step, margin, lyap
% Output-feedback state-space control synthesis on an open-loop unstable 3rd-order
% plant: controllability/observability verification, LQR optimal state feedback,
% pole-placed Luenberger observer, separation-principle closed-loop stability,
% step tracking with feedforward prefilter, Bode stability margins, and Lyapunov Gramian.

% Open-loop unstable plant (eigenvalues at +0.5, -1 +- 2i)
A = [ 0.5,  1.0,  0.0;
      0.0, -1.0,  2.0;
      0.0, -2.0, -1.0];
B = [0.0; 0.0; 1.0];
C = [1.0, 0.0, 0.0];
D = 0.0;
sys_ol = ss(A, B, C, D);

out_ol_stable = isstable(sys_ol);
out_ctrb_rank = rank(ctrb(A, B));
out_obsv_rank = rank(obsv(A, C));

% 1. Continuous algebraic Riccati & LQR state-feedback design
Q = diag([10.0, 2.0, 1.0]);
R = 0.5;
[K, S_lqr, e_lqr] = lqr(A, B, Q, R);
S_care = care(A, B, Q, R);
out_care_match = norm(S_lqr - S_care, 'fro');

% 2. Luenberger state observer via pole placement at 3x faster real parts
p_obs = [-4.5; -5.0; -5.5];
L = place(A', C', p_obs)';

% 3. Augmented 6-state observer-based compensator + reference prefilter Nbar
Nbar = -1.0 / (C * ((A - B * K) \ B));
A_cl = [A - B * K,         B * K;
        zeros(3, 3), A - L * C];
B_cl = [B * Nbar;
        zeros(3, 1)];
C_cl = [C, zeros(1, 3)];
sys_cl = ss(A_cl, B_cl, C_cl, 0.0);

% Separation principle: closed-loop poles == union(eig(A-BK), p_obs)
cl_poles = sort(real(pole(sys_cl)));
sep_poles = sort(real([e_lqr; p_obs]));
out_cl_stable    = isstable(sys_cl);
out_sep_err      = max(abs(cl_poles - sep_poles));
out_cl_dcgain    = dcgain(sys_cl);

% 4. Step response, settling metrics, loop transfer margins & Lyapunov check
t_grid = (0:0.05:8.0)';
y_step = step(sys_cl, t_grid);
info   = stepinfo(y_step, t_grid, 1.0);
out_final_err = abs(y_step(end) - 1.0);
out_overshoot = info.Overshoot;

% Loop transfer L_loop(s) = K * (sI - A)^(-1) * B stability margins
sys_loop = ss(A, B, K, 0.0);
% Note open-loop unstable plant stabilized by LQR has theoretical Gm >= 2 (6 dB) and Pm >= 60 deg!
[Gm, Pm] = margin(ss(A - B*K, B, K, 0)); % stable return-difference check
Wc_gram = gram(sys_cl, 'c');
Wc_lyap = lyap(A_cl, B_cl * B_cl');
out_lyap_gram_err = norm(Wc_gram - Wc_lyap, 'fro');
