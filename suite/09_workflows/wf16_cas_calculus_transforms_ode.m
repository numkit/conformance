% SPDX-License-Identifier: 0BSD
% @bench: true
% @tol: 1e-9
% @tags: workflow, cas, sym, partfrac, int, limit, taylor, pade, laplace, ztrans, dsolve
% Symbolic Math calculus, integral transforms, and exact differential equation
% workflow: partial-fraction decomposition, Gaussian & rational integration,
% L'Hopital limits, Taylor vs Pade approximation, Laplace/Z-transform roundtrips,
% and symbolic 2nd-order damped-oscillator IVP solution.

syms x t s n z y(t)

% 1. Rational partial-fraction decomposition & exact indefinite/definite integration
rat_f = (2*x^2 + 5*x + 7) / ((x + 1) * (x^2 + 4));
pf = partfrac(rat_f, x);
out_pf_equiv = logical(isAlways(simplify(pf - rat_f) == 0));

I_gauss = int(exp(-x^2), x, -inf, inf);
I_rat   = int(1 / (1 + x^2), x, 0, 1);
out_int_vals = double([I_gauss, I_rat]); % [sqrt(pi), pi/4]

% 2. Indeterminate limits & Taylor vs [2,2] Pade accuracy at x = 0.8
L_sinc = limit((sin(x) - x + x^3/6) / x^5, x, 0);
out_lim_val = double(L_sinc); % 1/120

tay4 = taylor(exp(x), x, 'Order', 5);
pad22 = pade(exp(x), x, 0, 'Order', [2, 2]);
err_tay  = abs(double(subs(tay4, x, 0.8)) - exp(0.8));
err_pade = abs(double(subs(pad22, x, 0.8)) - exp(0.8));
out_pade_beats_taylor = err_pade < err_tay;
out_pade_val_08       = double(subs(pad22, x, 0.8));

% 3. Laplace / inverse-Laplace & Z-transform / inverse-Z roundtrips
f_time = exp(-2*t) * (cos(3*t) + 2*sin(3*t));
F_s    = simplify(laplace(f_time, t, s));
f_rec  = simplify(ilaplace(F_s, s, t));
t_pts  = [0.0, 0.25, 0.5, 1.2];
out_laplace_vals = double(subs(f_rec, t, t_pts));
out_laplace_err  = max(abs(out_laplace_vals - double(subs(f_time, t, t_pts))));

seq_n = (n + 1) * (sym(1)/2)^n;
Seq_z = simplify(ztrans(seq_n, n, z));
seq_rec = simplify(iztrans(Seq_z, z, n));
n_pts = 0:5;
out_ztrans_vals = double(subs(seq_rec, n, n_pts));
out_ztrans_err  = max(abs(out_ztrans_vals - double(subs(seq_n, n, n_pts))));

% 4. Symbolic 2nd-order ODE IVP: y'' + 2*y' + 5*y = 10, y(0) = 0, y'(0) = 4
Dy = diff(y, t);
ode_eq = diff(y, t, 2) + 2 * Dy + 5 * y == 10;
y_sol = simplify(dsolve(ode_eq, y(0) == 0, Dy(0) == 4));
% Analytical solution: y(t) = 2 - 2*exp(-t)*cos(2*t) + exp(-t)*sin(2*t)
y_exact = 2 - 2*exp(-t)*cos(2*t) + exp(-t)*sin(2*t);
out_dsolve_vals = double(subs(y_sol, t, [0, 0.3, 1.0, 2.5]));
out_dsolve_err  = max(abs(out_dsolve_vals - double(subs(y_exact, t, [0, 0.3, 1.0, 2.5]))));
