% SPDX-License-Identifier: 0BSD
% Clean-room 5-Axis MATLAB R2025b API conformance probes:
% Optim 01 — Optimization Options & Constrained/Unconstrained Nonlinear/Linear/QP/LSQ Solvers (9 fns).

% Quiet display options for every solver (NEVER spam stdout!)
try; opt_unc_qn  = optimoptions('fminunc', 'Display', 'off', 'OptimalityTolerance', 1e-10, 'StepTolerance', 1e-10); catch; end
try
    opt_unc_tr  = optimoptions('fminunc', 'Display', 'off', 'Algorithm', 'trust-region', ...
                               'SpecifyObjectiveGradient', true, 'OptimalityTolerance', 1e-10);
catch
end
try
    opt_con_ip  = optimoptions('fmincon', 'Display', 'off', 'Algorithm', 'interior-point', ...
                               'OptimalityTolerance', 1e-9, 'StepTolerance', 1e-10);
catch
end
try
    opt_con_sqp = optimoptions('fmincon', 'Display', 'off', 'Algorithm', 'sqp', ...
                               'OptimalityTolerance', 1e-9, 'StepTolerance', 1e-10);
catch
end
try
    opt_fsl_dl  = optimoptions('fsolve', 'Display', 'off', 'Algorithm', 'trust-region-dogleg', ...
                               'FunctionTolerance', 1e-11, 'StepTolerance', 1e-11);
catch
end
try
    opt_fsl_lm  = optimoptions('fsolve', 'Display', 'off', 'Algorithm', 'levenberg-marquardt', ...
                               'FunctionTolerance', 1e-11, 'StepTolerance', 1e-11);
catch
end
try
    opt_fsl_jac = optimoptions('fsolve', 'Display', 'off', 'SpecifyObjectiveGradient', true, ...
                               'FunctionTolerance', 1e-11);
catch
end
try; opt_lp_def  = optimoptions('linprog', 'Display', 'off'); catch; end
try; opt_lp_ip   = optimoptions('linprog', 'Display', 'off', 'Algorithm', 'interior-point'); catch; end
try; opt_qp_ip   = optimoptions('quadprog', 'Display', 'off', 'Algorithm', 'interior-point-convex'); catch; end
try; opt_qp_as   = optimoptions('quadprog', 'Display', 'off', 'Algorithm', 'active-set'); catch; end
try; opt_qp_tr   = optimoptions('quadprog', 'Display', 'off', 'Algorithm', 'trust-region-reflective'); catch; end
try; opt_ll_def  = optimoptions('lsqlin', 'Display', 'off'); catch; end
try; opt_ll_tr   = optimoptions('lsqlin', 'Display', 'off', 'Algorithm', 'trust-region-reflective'); catch; end
try
    opt_nl_tr   = optimoptions('lsqnonlin', 'Display', 'off', 'Algorithm', 'trust-region-reflective', ...
                               'FunctionTolerance', 1e-11, 'StepTolerance', 1e-11);
catch
end
try
    opt_nl_lm   = optimoptions('lsqnonlin', 'Display', 'off', 'Algorithm', 'levenberg-marquardt', ...
                               'FunctionTolerance', 1e-11, 'StepTolerance', 1e-11);
catch
end
try
    opt_cf_tr   = optimoptions('lsqcurvefit', 'Display', 'off', 'Algorithm', 'trust-region-reflective', ...
                               'FunctionTolerance', 1e-11, 'StepTolerance', 1e-11);
catch
end
try
    opt_cf_lm   = optimoptions('lsqcurvefit', 'Display', 'off', 'Algorithm', 'levenberg-marquardt', ...
                               'FunctionTolerance', 1e-11, 'StepTolerance', 1e-11);
catch
end

% Strictly convex / unique-optimum test problems
rosen_fn = @(x) (1.0 - x(1))^2 + 100.0 * (x(2) - x(1)^2)^2;
quad_fn  = @(x) (x(1) - 2.0)^2 + 3.0 * (x(2) + 1.0)^2 + 0.5;

%% ========================================================================
%% optimoptions
%% ========================================================================
nk_probe('optimoptions', 'A', 'fmincon_sqp_nv', 1, @() h_unbox_opts( ...
    optimoptions('fmincon', 'Algorithm', 'sqp', 'Display', 'off', 'MaxIterations', 200)));
nk_probe('optimoptions', 'A', 'copy_override',  1, @() h_unbox_opts( ...
    optimoptions(opt_con_sqp, 'MaxIterations', 350, 'Display', 'off')));
nk_probe('optimoptions', 'B', 'fhandle_solver', 1, @() h_unbox_opts_grad( ...
    optimoptions(@fminunc, 'Algorithm', 'trust-region', 'SpecifyObjectiveGradient', true, 'Display', 'off')));
nk_probe('optimoptions', 'D', 'string_solver',  1, @() h_unbox_opts( ...
    optimoptions("linprog", "Algorithm", "interior-point", "Display", "off", "MaxIterations", 150)));
nk_probe_err('optimoptions', 'E', 'bad_solver', 1, @() optimoptions('__unknown_solver__'));
nk_probe_err('optimoptions', 'E', 'bad_optkey', 1, @() optimoptions('fmincon', '__BadOption__', 10));
nk_probe_err('optimoptions', 'E', 'bad_algval', 1, @() optimoptions('fmincon', 'Algorithm', '__bad_alg__'));

%% ========================================================================
%% fminunc
%% ========================================================================
nk_probe('fminunc', 'A', 'quad_col_x0',      1, @() fminunc(quad_fn, [0.0; 0.0], opt_unc_qn), 1e-5);
nk_probe('fminunc', 'A', 'rosenbrock_2d',    2, @() fminunc(rosen_fn, [-1.2; 1.0], opt_unc_qn), 1e-4);
nk_probe('fminunc', 'B', 'trust_region_grad', 2, @() fminunc(@h_quad_with_grad, [5.0; -4.0], opt_unc_tr), 1e-6);
nk_probe('fminunc', 'C', 'nout6_canonical',  1, @() h_fminunc_6_box(@h_quad_with_grad, [0.0; 0.0], opt_unc_tr), 1e-5);
nk_probe('fminunc', 'D', 'row_x0_shape',     1, @() fminunc(@(v) (v(1) - 3.0)^2 + 2.0 * (v(2) - 1.5)^2, [0.0, 0.0], opt_unc_qn), 1e-5);
nk_probe_err('fminunc', 'E', 'arg1_missing_x0', 1, @() fminunc(quad_fn));

%% ========================================================================
%% fmincon
%% ========================================================================
% Minimize (x1 - 2)^2 + (x2 - 2)^2 s.t. x1 + x2 <= 2, x >= 0 -> unique x* = [1; 1], f* = 2, lam_ineq = 2
con_obj = @(x) (x(1) - 2.0)^2 + (x(2) - 2.0)^2;
nk_probe('fmincon', 'A', 'lin_ineq_bounds', 2, @() fmincon(con_obj, [0.2; 0.3], [1.0, 1.0], 2.0, [], [], [0.0; 0.0], [5.0; 5.0], [], opt_con_ip), 1e-5);
nk_probe('fmincon', 'A', 'lin_eq_constr',   2, @() fmincon(con_obj, [0.5; 0.5], [], [], [1.0, 2.0], 3.0, [0.0; 0.0], [], [], opt_con_ip), 1e-5);
nk_probe('fmincon', 'A', 'nonlcon_disk',    2, @() fmincon(con_obj, [0.5; 0.5], [], [], [], [], [0.0; 0.0], [], @h_disk_nonlcon, opt_con_sqp), 1e-5);
nk_probe('fmincon', 'B', 'alg_sqp',         2, @() fmincon(con_obj, [0.2; 0.3], [1.0, 1.0], 2.0, [], [], [0.0; 0.0], [], [], opt_con_sqp), 1e-5);
nk_probe('fmincon', 'C', 'nout5_lam_box',   1, @() h_fmincon_5_box(con_obj, [0.2; 0.3], [1.0, 1.0], 2.0, [0.0; 0.0], opt_con_sqp), 1e-4);
nk_probe('fmincon', 'D', 'row_x0_bounds',   1, @() fmincon(@(v) (v(1) - 4.0)^2 + (v(2) + 3.0)^2, [1.0, -1.0], [], [], [], [], [0.0, -1.0], [2.5, 2.0], [], opt_con_sqp), 1e-5);
nk_probe_err('fmincon', 'E', 'bad_a_b_dim', 1, @() fmincon(con_obj, [0.5; 0.5], [1.0, 1.0], [1.0; 2.0], [], [], [], [], [], opt_con_ip));

%% ========================================================================
%% fsolve
%% ========================================================================
% Unique root in positive quadrant: x1^2 + x2 - 5 = 0, x1 + x2^2 - 3 = 0 -> x* = [2; 1]
sys_nl = @(x) [x(1)^2 + x(2) - 5.0; x(1) + x(2)^2 - 3.0];
nk_probe('fsolve', 'A', 'dogleg_2x2',       1, @() fsolve(sys_nl, [1.8; 0.8], opt_fsl_dl), 1e-6);
nk_probe('fsolve', 'A', 'nout2_x_fval',     2, @() fsolve(sys_nl, [1.8; 0.8], opt_fsl_dl), 1e-6);
nk_probe('fsolve', 'B', 'alg_lev_marq',     1, @() fsolve(sys_nl, [1.5; 1.2], opt_fsl_lm), 1e-6);
nk_probe('fsolve', 'B', 'analytic_jac',     2, @() fsolve(@h_sys_with_jac, [1.5; 0.5], opt_fsl_jac), 1e-7);
nk_probe('fsolve', 'C', 'nout5_jac_box',    1, @() h_fsolve_5_box(@h_sys_with_jac, [1.8; 0.9], opt_fsl_jac), 1e-5);
nk_probe('fsolve', 'D', 'scalar_root',      1, @() fsolve(@(z) z^3 - z - 6.0, 2.2, opt_fsl_dl), 1e-7); % z* = 2
nk_probe_err('fsolve', 'E', 'arg1_err',     1, @() fsolve(sys_nl));

%% ========================================================================
%% linprog
%% ========================================================================
% min -3*x1 - 2*x2 s.t. 2*x1 + x2 <= 10, x1 + 2*x2 <= 8, x >= 0 -> x* = [4; 2], fval = -16
f_lp = [-3.0; -2.0];
A_lp = [2.0, 1.0; 1.0, 2.0];
b_lp = [10.0; 8.0];
nk_probe('linprog', 'A', 'ineq_bounds',     2, @() linprog(f_lp, A_lp, b_lp, [], [], [0.0; 0.0], [], opt_lp_def), 1e-6);
nk_probe('linprog', 'A', 'with_equality',   2, @() linprog([-2.0; -1.0], [1.0, 1.0], 5.0, [1.0, -1.0], 1.0, [0.0; 0.0], [4.0; 4.0], opt_lp_def), 1e-6);
nk_probe('linprog', 'B', 'alg_int_point',   2, @() linprog(f_lp, A_lp, b_lp, [], [], [0.0; 0.0], [], opt_lp_ip), 1e-5);
nk_probe('linprog', 'C', 'nout5_lam_box',   1, @() h_linprog_5_box(f_lp, A_lp, b_lp, [0.0; 0.0], opt_lp_def), 1e-5);
nk_probe('linprog', 'D', '3var_box_lp',     2, @() linprog([1.0; -2.0; 3.0], [], [], [1.0, 1.0, 1.0], 4.0, [0.5; 0.0; 0.5], [3.0; 3.0; 3.0], opt_lp_def), 1e-6);
nk_probe_err('linprog', 'E', 'dim_mismatch', 1, @() linprog(f_lp, [1.0, 2.0, 3.0], 5.0, [], [], [], [], opt_lp_def));

%% ========================================================================
%% quadprog
%% ========================================================================
% Strictly convex H = [4, 1; 1, 2], f = [-3; -4]
H_qp = [4.0, 1.0; 1.0, 2.0];
f_qp = [-3.0; -4.0];
nk_probe('quadprog', 'A', 'unconstrained',  2, @() quadprog(H_qp, f_qp, [], [], [], [], [], [], [], opt_qp_ip), 1e-6);
nk_probe('quadprog', 'A', 'ineq_and_lb',    2, @() quadprog(H_qp, f_qp, [1.0, 1.0], 1.5, [], [], [0.0; 0.0], [], [], opt_qp_ip), 1e-5);
nk_probe('quadprog', 'A', 'eq_constrained', 2, @() quadprog(H_qp, f_qp, [], [], [1.0, 2.0], 2.0, [], [], [], opt_qp_ip), 1e-6);
nk_probe('quadprog', 'B', 'alg_active_set', 2, @() quadprog(H_qp, f_qp, [1.0, 1.0], 1.5, [], [], [0.0; 0.0], [], [0.2; 0.2], opt_qp_as), 1e-6);
nk_probe('quadprog', 'B', 'alg_tr_bounds',  2, @() quadprog(H_qp, f_qp, [], [], [], [], [0.0; 0.0], [0.5; 1.0], [0.1; 0.1], opt_qp_tr), 1e-6);
nk_probe('quadprog', 'C', 'nout5_lam_box',  1, @() h_quadprog_5_box(H_qp, f_qp, [1.0, 1.0], 1.5, [0.0; 0.0], opt_qp_ip), 1e-5);
nk_probe_err('quadprog', 'E', 'nonsq_h_err', 1, @() quadprog([1.0, 2.0, 3.0], f_qp, [], [], [], [], [], [], [], opt_qp_ip));

%% ========================================================================
%% lsqlin
%% ========================================================================
C_ll = [1.0, 0.5; 1.0, 1.5; 1.0, 2.5; 2.0, 1.0];
d_ll = [2.0; 3.5; 5.2; 3.8];
nk_probe('lsqlin', 'A', 'unconstrained',   2, @() lsqlin(C_ll, d_ll, [], [], [], [], [], [], [], opt_ll_def), 1e-6);
nk_probe('lsqlin', 'A', 'ineq_and_bounds', 2, @() lsqlin(C_ll, d_ll, [1.0, 1.0], 2.0, [], [], [0.0; 0.0], [1.5; 1.5], [], opt_ll_def), 1e-5);
nk_probe('lsqlin', 'A', 'eq_constrained',  2, @() lsqlin(C_ll, d_ll, [], [], [1.0, 1.0], 2.5, [0.0; 0.0], [], [], opt_ll_def), 1e-5);
nk_probe('lsqlin', 'B', 'alg_tr_bounds',   2, @() lsqlin(C_ll, d_ll, [], [], [], [], [0.0; 0.0], [1.2; 1.2], [0.5; 0.5], opt_ll_tr), 1e-5);
nk_probe('lsqlin', 'C', 'nout6_box',       1, @() h_lsqlin_6_box(C_ll, d_ll, [0.0; 0.0], [1.2; 1.2], opt_ll_def), 1e-5);
nk_probe_err('lsqlin', 'E', 'c_d_mismatch', 1, @() lsqlin(C_ll, [1.0; 2.0], [], [], [], [], [], [], [], opt_ll_def));

%% ========================================================================
%% lsqnonlin
%% ========================================================================
t_lsq = (0:0.25:2.0)';
y_target = 2.5 * exp(-1.2 * t_lsq);
res_nl = @(p) p(1) * exp(-p(2) * t_lsq) - y_target;
nk_probe('lsqnonlin', 'A', 'unbounded_exp', 2, @() lsqnonlin(res_nl, [1.5; 0.8], [], [], opt_nl_tr), 1e-5);
nk_probe('lsqnonlin', 'A', 'bounded_box',   2, @() lsqnonlin(res_nl, [1.5; 0.8], [0.0; 0.0], [2.0; 5.0], opt_nl_tr), 1e-5);
nk_probe('lsqnonlin', 'B', 'alg_lev_marq',  2, @() lsqnonlin(res_nl, [1.8; 0.9], [], [], opt_nl_lm), 1e-5);
nk_probe('lsqnonlin', 'C', 'nout7_jac_box', 1, @() h_lsqnonlin_7_box(res_nl, [2.0; 1.0], opt_nl_tr), 1e-4);
nk_probe_err('lsqnonlin', 'E', 'bad_fun_err',  1, @() lsqnonlin(12345, [1.5; 0.8]));

%% ========================================================================
%% lsqcurvefit
%% ========================================================================
mdl_cf = @(p, td) p(1) * exp(-p(2) * td) + p(3);
y_cf = mdl_cf([3.0; 1.5; 0.5], t_lsq);
nk_probe('lsqcurvefit', 'A', 'unbounded_fit', 2, @() lsqcurvefit(mdl_cf, [2.0; 1.0; 0.2], t_lsq, y_cf, [], [], opt_cf_tr), 1e-5);
nk_probe('lsqcurvefit', 'A', 'bounded_fit',   2, @() lsqcurvefit(mdl_cf, [2.0; 1.0; 0.2], t_lsq, y_cf, [0.0; 0.0; 0.0], [2.5; 5.0; 2.0], opt_cf_tr), 1e-5);
nk_probe('lsqcurvefit', 'B', 'alg_lev_marq',  2, @() lsqcurvefit(mdl_cf, [2.2; 1.1; 0.3], t_lsq, y_cf, [], [], opt_cf_lm), 1e-5);
nk_probe('lsqcurvefit', 'C', 'nout7_jac_box', 1, @() h_lsqcurvefit_7_box(mdl_cf, [2.5; 1.2; 0.4], t_lsq, y_cf, opt_cf_tr), 1e-4);
nk_probe_err('lsqcurvefit', 'E', 'xy_len_err', 1, @() lsqcurvefit(mdl_cf, [2.0; 1.0; 0.2], t_lsq, y_cf(1:4), [], [], opt_cf_tr));

%% ========================================================================
%% Local Objective, Constraint & Canonical Unboxing Helpers
%% ========================================================================
function out = h_unbox_opts(opts)
    out = {char(opts.SolverName), char(opts.Algorithm), char(opts.Display), double(opts.MaxIterations)};
end

function out = h_unbox_opts_grad(opts)
    out = {char(opts.SolverName), char(opts.Algorithm), char(opts.Display), logical(opts.SpecifyObjectiveGradient)};
end

function [f, g] = h_quad_with_grad(x)
    f = (x(1) - 2.0)^2 + 3.0 * (x(2) + 1.0)^2 + 0.5;
    if nargout > 1
        g = [2.0 * (x(1) - 2.0); 6.0 * (x(2) + 1.0)];
    end
end

function [c, ceq] = h_disk_nonlcon(x)
    c = x(1)^2 + x(2)^2 - 2.0; % active at [1; 1]
    ceq = [];
end

function [F, J] = h_sys_with_jac(x)
    F = [x(1)^2 + x(2) - 5.0; x(1) + x(2)^2 - 3.0];
    if nargout > 1
        J = [2.0 * x(1), 1.0; 1.0, 2.0 * x(2)];
    end
end

function out = h_fminunc_6_box(fun, x0, opts)
    [x, fval, ef, out_s, grad, hess] = fminunc(fun, x0, opts);
    out = {x, fval, logical(ef > 0), isstruct(out_s) && isfield(out_s, 'iterations'), grad, size(hess)};
end

function out = h_fmincon_5_box(fun, x0, A, b, lb, opts)
    [x, fval, ef, out_s, lam] = fmincon(fun, x0, A, b, [], [], lb, [], [], opts);
    out = {x, fval, logical(ef > 0), isstruct(out_s) && isfield(out_s, 'iterations'), lam.ineqlin, lam.lower};
end

function out = h_fsolve_5_box(fun, x0, opts)
    [x, fval, ef, out_s, jac] = fsolve(fun, x0, opts);
    out = {x, fval, logical(ef > 0), isstruct(out_s) && isfield(out_s, 'iterations'), full(jac)};
end

function out = h_linprog_5_box(f, A, b, lb, opts)
    [x, fval, ef, out_s, lam] = linprog(f, A, b, [], [], lb, [], opts);
    out = {x, fval, logical(ef > 0), isstruct(out_s) && isfield(out_s, 'iterations'), lam.ineqlin, lam.lower};
end

function out = h_quadprog_5_box(H, f, A, b, lb, opts)
    [x, fval, ef, out_s, lam] = quadprog(H, f, A, b, [], [], lb, [], [], opts);
    out = {x, fval, logical(ef > 0), isstruct(out_s) && isfield(out_s, 'iterations'), lam.ineqlin, lam.lower};
end

function out = h_lsqlin_6_box(C, d, lb, ub, opts)
    [x, resnorm, residual, ef, out_s, lam] = lsqlin(C, d, [], [], [], [], lb, ub, [], opts);
    out = {x, resnorm, residual, logical(ef > 0), isstruct(out_s) && isfield(out_s, 'iterations'), lam.lower, lam.upper};
end

function out = h_lsqnonlin_7_box(fun, x0, opts)
    [x, resnorm, residual, ef, out_s, lam, jac] = lsqnonlin(fun, x0, [], [], opts);
    out = {x, resnorm, residual, logical(ef > 0), isstruct(out_s) && isfield(out_s, 'iterations'), isstruct(lam), full(jac)};
end

function out = h_lsqcurvefit_7_box(fun, x0, td, yd, opts)
    [x, resnorm, residual, ef, out_s, lam, jac] = lsqcurvefit(fun, x0, td, yd, [], [], opts);
    out = {x, resnorm, residual, logical(ef > 0), isstruct(out_s) && isfield(out_s, 'iterations'), isstruct(lam), full(jac)};
end
