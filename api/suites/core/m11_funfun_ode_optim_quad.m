% SPDX-License-Identifier: 0BSD
% 5-Axis MATLAB R2025b API conformance suite: Quadrature, root-finding, optimization & ODEs.
% Functions: trapz, cumtrapz, integral, integral2, quadgk,
%            fzero, fminbnd, fminsearch, lsqnonneg, optimset, optimget,
%            odeset, odeget, ode45, ode23, ode113, ode15s, ode23s, deval.

F = nk_api_fixtures();

x_row5 = [0.0, 0.25, 0.75, 1.5, 2.0];
x_col3 = [0.0; 0.5; 1.5];
x_row4 = [0.0, 0.5, 1.5, 3.0];

% Well-conditioned NNLS fixture with strictly active non-negativity constraint on x(2):
C_nnls = [ 2.0,  0.2,  0.1;
           0.1,  2.0, -0.2;
          -0.1,  0.3,  2.0;
           1.0,  0.5,  1.0];
d_nnls = [3.0; -2.5; 4.0; 2.0];

% Smooth & stiff deterministic ODE systems with exact closed-form trajectories:
% 1) 2D simple harmonic oscillator y' = [y2; -y1], y(0.2) = [sin(0.2); cos(0.2)]
sho_rhs = @(t, y) [y(2); -y(1)];
t0_sho  = 0.2;
y0_sho  = [sin(t0_sho); cos(t0_sho)];
tspan3  = [0.0, 0.5, 1.0];
tspan_ev = [0.2, 2.0, 4.0];

% 2) Decoupled linear decay + forcing y' = A*y + [1; -0.5] for stiff & Jacobian tests:
A_stiff = [-15.0,  1.0;
             0.5, -2.0];
stiff_rhs = @(t, y) A_stiff * y + [exp(-t); 0.5];
y0_stiff  = [1.0; -0.5];

ode_tight    = odeset('RelTol', 1e-9, 'AbsTol', 1e-12);
ode_ev_non   = odeset('RelTol', 1e-9, 'AbsTol', 1e-12, 'Events', @h_ev_nonterm);
ode_ev_term  = odeset('RelTol', 1e-9, 'AbsTol', 1e-12, 'Events', @h_ev_falling_term);
ode_jac_mat  = odeset('RelTol', 1e-8, 'AbsTol', 1e-11, 'Jacobian', A_stiff);
ode_jac_fn   = odeset('RelTol', 1e-8, 'AbsTol', 1e-11, 'Jacobian', @(~, ~) A_stiff);
ode_mass_mat = odeset('RelTol', 1e-8, 'AbsTol', 1e-11, 'Mass', [2.0, 0.0; 0.0, 0.5]);

sol_sho45 = ode45(sho_rhs, [0.0, 1.0], [0.0; 1.0], ode_tight);

%% ========================================================================
%% 1. trapz & 2. cumtrapz
%% ========================================================================
nk_probe('trapz', 'A', 'row_unit',     1, @() trapz(F.row), 1e-11);
nk_probe('trapz', 'A', 'col_unit',     1, @() trapz(F.col), 1e-11);
nk_probe('trapz', 'A', 'mat_default',  1, @() trapz(F.mat), 1e-11);
nk_probe('trapz', 'A', 'nonunif_xy',   1, @() trapz(x_row5, F.row), 1e-11);
nk_probe('trapz', 'A', 'scalar_dx',    1, @() trapz(0.5, F.row), 1e-11);
nk_probe('trapz', 'A', 'mat_dim2',     1, @() trapz(F.mat, 2), 1e-11);
nk_probe('trapz', 'A', 'xy_mat_dim1',  1, @() trapz(x_col3, F.mat, 1), 1e-11);
nk_probe('trapz', 'A', 'xy_mat_dim2',  1, @() trapz(x_row4, F.mat, 2), 1e-11);
nk_probe('trapz', 'A', 'nd3_dim3',     1, @() trapz(F.nd3, 3), 1e-11);
nk_probe('trapz', 'D', 'complex_row',  1, @() trapz(F.cplx_row), 1e-11);
nk_probe('trapz', 'D', 'single_row',   1, @() trapz(F.sng_row), 1e-5);
nk_probe('trapz', 'D', 'empty_03',     1, @() trapz(F.e03), 1e-11);
nk_probe_err('trapz', 'E', 'no_args',  1, @() trapz());
nk_probe_err('trapz', 'E', 'x_len_mm', 1, @() trapz([0.0, 1.0], F.row));

nk_probe('cumtrapz', 'A', 'row_unit',     1, @() cumtrapz(F.row), 1e-11);
nk_probe('cumtrapz', 'A', 'col_unit',     1, @() cumtrapz(F.col), 1e-11);
nk_probe('cumtrapz', 'A', 'mat_default',  1, @() cumtrapz(F.mat), 1e-11);
nk_probe('cumtrapz', 'A', 'nonunif_xy',   1, @() cumtrapz(x_row5, F.row), 1e-11);
nk_probe('cumtrapz', 'A', 'scalar_dx',    1, @() cumtrapz(0.5, F.row), 1e-11);
nk_probe('cumtrapz', 'A', 'mat_dim2',     1, @() cumtrapz(F.mat, 2), 1e-11);
nk_probe('cumtrapz', 'A', 'xy_mat_dim2',  1, @() cumtrapz(x_row4, F.mat, 2), 1e-11);
nk_probe('cumtrapz', 'D', 'complex_row',  1, @() cumtrapz(F.cplx_row), 1e-11);
nk_probe('cumtrapz', 'D', 'single_row',   1, @() cumtrapz(F.sng_row), 1e-5);
nk_probe('cumtrapz', 'D', 'empty_03',     1, @() cumtrapz(F.e03), 1e-11);
nk_probe_err('cumtrapz', 'E', 'no_args',  1, @() cumtrapz());
nk_probe_err('cumtrapz', 'E', 'x_len_mm', 1, @() cumtrapz([0.0, 1.0], F.row));

%% ========================================================================
%% 3. integral, 4. integral2, 5. quadgk
%% ========================================================================
nk_probe('integral', 'A', 'gauss_finite',  1, @() integral(@(x) exp(-x.^2), 0.0, 1.5), 1e-9);
nk_probe('integral', 'A', 'reversed_lim',  1, @() integral(@(x) x.^2, 2.0, 0.0), 1e-9);
nk_probe('integral', 'A', 'semi_infinite', 1, @() integral(@(x) exp(-2.0 * x), 0.0, Inf), 1e-8);
nk_probe('integral', 'B', 'rel_abs_tol',   1, @() integral(@(x) sin(x).^2, 0.0, pi, 'RelTol', 1e-11, 'AbsTol', 1e-13), 1e-10);
nk_probe('integral', 'B', 'array_valued',  1, @() integral(@(x) [sin(x), cos(x), x.^2], 0.0, 1.0, 'ArrayValued', true), 1e-9);
nk_probe('integral', 'B', 'waypoints_kink',1, @() integral(@(x) abs(x - 0.5), 0.0, 1.5, 'Waypoints', 0.5), 1e-9);
nk_probe('integral', 'D', 'cplx_contour',  1, @() integral(@(z) 2.0 * z, 0.0, 1.0 + 1.0i, 'Waypoints', [1.0, 1.0 + 0.5i]), 1e-9);
nk_probe_err('integral', 'E', 'two_args',  1, @() integral(@sin, 0.0));
nk_probe_err('integral', 'E', 'bad_nv',    1, @() integral(@sin, 0.0, 1.0, 'BadOption', 1));

nk_probe('integral2', 'A', 'rect_domain',   1, @() integral2(@(x, y) x.^2 + y, 0.0, 1.0, 0.0, 2.0), 1e-8);
nk_probe('integral2', 'A', 'tri_var_ymax',  1, @() integral2(@(x, y) x + y, 0.0, 1.0, 0.0, @(x) 1.0 - x), 1e-8);
nk_probe('integral2', 'B', 'method_tiled',  1, @() integral2(@(x, y) sin(x) .* cos(y), 0.0, 1.0, 0.0, 1.0, 'Method', 'tiled'), 1e-8);
nk_probe('integral2', 'B', 'method_iter',   1, @() integral2(@(x, y) sin(x) .* cos(y), 0.0, 1.0, 0.0, 1.0, 'Method', 'iterated'), 1e-8);
nk_probe('integral2', 'B', 'tols_nv',       1, @() integral2(@(x, y) x .* y, 0.0, 2.0, 0.0, 3.0, 'RelTol', 1e-10, 'AbsTol', 1e-12), 1e-9);
nk_probe_err('integral2', 'E', 'four_args', 1, @() integral2(@(x, y) x + y, 0.0, 1.0, 0.0));
nk_probe_err('integral2', 'E', 'bad_meth',  1, @() integral2(@(x, y) x + y, 0.0, 1.0, 0.0, 1.0, 'Method', 'badmethod'));

nk_probe('quadgk', 'A', 'osc_finite',      1, @() quadgk(@(x) exp(-x.^2) .* cos(2.0 * x), 0.0, 3.0), 1e-9);
nk_probe('quadgk', 'A', 'semi_infinite',   1, @() quadgk(@(x) 1.0 ./ (1.0 + x.^2), 0.0, Inf), 1e-8);
nk_probe('quadgk', 'B', 'waypoints_tols',  1, @() quadgk(@(x) abs(x - 1.0), 0.0, 2.0, 'Waypoints', 1.0, 'RelTol', 1e-10, 'AbsTol', 1e-12), 1e-9);
nk_probe('quadgk', 'C', 'two_out_errbnd',  2, @() quadgk(@(x) sin(x), 0.0, pi, 'RelTol', 1e-10, 'AbsTol', 1e-12), 1e-7);
nk_probe_err('quadgk', 'E', 'two_args',    1, @() quadgk(@sin, 0.0));
nk_probe_err('quadgk', 'E', 'bad_nv',      1, @() quadgk(@sin, 0.0, 1.0, 'BadOption', 1));

%% ========================================================================
%% 6. fzero, 7. fminbnd, 8. fminsearch, 9. lsqnonneg
%% ========================================================================
nk_probe('fzero', 'A', 'x0_dottie',       1, @() fzero(@(x) cos(x) - x, 0.7), 1e-7);
nk_probe('fzero', 'A', 'bracket_wallis',  1, @() fzero(@(x) x.^3 - 2.0 * x - 5.0, [2.0, 3.0]), 1e-7);
nk_probe('fzero', 'B', 'optimset_tolx',   1, @() fzero(@(x) x.^2 - 2.0, [1.0, 2.0], optimset('TolX', 1e-12)), 1e-10);
nk_probe('fzero', 'C', 'two_out_fval',    2, @() fzero(@(x) x.^2 - 2.0, [1.0, 2.0], optimset('TolX', 1e-12)), 1e-9);
nk_probe('fzero', 'C', 'three_out_flag',  3, @() fzero(@(x) x.^2 - 2.0, [1.0, 2.0], optimset('TolX', 1e-12)), 1e-9);
nk_probe_err('fzero', 'E', 'same_sign_iv', 1, @() fzero(@(x) x.^2 + 1.0, [-1.0, 2.0]));
nk_probe_err('fzero', 'E', 'one_arg',      1, @() fzero(@sin));

nk_probe('fminbnd', 'A', 'quad_1out',     1, @() fminbnd(@(x) (x - 1.25).^2 + 0.5, -1.0, 4.0), 1e-5);
nk_probe('fminbnd', 'B', 'quart_tolx',    1, @() fminbnd(@(x) (x - 1.25).^4 + 0.5 * (x - 1.25).^2 - 3.0, -1.0, 4.0, optimset('TolX', 1e-10)), 1e-6);
nk_probe('fminbnd', 'C', 'two_out',       2, @() fminbnd(@(x) (x - 1.25).^2 + 0.5, -1.0, 4.0, optimset('TolX', 1e-10)), 1e-6);
nk_probe('fminbnd', 'C', 'three_out',     3, @() fminbnd(@(x) (x - 1.25).^2 + 0.5, -1.0, 4.0, optimset('TolX', 1e-10)), 1e-6);
nk_probe_err('fminbnd', 'E', 'two_args',  1, @() fminbnd(@sin, 0.0));

nk_probe('fminsearch', 'A', 'scalar_1d',  1, @() fminsearch(@(x) (x - 2.5).^2 + 1.0, 0.0, optimset('TolX', 1e-9, 'TolFun', 1e-9)), 1e-5);
nk_probe('fminsearch', 'A', 'row_2d',     1, @() fminsearch(@(v) (v(1) - 1.5).^2 + 4.0 * (v(2) + 0.5).^2 + 2.0, [0.0, 0.0], optimset('TolX', 1e-9, 'TolFun', 1e-9)), 1e-5);
nk_probe('fminsearch', 'D', 'col_2d',     1, @() fminsearch(@(v) (v(1) + 1.0).^2 + 2.0 * (v(2) - 2.0).^2, [0.0; 0.0], optimset('TolX', 1e-9, 'TolFun', 1e-9)), 1e-5);
nk_probe('fminsearch', 'C', 'two_out',    2, @() fminsearch(@(x) (x - 2.5).^2 + 1.0, 0.0, optimset('TolX', 1e-9, 'TolFun', 1e-9)), 1e-5);
nk_probe('fminsearch', 'C', 'three_out',  3, @() fminsearch(@(x) (x - 2.5).^2 + 1.0, 0.0, optimset('TolX', 1e-9, 'TolFun', 1e-9)), 1e-5);
nk_probe_err('fminsearch', 'E', 'one_arg', 1, @() fminsearch(@sin));

nk_probe('lsqnonneg', 'A', 'nnls_1out',     1, @() lsqnonneg(C_nnls, d_nnls), 1e-9);
nk_probe('lsqnonneg', 'B', 'nnls_opts',     1, @() lsqnonneg(C_nnls, d_nnls, optimset('TolX', 1e-12)), 1e-9);
nk_probe('lsqnonneg', 'C', 'nnls_2out',     2, @() lsqnonneg(C_nnls, d_nnls), 1e-9);
nk_probe('lsqnonneg', 'C', 'nnls_3out',     3, @() lsqnonneg(C_nnls, d_nnls), 1e-9);
nk_probe_err('lsqnonneg', 'E', 'one_arg',   1, @() lsqnonneg(C_nnls));
nk_probe_err('lsqnonneg', 'E', 'row_mm',    1, @() lsqnonneg(C_nnls, [1.0; 2.0]));

%% ========================================================================
%% 10. optimset & 11. optimget, 12. odeset & 13. odeget
%% ========================================================================
nk_probe('optimset', 'A', 'empty_0arg',     1, @() h_optim_fields(optimset()), 1e-11);
nk_probe('optimset', 'B', 'nv_pairs',       2, @() h_optim_nv(), 1e-11);
nk_probe('optimset', 'B', 'merge_update',   1, @() h_optim_merge(), 1e-11);
nk_probe('optimset', 'B', 'solver_fzero',   1, @() isstruct(optimset('fzero')) && ~isempty(optimget(optimset('fzero'), 'TolX')), 1e-11);
nk_probe_err('optimset', 'E', 'bad_name',   1, @() optimset('NotAnOptimFieldXYZ', 1));

nk_probe('optimget', 'A', 'get_set_val',    1, @() optimget(optimset('TolX', 1e-8), 'TolX'), 1e-11);
nk_probe('optimget', 'A', 'get_default_fb', 1, @() optimget(optimset('TolX', 1e-8), 'MaxIter', 333), 1e-11);
nk_probe('optimget', 'B', 'get_override',   1, @() optimget(optimset('MaxIter', 120), 'MaxIter', 333), 1e-11);
nk_probe_err('optimget', 'E', 'one_arg',    1, @() optimget(optimset()));

nk_probe('odeset', 'A', 'empty_0arg',       1, @() h_ode_fields(odeset()), 1e-11);
nk_probe('odeset', 'B', 'nv_pairs',         2, @() h_ode_nv(), 1e-11);
nk_probe('odeset', 'B', 'merge_vec_abstol', 1, @() h_ode_merge(), 1e-11);
nk_probe_err('odeset', 'E', 'bad_name',     1, @() odeset('NotAnOdeFieldXYZ', 1));

nk_probe('odeget', 'A', 'get_reltol',       1, @() odeget(odeset('RelTol', 1e-7), 'RelTol'), 1e-11);
nk_probe('odeget', 'A', 'get_default_fb',   1, @() odeget(odeset('RelTol', 1e-7), 'MaxStep', 0.25), 1e-11);
nk_probe('odeget', 'B', 'get_str_name',     1, @() odeget(odeset('MaxOrder', 4), "MaxOrder", 5), 1e-11);
nk_probe_err('odeget', 'E', 'bad_name',     1, @() odeget(odeset(), 'NotAnOdeFieldXYZ'));

%% ========================================================================
%% 14..19. ODE Solvers (ode45, ode23, ode113, ode15s, ode23s) & deval
%% ========================================================================
% ode45
nk_probe('ode45', 'A', 'fixed_tspan_2out', 2, @() ode45(sho_rhs, tspan3, [0.0; 1.0], ode_tight), 1e-6);
nk_probe('ode45', 'A', 'reverse_tspan',    2, @() ode45(sho_rhs, [1.0, 0.5, 0.0], [sin(1.0); cos(1.0)], ode_tight), 1e-6);
nk_probe('ode45', 'B', 'mass_matrix',      2, @() ode45(@(t, y) [-2.0 * y(1); -0.5 * y(2)], tspan3, [1.0; 2.0], ode_mass_mat), 1e-5);
nk_probe('ode45', 'C', 'sol_1out_deval',   1, @() deval(ode45(sho_rhs, [0.0, 1.0], [0.0; 1.0], ode_tight), [0.25, 0.75]), 1e-6);
nk_probe('ode45', 'C', 'events_5out_non',  5, @() ode45(sho_rhs, tspan_ev, y0_sho, ode_ev_non), 1e-6);
nk_probe('ode45', 'C', 'events_5out_term', 5, @() ode45(sho_rhs, tspan_ev, y0_sho, ode_ev_term), 1e-6);
nk_probe_err('ode45', 'E', 'two_args',     2, @() ode45(sho_rhs, [0.0, 1.0]));
nk_probe_err('ode45', 'E', 'tspan_len1',   2, @() ode45(sho_rhs, 0.0, [0.0; 1.0]));

% ode23
nk_probe('ode23', 'A', 'fixed_tspan_2out', 2, @() ode23(sho_rhs, tspan3, [0.0; 1.0], ode_tight), 1e-5);
nk_probe('ode23', 'A', 'reverse_tspan',    2, @() ode23(sho_rhs, [1.0, 0.5, 0.0], [sin(1.0); cos(1.0)], ode_tight), 1e-5);
nk_probe('ode23', 'C', 'sol_1out_deval',   1, @() deval(ode23(sho_rhs, [0.0, 1.0], [0.0; 1.0], ode_tight), [0.25, 0.75]), 1e-5);
nk_probe('ode23', 'C', 'events_5out_non',  5, @() ode23(sho_rhs, tspan_ev, y0_sho, ode_ev_non), 1e-5);
nk_probe_err('ode23', 'E', 'two_args',     2, @() ode23(sho_rhs, [0.0, 1.0]));
nk_probe_err('ode23', 'E', 'tspan_len1',   2, @() ode23(sho_rhs, 0.0, [0.0; 1.0]));

% ode113
nk_probe('ode113', 'A', 'fixed_tspan_2out', 2, @() ode113(sho_rhs, tspan3, [0.0; 1.0], ode_tight), 1e-6);
nk_probe('ode113', 'C', 'sol_1out_deval',   1, @() deval(ode113(sho_rhs, [0.0, 1.0], [0.0; 1.0], ode_tight), [0.25, 0.75]), 1e-6);
nk_probe('ode113', 'C', 'events_5out_non',  5, @() ode113(sho_rhs, tspan_ev, y0_sho, ode_ev_non), 1e-6);
nk_probe_err('ode113', 'E', 'two_args',     2, @() ode113(sho_rhs, [0.0, 1.0]));

% ode15s
nk_probe('ode15s', 'A', 'stiff_2out',       2, @() ode15s(stiff_rhs, tspan3, y0_stiff, ode_tight), 1e-5);
nk_probe('ode15s', 'B', 'const_jac_2out',   2, @() ode15s(stiff_rhs, tspan3, y0_stiff, ode_jac_mat), 1e-5);
nk_probe('ode15s', 'B', 'bdf_on_2out',      2, @() ode15s(stiff_rhs, tspan3, y0_stiff, odeset(ode_tight, 'BDF', 'on', 'MaxOrder', 3)), 1e-5);
nk_probe('ode15s', 'C', 'sol_1out_deval',   1, @() deval(ode15s(stiff_rhs, [0.0, 1.0], y0_stiff, ode_tight), [0.25, 0.75]), 1e-5);
nk_probe('ode15s', 'C', 'events_5out_term', 5, @() ode15s(sho_rhs, tspan_ev, y0_sho, ode_ev_term), 1e-5);
nk_probe_err('ode15s', 'E', 'two_args',     2, @() ode15s(stiff_rhs, [0.0, 1.0]));

% ode23s
nk_probe('ode23s', 'A', 'stiff_2out',       2, @() ode23s(stiff_rhs, tspan3, y0_stiff, ode_jac_fn), 1e-4);
nk_probe('ode23s', 'B', 'const_jac_2out',   2, @() ode23s(stiff_rhs, tspan3, y0_stiff, ode_jac_mat), 1e-4);
nk_probe('ode23s', 'C', 'sol_1out_deval',   1, @() deval(ode23s(stiff_rhs, [0.0, 1.0], y0_stiff, ode_jac_mat), [0.25, 0.75]), 1e-4);
nk_probe_err('ode23s', 'E', 'two_args',     2, @() ode23s(stiff_rhs, [0.0, 1.0]));

% deval
nk_probe('deval', 'A', 'vec_tq_1out',       1, @() deval(sol_sho45, [0.0, 0.25, 0.5, 0.75, 1.0]), 1e-6);
nk_probe('deval', 'A', 'comp_idx_3arg',     1, @() deval(sol_sho45, [0.25, 0.75], 2), 1e-6);
nk_probe('deval', 'A', 'reversed_sol_arg',  1, @() deval([0.25, 0.75], sol_sho45), 1e-6);
nk_probe('deval', 'C', 'val_and_deriv_2out',2, @() deval(sol_sho45, [0.25, 0.75]), 1e-5);
nk_probe_err('deval', 'E', 'no_args',       1, @() deval());
nk_probe_err('deval', 'E', 'outside_range', 1, @() deval(sol_sho45, 5.0));

%% ========================================================================
%% Local Helpers & ODE Event Callbacks
%% ========================================================================

function [value, isterminal, direction] = h_ev_nonterm(~, y)
    value = y(1);
    isterminal = 0;
    direction = 0;
end

function [value, isterminal, direction] = h_ev_falling_term(~, y)
    value = y(1);
    isterminal = 1;
    direction = -1;
end

function ok = h_optim_fields(s)
    ok = logical([isstruct(s), isfield(s, 'TolX'), isfield(s, 'TolFun'), ...
                  isfield(s, 'MaxIter'), isfield(s, 'Display'), isempty(s.TolX)]);
end

function [nums, disp_str] = h_optim_nv()
    s = optimset('TolX', 1e-8, 'TolFun', 1e-9, 'MaxIter', 250, 'Display', 'off');
    nums = [s.TolX, s.TolFun, s.MaxIter];
    disp_str = s.Display;
end

function nums = h_optim_merge()
    s1 = optimset('TolX', 1e-6, 'MaxIter', 100);
    s2 = optimset(s1, 'TolX', 1e-11, 'MaxFunEvals', 500);
    nums = [s2.TolX, s2.MaxIter, s2.MaxFunEvals];
end

function ok = h_ode_fields(s)
    ok = logical([isstruct(s), isfield(s, 'RelTol'), isfield(s, 'AbsTol'), ...
                  isfield(s, 'MaxStep'), isfield(s, 'Events'), isempty(s.RelTol)]);
end

function [nums, bdf_str] = h_ode_nv()
    s = odeset('RelTol', 1e-8, 'AbsTol', 1e-11, 'MaxStep', 0.125, 'BDF', 'on', 'MaxOrder', 3);
    nums = [s.RelTol, s.AbsTol, s.MaxStep, s.MaxOrder];
    bdf_str = s.BDF;
end

function vec = h_ode_merge()
    s1 = odeset('RelTol', 1e-5, 'MaxStep', 0.5);
    s2 = odeset(s1, 'RelTol', 1e-9, 'AbsTol', [1e-10, 1e-12]);
    vec = [s2.RelTol, s2.MaxStep, s2.AbsTol];
end
