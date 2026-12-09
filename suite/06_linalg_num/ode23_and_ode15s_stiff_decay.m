% @tol: 1e-5
% @tags: ode23, ode15s, odeset, stiff-ode, expm
% Coupled linear ODE system y' = A*y solved via ode23 vs exact expm(A*t)*y0, plus stiff
% 2-mode decay system solved via ode15s on [0, 2] against exact [exp(-t), sin(t)].

opts = odeset('RelTol', 1e-8, 'AbsTol', 1e-10);
t_grid = [0.0, 0.5, 1.0, 1.5, 2.0];

% 1) Coupled 3D damped oscillatory linear system y' = A*y with ode23:
A = [
    -0.5,  1.2,  0.0;
    -1.2, -0.5,  0.3;
     0.0, -0.3, -0.8
];
y0_lin = [1.0; -0.5; 0.8];

[T23_g, Y23_g] = ode23(@(t, y) A * y, t_grid, y0_lin, opts);
[T23_f, Y23_f] = ode23(@(t, y) A * y, [0.0, 2.0], y0_lin, opts);

Y23_exact_g = zeros(numel(t_grid), 3);
for k = 1:numel(t_grid)
    Y23_exact_g(k, :) = (expm(A * t_grid(k)) * y0_lin)';
end

% 2) Stiff 2-mode system: y1' = -y1, y2' = -500*(y2 - sin(t)) + cos(t), y(0) = [1; 0]
% Exact solution: y1(t) = exp(-t), y2(t) = sin(t)
stiff_rhs = @(t, y) [
    -y(1);
    -500.0 * (y(2) - sin(t)) + cos(t)
];
y0_stiff = [1.0; 0.0];

[T15_f, Y15_f] = ode15s(stiff_rhs, [0.0, 2.0], y0_stiff, opts);
[T15_g, Y15_g] = ode15s(stiff_rhs, t_grid, y0_stiff, opts);

Y15_exact_f = [exp(-T15_f), sin(T15_f)];
Y15_exact_g = [exp(-t_grid(:)), sin(t_grid(:))];

err_ode23_grid = max(max(abs(Y23_g - Y23_exact_g)));
err_ode23_end = norm(Y23_f(end, :)' - expm(A * 2.0) * y0_lin);
err_ode15s_traj = max(max(abs(Y15_f - Y15_exact_f)));
err_ode15s_grid = max(max(abs(Y15_g - Y15_exact_g)));

out_t_grid = T23_g(:)';
out_ode23_grid = Y23_g;
out_ode23_end = Y23_f(end, :);
out_ode15s_grid = Y15_g;
out_ode15s_end = Y15_f(end, :);
out_inv_ok = [ ...
    isequal(T23_g(:), t_grid(:)), ...
    isequal(T15_g(:), t_grid(:)), ...
    abs(T23_f(end) - 2.0) < 1e-14, ...
    abs(T15_f(end) - 2.0) < 1e-14, ...
    err_ode23_grid < 1e-6, ...
    err_ode23_end < 1e-6, ...
    err_ode15s_traj < 1e-6, ...
    err_ode15s_grid < 1e-6, ...
    numel(T15_f) < 400 ...
];
