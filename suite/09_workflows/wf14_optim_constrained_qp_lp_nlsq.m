% SPDX-License-Identifier: 0BSD
% @bench: true
% @tol: 1e-4
% Note: lsqlin has unique strictly convex KKT optimum x* = [2, 0, -0.5] with weakly active
% upper bound x1 = 2 (lam_ub(1) = 0); MATLAB R2025b interior-point stops at 1.85e-5 primal
% error while NumKit KKT polish achieves ~4e-12.
% @tags: workflow, optim, quadprog, linprog, lsqlin, lsqcurvefit, lsqnonlin, fsolve
% Optimization Toolbox mathematical programming suite: strictly convex portfolio
% QP with KKT multiplier verification, primal-dual LP, box-constrained linear
% least squares, nonlinear curve fitting, and coupled nonlinear algebraic system.

% 1. Strictly convex minimum-variance portfolio QP:
%    min 0.5*x'*H*x + f'*x   s.t. sum(x) == 1,  mu'*x >= 0.11,  x >= 0
H = [ 0.10,  0.02, -0.01,  0.01;
      0.02,  0.14,  0.03,  0.00;
     -0.01,  0.03,  0.18,  0.02;
      0.01,  0.00,  0.02,  0.08];
f_qp = zeros(4, 1);
mu_r = [0.09, 0.12, 0.16, 0.07];
A_ineq = -mu_r;
b_ineq = -0.11;
A_eq = ones(1, 4);
b_eq = 1.0;
lb = zeros(4, 1);
ub = ones(4, 1);

opts_qp = optimoptions('quadprog', 'Display', 'off');
[x_qp, fval_qp, ef_qp, ~, lam_qp] = quadprog(H, f_qp, A_ineq, b_ineq, A_eq, b_eq, lb, ub, [], opts_qp);

% Verify primal feasibility + exact KKT stationarity residual == 0
kkt_qp = H * x_qp + f_qp + A_ineq' * lam_qp.ineqlin + A_eq' * lam_qp.eqlin - lam_qp.lower + lam_qp.upper;
out_x_qp    = x_qp;
out_qp_kkt  = norm(kkt_qp);
out_qp_conv = ef_qp > 0;

% 2. Linear Programming resource allocation (`linprog`)
c_lp = [-5.0; -4.0; -6.0];
A_lp = [1, -1,  1;
        3,  2,  4;
        3,  2,  0];
b_lp = [20; 42; 30];
opts_lp = optimoptions('linprog', 'Display', 'off');
[x_lp, fval_lp, ef_lp, ~, lam_lp] = linprog(c_lp, A_lp, b_lp, [], [], zeros(3, 1), [], opts_lp);

% Strong duality: primal objective c'*x == -b'*lambda_ineq (for standard form)
dual_obj = -b_lp' * lam_lp.ineqlin;
out_x_lp         = x_lp;
out_lp_duality   = abs(fval_lp - dual_obj);

% 3. Constrained linear least squares (`lsqlin`)
C_ls = [2, 1, 0; 1, 3, 1; 0, 1, 2; 1, -1, 1];
d_ls = [4.0; 2.0; -1.0; 3.0];
opts_ls = optimoptions('lsqlin', 'Display', 'off');
[x_lsqlin, resnorm_ls] = lsqlin(C_ls, d_ls, [], [], [1, 1, 1], 1.5, [0; 0; -1], [2; 2; 2], [], opts_ls);
out_x_lsqlin = x_lsqlin;

% 4. Bi-exponential pharmacokinetic parameter estimation (`lsqcurvefit` & `lsqnonlin`)
t_data = linspace(0, 4, 25)';
p_true = [2.4; 1.5; 0.8]; % p(1)*exp(-p(2)*t) + p(3)
model_fn = @(p, t) p(1) * exp(-p(2) * t) + p(3);
y_data = model_fn(p_true, t_data);

opts_cf = optimoptions('lsqcurvefit', 'Display', 'off');
p_est_cf = lsqcurvefit(model_fn, [1.0; 0.5; 0.2], t_data, y_data, [0; 0; 0], [10; 10; 10], opts_cf);

opts_nl = optimoptions('lsqnonlin', 'Display', 'off');
p_est_nl = lsqnonlin(@(p) model_fn(p, t_data) - y_data, [1.0; 0.5; 0.2], [0; 0; 0], [10; 10; 10], opts_nl);

out_cf_err = norm(p_est_cf - p_true);
out_nl_err = norm(p_est_nl - p_true);

% 5. Coupled nonlinear system (`fsolve`): x1^2 + x2^2 = 5, exp(x1 - 1) + x2^3 = 9 -> (1, 2)
opts_fs = optimoptions('fsolve', 'Display', 'off', 'FunctionTolerance', 1e-12);
[x_fs, fval_fs, ef_fs] = fsolve(@(x) [x(1)^2 + x(2)^2 - 5; exp(x(1) - 1) + x(2)^3 - 9], [0.8; 1.8], opts_fs);
out_x_fsolve = x_fs;
out_fs_res   = norm(fval_fs);
