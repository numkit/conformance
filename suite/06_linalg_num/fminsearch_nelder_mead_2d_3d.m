% @tol: 1e-4
% @tags: fminsearch, optimset, nelder-mead, rosenbrock, optimization
% Derivative-free Nelder-Mead simplex optimization via core fminsearch + optimset on
% 2D Rosenbrock banana valley from [-1.2, 1.0] and a 3D coupled strictly convex bowl.

opts = optimset('TolX', 1e-9, 'TolFun', 1e-9, 'MaxFunEvals', 6000, 'MaxIter', 4000);

% 1) Classic 2D Rosenbrock function: unique global minimum at [1, 1] with fval = 0
rosen = @(x) (1.0 - x(1))^2 + 100.0 * (x(2) - x(1)^2)^2;
[x_ros, fval_ros, flag_ros] = fminsearch(rosen, [-1.2, 1.0], opts);

% 2) 3D coupled convex quadratic-quartic bowl: unique minimum at [1.5, -2.0, 0.75], fval = -4.5
x_star = [1.5, -2.0, 0.75];
bowl3d = @(x) 2.0 * (x(1) - 1.5)^2 + 3.0 * (x(2) + 2.0)^2 + 1.5 * (x(3) - 0.75)^2 ...
    + (x(1) - 1.5) * (x(2) + 2.0) - 0.8 * (x(2) + 2.0) * (x(3) - 0.75) ...
    + 0.25 * ((x(1) - 1.5)^2 + (x(2) + 2.0)^2 + (x(3) - 0.75)^2)^2 - 4.5;
[x_bowl, fval_bowl, flag_bowl] = fminsearch(bowl3d, [0.0, 0.0, 0.0], opts);

out_x_rosen = x_ros;
out_fval_rosen = fval_ros;
out_flag_rosen = flag_ros;

out_x_bowl = x_bowl;
out_fval_bowl = fval_bowl;
out_flag_bowl = flag_bowl;

out_inv_ok = [ ...
    flag_ros == 1, ...
    fval_ros < 1e-14, ...
    norm(x_ros - [1.0, 1.0]) < 1e-7, ...
    flag_bowl == 1, ...
    abs(fval_bowl - (-4.5)) < 1e-13, ...
    norm(x_bowl - x_star) < 1e-7 ...
];
