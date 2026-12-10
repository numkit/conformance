% SPDX-License-Identifier: 0BSD
% Clean-room 5-Axis MATLAB R2025b API conformance probes:
% CAS 02 — Equation/ODE Solvers, Integral Transforms, Symbolic LinAlg, Vector Calculus & Special Functions (25 fns).

% Symbolic variable fixtures
x = sym('x');
y = sym('y');
z = sym('z');
t = sym('t');
s = sym('s');
w = sym('w');
n = sym('n');
z_tr = sym('z_tr');

%% ========================================================================
%% solve & dsolve
%% ========================================================================
nk_probe('solve', 'A', 'quad_sorted_roots', 1, @() sort(double(solve(x^2 - 5 * x + 6 == 0, x))));
nk_probe('solve', 'A', 'expr_implicit_eq0', 1, @() sort(double(solve(x^2 - 9, x))));
nk_probe('solve', 'A', 'lin_sys_struct',    1, @() h_solve_struct_xy([x + y == 5, 2 * x - y == 4], [x, y]));
nk_probe('solve', 'B', 'nv_real_true',      1, @() double(solve(x^3 - 8 == 0, x, 'Real', true)));
nk_probe('solve', 'B', 'nv_maxdegree_3',    1, @() sort(double(solve(x^3 - 6 * x^2 + 11 * x - 6 == 0, x, 'MaxDegree', 3))));
nk_probe('solve', 'C', 'nout2_multi_vars',  2, @() h_solve_nout2_xy([x + 2 * y == 7, 3 * x - y == 7], [x, y]));
nk_probe_err('solve', 'E', 'bad_nv_key',    1, @() solve(x - 1 == 0, x, '__BadOpt__', true));

nk_probe('dsolve', 'A', 'ode1_ivp_decay',   1, @() h_dsolve_ivp1());
nk_probe('dsolve', 'A', 'ode1_general_res', 1, @() h_dsolve_general_residual());
nk_probe('dsolve', 'A', 'ode2_harmonic_ic', 1, @() h_dsolve_ivp2());
nk_probe('dsolve', 'D', 'coupled_sys_ivp',  1, @() h_dsolve_coupled_sys());
nk_probe_err('dsolve', 'E', 'non_ode_err',  1, @() dsolve(x + 1 == 0));

%% ========================================================================
%% laplace, ilaplace, fourier, ifourier, ztrans, iztrans
%% ========================================================================
nk_probe('laplace', 'A', 'exp_decay_3arg',  1, @() h_sym_eval(laplace(exp(-3 * t), t, s), s, [1.0, 2.0, 5.0]));
nk_probe('laplace', 'A', 'sin_1arg_def',    1, @() h_sym_eval(laplace(sin(2 * t)), sym('s'), [1.0, 3.0]));
nk_probe('laplace', 'D', 'poly_t_vec',      1, @() h_sym_eval(laplace([sym(1), t, t^2], t, s), s, 2.0));
nk_probe_err('laplace', 'E', 'arg0_err',    1, @() laplace());

nk_probe('ilaplace', 'A', 'first_ord_pole', 1, @() h_sym_eval(ilaplace(1 / (s + 2), s, t), t, [0.5, 1.0, 2.0]));
nk_probe('ilaplace', 'A', 'damped_cos_1arg', 1, @() h_sym_eval(ilaplace((s + 1) / ((s + 1)^2 + 4)), sym('t'), [0.5, 1.5]));
nk_probe('ilaplace', 'D', 'repeated_pole',  1, @() h_sym_eval(ilaplace(1 / (s + 3)^2, s, t), t, [0.5, 1.0]));
nk_probe_err('ilaplace', 'E', 'arg0_err',   1, @() ilaplace());

nk_probe('fourier', 'A', 'gaussian_3arg',   1, @() h_sym_eval(fourier(exp(-t^2), t, w), w, [0.0, 1.0, 2.0]));
nk_probe('fourier', 'A', 'gaussian_1arg',   1, @() h_sym_eval(fourier(exp(-2 * x^2)), sym('w'), [0.0, 2.0]));
nk_probe('fourier', 'D', 'two_sided_exp',   1, @() h_sym_eval(fourier(exp(-abs(t)), t, w), w, [0.0, 1.0, 3.0]));
nk_probe_err('fourier', 'E', 'arg0_err',    1, @() fourier());

nk_probe('ifourier', 'A', 'gaussian_3arg',  1, @() h_sym_eval(ifourier(sqrt(sym(pi)) * exp(-w^2 / 4), w, t), t, [0.0, 0.5, 1.0]));
nk_probe('ifourier', 'A', 'lorentzian',     1, @() h_sym_eval(ifourier(2 / (1 + w^2), w, t), t, [0.5, 1.5]));
nk_probe_err('ifourier', 'E', 'arg0_err',   1, @() ifourier());

nk_probe('ztrans', 'A', 'geom_seq_3arg',    1, @() h_sym_eval(ztrans((sym(1) / sym(2))^n, n, z_tr), z_tr, [2.0, 3.0, 4.0]));
nk_probe('ztrans', 'A', 'ramp_n_1arg',      1, @() h_sym_eval(ztrans(n), sym('z'), [2.0, 3.0]));
nk_probe('ztrans', 'D', 'unit_step_vec',    1, @() h_sym_eval(ztrans([sym(1), n], n, z_tr), z_tr, 3.0));
nk_probe_err('ztrans', 'E', 'arg0_err',     1, @() ztrans());

nk_probe('iztrans', 'A', 'geom_pole_3arg',  1, @() h_sym_eval(iztrans(z_tr / (z_tr - sym(1) / sym(2)), z_tr, n), n, [0, 1, 2, 3]));
nk_probe('iztrans', 'A', 'ramp_1arg_def',   1, @() h_sym_eval(iztrans(sym('z') / (sym('z') - 1)^2), sym('n'), [1, 2, 4]));
nk_probe_err('iztrans', 'E', 'arg0_err',    1, @() iztrans());

%% ========================================================================
%% charpoly & jordan
%% ========================================================================
A_mat = [2, 1, 0; 0, 3, 1; 0, 0, 4];
A_def = [2, 1, 0; 0, 2, 1; 0, 0, 2];
T_sim = [1, 2, 0; 0, 1, -1; 1, 0, 1];
A_sim = sym(T_sim) * sym(A_def) / sym(T_sim);

nk_probe('charpoly', 'A', 'numeric_coeffs', 1, @() charpoly(A_mat));
nk_probe('charpoly', 'A', 'sym_poly_in_x',  1, @() sym2poly(charpoly(sym(A_mat), x)));
nk_probe('charpoly', 'D', 'sym_1arg_vec',   1, @() double(charpoly(sym([1, 2; 3, 4]))));
nk_probe_err('charpoly', 'E', 'nonsq_err',  1, @() charpoly(sym([1, 2, 3; 4, 5, 6]), x));

nk_probe('jordan', 'A', 'defective_3x3',    1, @() double(jordan(A_sim)));
nk_probe('jordan', 'C', 'nout2_similarity', 1, @() h_jordan_2_verify(sym([4, 1; -1, 2])));
nk_probe('jordan', 'D', 'diag_sorted_eig',  1, @() sort(double(diag(jordan(sym(A_mat))))));
nk_probe_err('jordan', 'E', 'nonsq_err',    1, @() jordan(sym([1, 2, 3; 4, 5, 6])));

%% ========================================================================
%% Vector Calculus: jacobian, gradient, hessian, divergence, curl, laplacian, potential
%% ========================================================================
nk_probe('jacobian', 'A', 'vec2_vars2',     1, @() h_sym_eval(jacobian([x^2 * y; x + sin(y)], [x, y]), [x, y], [2.0, 0.0]));
nk_probe('jacobian', 'A', 'scalar_grad_row', 1, @() h_sym_eval(jacobian(x^3 + 2 * y^2 + z, [x, y, z]), [x, y, z], [1.0, 2.0, 3.0]));
nk_probe('jacobian', 'D', '1arg_default_v', 1, @() h_sym_eval(jacobian([x * y; x^2]), [x, y], [3.0, 4.0]));
nk_probe_err('jacobian', 'E', 'nonvec_var', 1, @() jacobian([x; y], [x, y; y, x]));

nk_probe('gradient', 'A', 'scalar_3d',      1, @() h_sym_eval(gradient(x^2 * y + y * z^2, [x, y, z]), [x, y, z], [2.0, -1.0, 3.0]));
nk_probe('gradient', 'D', '1arg_2d',        1, @() h_sym_eval(gradient(x^2 + 3 * y^2), [x, y], [1.5, -2.0]));
nk_probe_err('gradient', 'E', 'vec_in_err', 1, @() gradient([x, y], [x, y]));

nk_probe('hessian', 'A', 'cubic_2d',        1, @() h_sym_eval(hessian(x^3 + 2 * x * y^2 + y^3, [x, y]), [x, y], [2.0, -1.0]));
nk_probe('hessian', 'D', '1arg_3d_quad',    1, @() double(hessian(2 * x^2 - x * y + 3 * y^2 + 4 * z^2, [x, y, z])));
nk_probe_err('hessian', 'E', 'vec_in_err',  1, @() hessian([x^2, y^2], [x, y]));

V_3d = [x^2 * y, y^2 * z, z^2 * x];
nk_probe('divergence', 'A', 'field_3d',     1, @() h_sym_eval(divergence(V_3d, [x, y, z]), [x, y, z], [1.0, 2.0, 3.0]));
nk_probe('divergence', 'D', 'field_2d',     1, @() h_sym_eval(divergence([x^3, y^3], [x, y]), [x, y], [2.0, -1.0]));
nk_probe_err('divergence', 'E', 'len_err',  1, @() divergence([x, y, z], [x, y]));

nk_probe('curl', 'A', 'field_3d',           1, @() h_sym_eval(curl(V_3d, [x, y, z]), [x, y, z], [1.0, 2.0, 3.0]));
nk_probe('curl', 'D', 'irrotational_zero',  1, @() double(curl(gradient(x^2 * y * z, [x, y, z]), [x, y, z])));
nk_probe_err('curl', 'E', 'dim2_err',       1, @() curl([x, y], [x, y]));

nk_probe('laplacian', 'A', 'scalar_3d',     1, @() h_sym_eval(laplacian(x^3 + y^3 + z^3, [x, y, z]), [x, y, z], [1.0, 2.0, 3.0]));
nk_probe('laplacian', 'D', 'harmonic_zero', 1, @() double(simplify(laplacian(x^2 - y^2, [x, y]))));
nk_probe_err('laplacian', 'E', 'arg0_err',  1, @() laplacian());

V_cons = [2 * x * y, x^2 + 3 * z, 3 * y];
nk_probe('potential', 'A', 'cons_3d_norm0', 1, @() h_potential_norm(V_cons, [x, y, z], [2.0, -1.0, 4.0]));
nk_probe('potential', 'A', 'with_basept',   1, @() h_sym_eval(potential(V_cons, [x, y, z], [0, 0, 0]), [x, y, z], [2.0, -1.0, 4.0]));
nk_probe('potential', 'D', 'noncons_nan',   1, @() isnan(double(potential([-y, x, sym(0)], [x, y, z]))));
nk_probe_err('potential', 'E', 'dim_err',   1, @() potential([x, y], [x, y, z]));

%% ========================================================================
%% Orthogonal Polynomials & Special Functions:
%% chebyshevT, chebyshevU, hermiteH, laguerreL, legendreP, heaviside, dirac, zeta
%% ========================================================================
nk_probe('chebyshevT', 'A', 'sym_deg3_poly', 1, @() sym2poly(chebyshevT(3, x)));
nk_probe('chebyshevT', 'D', 'numeric_vec_n', 1, @() double(chebyshevT([0, 1, 2, 3], 0.5)));
nk_probe_err('chebyshevT', 'E', 'arg1_err',  1, @() chebyshevT(3));

nk_probe('chebyshevU', 'A', 'sym_deg3_poly', 1, @() sym2poly(chebyshevU(3, x)));
nk_probe('chebyshevU', 'D', 'numeric_vec_n', 1, @() double(chebyshevU([0, 1, 2, 3], 0.5)));
nk_probe_err('chebyshevU', 'E', 'arg1_err',  1, @() chebyshevU(3));

nk_probe('hermiteH', 'A', 'sym_deg3_poly',   1, @() sym2poly(hermiteH(3, x)));
nk_probe('hermiteH', 'D', 'numeric_vec_n',   1, @() double(hermiteH([0, 1, 2, 3], 1.5)));
nk_probe_err('hermiteH', 'E', 'arg1_err',    1, @() hermiteH(3));

nk_probe('laguerreL', 'A', 'sym_2arg_deg2',  1, @() sym2poly(laguerreL(2, x)));
nk_probe('laguerreL', 'A', 'assoc_3arg',     1, @() sym2poly(laguerreL(2, 1, x)));
nk_probe('laguerreL', 'D', 'numeric_eval',   1, @() double(laguerreL([0, 1, 2], 2.0)));
nk_probe_err('laguerreL', 'E', 'arg1_err',   1, @() laguerreL(2));

nk_probe('legendreP', 'A', 'sym_deg3_poly',  1, @() sym2poly(legendreP(3, x)));
nk_probe('legendreP', 'D', 'numeric_vec_n',  1, @() double(legendreP([0, 1, 2, 3], 0.5)));
nk_probe_err('legendreP', 'E', 'arg1_err',   1, @() legendreP(3));

nk_probe('heaviside', 'A', 'numeric_neg_0_pos', 1, @() heaviside([-2.5, 0.0, 3.5]));
nk_probe('heaviside', 'A', 'sym_subs_eval',     1, @() double(subs(heaviside(x - 1), x, [0, 1, 2])));
nk_probe('heaviside', 'D', 'laplace_step',      1, @() h_sym_eval(laplace(heaviside(t - 2), t, s), s, [1.0, 2.0]));
nk_probe_err('heaviside', 'E', 'arg0_err',      1, @() heaviside());

nk_probe('dirac', 'A', 'sifting_integral',   1, @() double(int(dirac(x - 2) * (x^3 + 1), x, 0, 5)));
nk_probe('dirac', 'A', 'deriv_1_integral',   1, @() double(int(dirac(1, x - 2) * x^3, x, 0, 5)));
nk_probe('dirac', 'D', 'numeric_off_zero',   1, @() [dirac(-1.5), isinf(dirac(0.0)), dirac(2.5)]);
nk_probe_err('dirac', 'E', 'neg_order_err',  1, @() dirac(-1, x));

nk_probe('zeta', 'A', 'even_int_exact',      1, @() double(zeta(sym([2, 4]))));
nk_probe('zeta', 'A', 'deriv_order1_at_2',   1, @() double(zeta(1, 2.0)));
nk_probe('zeta', 'D', 'numeric_float_vec',   1, @() zeta([2.0, 3.0, 5.0]));
nk_probe_err('zeta', 'E', 'neg_deriv_err',   1, @() zeta(-1, 2.0));

%% ========================================================================
%% Local Canonical Symbolic Helpers
%% ========================================================================
function val = h_sym_eval(expr, vars, vals)
    val = double(subs(expr, vars, vals));
end

function out = h_solve_struct_xy(eqns, vars)
    S = solve(eqns, vars);
    out = [double(S.x), double(S.y)];
end

function [dx, dy] = h_solve_nout2_xy(eqns, vars)
    [sx, sy] = solve(eqns, vars);
    dx = double(sx);
    dy = double(sy);
end

function out = h_dsolve_ivp1()
    syms y_d1(t_d)
    sol = dsolve(diff(y_d1, t_d) == -2 * y_d1, y_d1(0) == 3);
    out = double(subs(sol, t_d, [0.0, 0.5, 1.0]));
end

function ok = h_dsolve_general_residual()
    syms y_dg(t_d)
    sol = dsolve(diff(y_dg, t_d) + 3 * y_dg == 6);
    res = simplify(diff(sol, t_d) + 3 * sol - 6);
    ok  = logical(isAlways(res == 0)) && (numel(symvar(sol)) == 2);
end

function out = h_dsolve_ivp2()
    syms y_d2(t_d)
    Dy = diff(y_d2, t_d);
    sol = dsolve(diff(y_d2, t_d, 2) + 4 * y_d2 == 0, y_d2(0) == 1, Dy(0) == 2);
    out = double(subs(sol, t_d, [0.0, pi / 4, pi / 2]));
end

function out = h_dsolve_coupled_sys()
    syms u_d(t_d) v_d(t_d)
    S = dsolve([diff(u_d, t_d) == v_d, diff(v_d, t_d) == -u_d], [u_d(0) == 1, v_d(0) == 0]);
    out = [double(subs(S.u_d, t_d, pi / 3)), double(subs(S.v_d, t_d, pi / 3))];
end

function out = h_jordan_2_verify(A)
    [V, J] = jordan(A);
    rec_err = norm(double(V * J / V - A), 'fro');
    out = {sort(double(diag(J))), rank(double(V)) == size(A, 1), rec_err < 1e-11};
end

function val = h_potential_norm(V, vars, pt)
    p = potential(V, vars);
    p0 = subs(p, vars, zeros(size(vars)));
    val = double(subs(p - p0, vars, pt));
end
