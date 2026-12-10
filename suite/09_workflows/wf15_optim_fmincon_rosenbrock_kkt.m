% SPDX-License-Identifier: 0BSD
% @bench: true
% @tol: 1e-4
% @tags: workflow, optim, fminunc, fmincon, optimoptions, kkt, rosenbrock
% Unconstrained quasi-Newton (`fminunc`) and nonlinearly constrained SQP /
% interior-point (`fmincon`) optimization of Rosenbrock's valley with analytical
% gradients and first-order KKT Lagrangian stationarity verification.

% 1. Unconstrained Rosenbrock minimization -> unique global minimizer [1; 1]
opts_unc = optimoptions('fminunc', 'Display', 'off', 'Algorithm', 'quasi-newton', ...
    'SpecifyObjectiveGradient', true, 'OptimalityTolerance', 1e-10);
[x_unc, f_unc, ef_unc] = fminunc(@rosen_fg, [-1.2; 1.0], opts_unc);

out_x_unc    = x_unc;
out_f_unc    = f_unc;
out_unc_conv = ef_unc > 0;

% 2. Constrained Rosenbrock inside unit disc x1^2 + x2^2 <= 1.0 (excludes [1; 1]!)
%    At the constrained optimum, x1^2 + x2^2 == 1 is strictly active and
%    grad_f(x*) + lambda_c * [2*x1*; 2*x2*] == [0; 0].
opts_sqp = optimoptions('fmincon', 'Display', 'off', 'Algorithm', 'sqp', ...
    'SpecifyObjectiveGradient', true, 'SpecifyConstraintGradient', true, ...
    'OptimalityTolerance', 1e-9, 'ConstraintTolerance', 1e-10);
[x_sqp, f_sqp, ef_sqp, ~, lam_sqp] = fmincon(@rosen_fg, [0.5; 0.5], ...
    [], [], [], [], [-1.5; -1.5], [1.5; 1.5], @unit_disc_con, opts_sqp);

opts_ip = optimoptions('fmincon', 'Display', 'off', 'Algorithm', 'interior-point', ...
    'SpecifyObjectiveGradient', true, 'SpecifyConstraintGradient', true, ...
    'OptimalityTolerance', 1e-9);
[x_ip, f_ip, ef_ip] = fmincon(@rosen_fg, [0.5; 0.5], ...
    [], [], [], [], [-1.5; -1.5], [1.5; 1.5], @unit_disc_con, opts_ip);

[~, grad_f_star] = rosen_fg(x_sqp);
kkt_stationarity = grad_f_star + lam_sqp.ineqnonlin(1) * (2.0 * x_sqp);

out_x_sqp          = x_sqp;
out_f_sqp          = f_sqp;
out_disc_active    = abs(sum(x_sqp.^2) - 1.0);
out_lam_pos        = lam_sqp.ineqnonlin(1) > 0;
out_kkt_res        = norm(kkt_stationarity);
out_sqp_vs_ip_diff = norm(x_sqp - x_ip);

function [f, g] = rosen_fg(x)
    x1 = x(1);
    x2 = x(2);
    f = 100.0 * (x2 - x1^2)^2 + (1.0 - x1)^2;
    if nargout > 1
        g = [-400.0 * x1 * (x2 - x1^2) - 2.0 * (1.0 - x1);
              200.0 * (x2 - x1^2)];
    end
end

function [c, ceq, gc, gceq] = unit_disc_con(x)
    c = x(1)^2 + x(2)^2 - 1.0;
    ceq = [];
    if nargout > 2
        gc = [2.0 * x(1); 2.0 * x(2)];
        gceq = [];
    end
end
