% SPDX-License-Identifier: 0BSD
% Clean-room 5-Axis MATLAB R2025b API conformance probes:
% CAS 01 — Symbolic Constructors, Assumptions, VPA, Polynomial/Rational Algebra, Calculus & Codegen (32 fns).

% Symbolic variable fixtures created via `sym` (no lingering assumptions!)
x = sym('x');
y = sym('y');
z = sym('z');
k_idx = sym('k_idx');
pts_x = [-1.5, 0.5, 2.0];

%% ========================================================================
%% sym, syms, symfun, formula, argnames, symvar, lhs, rhs
%% ========================================================================
nk_probe('sym', 'A', 'scalar_var',      1, @() h_sym_eval(sym('x')^2 + 1, x, 3.0));
nk_probe('sym', 'A', 'rational_num',    1, @() double(sym(1) / sym(3) * sym(9)));
nk_probe('sym', 'A', 'mat_vec_indexed', 1, @() size(sym('v', [2, 3])));
nk_probe('sym', 'B', 'flag_r_rational', 1, @() h_sym_eq(sym(0.25, 'r'), sym(1) / sym(4)));
nk_probe('sym', 'B', 'flag_d_decimal',  1, @() double(sym(1.5, 'd')));
nk_probe('sym', 'B', 'flag_f_float',    1, @() double(sym(0.125, 'f')));
nk_probe('sym', 'B', 'assume_real_cls', 1, @() h_sym_real_clean());
nk_probe('sym', 'D', 'numeric_mat_in',  1, @() double(sym([1, 2; 3, 4])^2));
nk_probe_err('sym', 'E', 'bad_flag',    1, @() sym(1.5, '__bad_flag__'));
nk_probe_err('sym', 'E', 'too_many_out', 2, @() sym('x'));

nk_probe('syms', 'A', 'multi_decl',     1, @() h_test_syms_basic());
nk_probe('syms', 'B', 'real_pos_flags', 1, @() h_test_syms_assumptions());
nk_probe('syms', 'D', 'symfun_decl',    1, @() h_test_syms_fun());
nk_probe_err('syms', 'E', 'bad_ident',  1, @() h_test_syms_bad());

f_xy = symfun(x^2 + 2 * x * y + 3, [x, y]);
nk_probe('symfun', 'A', 'eval_2var',     1, @() double(f_xy(2.0, -1.5)));
nk_probe('symfun', 'A', 'eval_1var',     1, @() double(subs(symfun(x^3 - x, x), x, 2.0)));
nk_probe('symfun', 'D', 'vec_body_fun',  1, @() double(subs(formula(symfun([x + y, x - y], [x, y])), [x, y], [4, 1])));
nk_probe_err('symfun', 'E', 'non_sym_v', 1, @() symfun(x^2, 5));

nk_probe('formula', 'A', 'from_symfun',  1, @() {class(formula(f_xy)), h_sym_eval(formula(f_xy), [x, y], [3.0, 2.0])});
nk_probe('formula', 'D', 'from_plain_s', 1, @() h_sym_eval(formula(x^2 + 5), x, 2.0));
nk_probe_err('formula', 'E', 'arg0_err', 1, @() formula());

nk_probe('argnames', 'A', 'two_args_xy', 1, @() h_sym_eval(argnames(f_xy), [x, y], [11.0, 22.0]));
nk_probe('argnames', 'D', 'plain_empty', 1, @() isempty(argnames(x^2 + 1)));
nk_probe_err('argnames', 'E', 'arg0_err', 1, @() argnames());

nk_probe('symvar', 'A', 'all_vars_xyz',  1, @() h_sym_eval(symvar(z + x^2 * y), [x, y, z], [2.0, 3.0, 5.0]));
nk_probe('symvar', 'A', 'nearest_x_n1',  1, @() h_sym_eval(symvar(z + x^2 + y, 1), [x, y, z], [7.0, 8.0, 9.0]));
nk_probe('symvar', 'D', 'const_empty',   1, @() isempty(symvar(sym(42))));
nk_probe_err('symvar', 'E', 'neg_n_err', 1, @() symvar(x + y, -1));

eq_ex = (2 * x + 3 == x^2 - 1);
ineq_ex = (x + 5 <= 2 * y);
nk_probe('lhs', 'A', 'equation_lhs',     1, @() h_sym_eval(lhs(eq_ex), x, 4.0));
nk_probe('lhs', 'D', 'inequality_lhs',   1, @() h_sym_eval(lhs(ineq_ex), [x, y], [2.0, 3.0]));
nk_probe_err('lhs', 'E', 'non_eq_err',   1, @() lhs(x^2 + 1));

nk_probe('rhs', 'A', 'equation_rhs',     1, @() h_sym_eval(rhs(eq_ex), x, 4.0));
nk_probe('rhs', 'D', 'inequality_rhs',   1, @() h_sym_eval(rhs(ineq_ex), [x, y], [2.0, 3.0]));
nk_probe_err('rhs', 'E', 'non_eq_err',   1, @() rhs(x^2 + 1));

%% ========================================================================
%% assume, assumptions, isAlways, vpa, digits
%% ========================================================================
nk_probe('assume', 'A', 'ineq_gt_zero',  1, @() h_test_assume_ineq());
nk_probe('assume', 'B', 'prop_integer',  1, @() h_test_assume_prop('integer'));
nk_probe('assume', 'B', 'prop_clear',    1, @() h_test_assume_clear());
nk_probe_err('assume', 'E', 'contradict', 1, @() h_test_assume_bad());

nk_probe('assumptions', 'A', 'var_specific', 1, @() h_test_assumptions_var());
nk_probe('assumptions', 'D', 'cleared_empty', 1, @() isempty(assumptions(x)));
nk_probe_err('assumptions', 'E', 'too_many_out', 2, @() assumptions(x));

nk_probe('isAlways', 'A', 'trig_id_true',  1, @() isAlways(sin(x)^2 + cos(x)^2 == 1));
nk_probe('isAlways', 'A', 'false_stmt',    1, @() isAlways(sym(2) > sym(5)));
nk_probe('isAlways', 'B', 'unknown_false', 1, @() isAlways(x > 0, 'Unknown', 'false'));
nk_probe('isAlways', 'B', 'unknown_true',  1, @() isAlways(x > 0, 'Unknown', 'true'));
nk_probe('isAlways', 'D', 'vec_conds',     1, @() isAlways([x + 1 == 1 + x, sym(3) == sym(4)]));
nk_probe_err('isAlways', 'E', 'unknown_err_opt', 1, @() isAlways(x > 0, 'Unknown', 'error'));

nk_probe('vpa', 'A', 'pi_30_digits',     1, @() strncmp(char(vpa(sym(pi), 30)), '3.141592653589793238462643383', 28));
nk_probe('vpa', 'A', 'third_20_digits',  1, @() strcmp(char(vpa(sym(1) / sym(3), 20)), '0.33333333333333333333'));
nk_probe('vpa', 'D', 'mat_vpa_eval',     1, @() double(vpa(sym([1, 2; 3, 4]) / sym(8), 16)));
nk_probe_err('vpa', 'E', 'zero_digits',  1, @() vpa(sym(pi), 0));

nk_probe('digits', 'A', 'get_set_restore', 1, @() h_test_digits_roundtrip());
nk_probe('digits', 'D', 'affects_vpa_len', 1, @() h_test_digits_vpa_effect());
nk_probe_err('digits', 'E', 'neg_digits',  1, @() h_test_digits_neg());

%% ========================================================================
%% poly2sym, sym2poly, simplify, expand, factor, collect, coeffs, numden, partfrac, subs
%% ========================================================================
nk_probe('poly2sym', 'A', 'def_var_x',   1, @() h_sym_eval(poly2sym([2, -3, 0, 5]), x, pts_x));
nk_probe('poly2sym', 'A', 'custom_var_y', 1, @() h_sym_eval(poly2sym([1, 4, 4], y), y, [-2.0, 0.0, 1.0]));
nk_probe('poly2sym', 'D', 'zero_vec',    1, @() double(poly2sym([0, 0, 0], x)));
nk_probe_err('poly2sym', 'E', 'arg0_err',   1, @() poly2sym());

nk_probe('sym2poly', 'A', 'cubic_x',     1, @() sym2poly(3 * x^3 - 2 * x + 7));
nk_probe('sym2poly', 'D', 'const_poly',  1, @() sym2poly(sym(12)));
nk_probe('sym2poly', 'D', 'roundtrip',   1, @() sym2poly(poly2sym([4, 0, -1, 2], x)));
nk_probe_err('sym2poly', 'E', 'multivar_err', 1, @() sym2poly(x^2 + y));
nk_probe_err('sym2poly', 'E', 'nonpoly_err',  1, @() sym2poly(sin(x)));

nk_probe('simplify', 'A', 'rat_cancel',  1, @() sym2poly(simplify((x^3 - 1) / (x - 1))));
nk_probe('simplify', 'A', 'trig_pythag', 1, @() double(simplify(sin(x)^2 + cos(x)^2)));
nk_probe('simplify', 'B', 'nv_steps_20', 1, @() h_sym_eq(simplify((x + 1)^2 - x^2 - 2 * x, 'Steps', 20), sym(1)));
nk_probe('simplify', 'B', 'nv_iac_true', 1, @() h_sym_eq(simplify(log(exp(x)), 'IgnoreAnalyticConstraints', true), x));
nk_probe_err('simplify', 'E', 'bad_nv',  1, @() simplify(x^2, '__BadKey__', 1));

nk_probe('expand', 'A', 'binom_cube',    1, @() sym2poly(expand((x + 2)^3)));
nk_probe('expand', 'A', 'trig_sum',      1, @() h_sym_eval(expand(sin(x + y)), [x, y], [0.4, 0.7]));
nk_probe('expand', 'B', 'arith_only',    1, @() h_sym_eq(expand((x + 1) * sin(x + y), 'ArithmeticOnly', true), x * sin(x + y) + sin(x + y)));
nk_probe_err('expand', 'E', 'bad_nv',    1, @() expand((x + 1)^2, '__BadKey__', true));

nk_probe('factor', 'A', 'poly_quad',     1, @() h_unbox_factor_poly(x^2 - 5 * x + 6, x, 10.0));
nk_probe('factor', 'A', 'int_120',       1, @() sort(double(factor(sym(120)))));
nk_probe('factor', 'B', 'mode_real',     1, @() numel(factor(x^2 - 2, 'FactorMode', 'real')));
nk_probe('factor', 'B', 'mode_complex',  1, @() numel(factor(x^2 + 1, 'FactorMode', 'complex')));
nk_probe_err('factor', 'E', 'bad_mode',  1, @() factor(x^2 - 1, 'FactorMode', '__bad__'));

nk_probe('collect', 'A', 'in_x_def',     1, @() h_sym_eval(collect((x + 1) * (x + y) + x * y, x), [x, y], [2.0, 3.0]));
nk_probe('collect', 'A', 'in_y_var',     1, @() h_sym_eq(collect(x * y + 2 * y + x^2, y), (x + 2) * y + x^2));
nk_probe('collect', 'D', 'trig_expr',    1, @() h_sym_eq(collect(a_sin_expr(x), sin(x)), 3 * sin(x) + 1));
nk_probe_err('collect', 'E', 'arg0_err', 1, @() collect());

nk_probe('coeffs', 'A', 'nonzero_asc',   1, @() double(coeffs(3 * x^3 + 2 * x + 5, x)));
nk_probe('coeffs', 'B', 'flag_all_desc', 1, @() double(coeffs(3 * x^3 + 2 * x + 5, x, 'All')));
nk_probe('coeffs', 'C', 'nout2_c_t_rec', 1, @() h_coeffs_nout2_verify(4 * x^3 - x^2 + 7, x));
nk_probe_err('coeffs', 'E', 'nonvar_arg2', 1, @() coeffs(x^2 + 1, sym(2)));

nk_probe('numden', 'A', 'rat_sum_norm',  2, @() h_numden_monic(1 / (x + 1) + 2 / (x + 3)));
nk_probe('numden', 'D', 'mat_numden',    1, @() h_numden_mat_check([x / (x + 1), 2 / (x - 1)], x, 3.0));
nk_probe_err('numden', 'E', 'arg0_err',  2, @() numden());

nk_probe('partfrac', 'A', 'distinct_lin', 1, @() h_sym_eval(partfrac((2 * x + 3) / ((x + 1) * (x + 2)), x), x, [0.5, 1.5, 3.0]));
nk_probe('partfrac', 'A', 'repeated_pole', 1, @() h_sym_eq(partfrac(1 / (x * (x + 1)^2), x), 1 / x - 1 / (x + 1) - 1 / (x + 1)^2));
nk_probe('partfrac', 'B', 'mode_real',    1, @() h_sym_eval(partfrac(1 / (x^2 - 2), x, 'FactorMode', 'real'), x, 3.0));
nk_probe_err('partfrac', 'E', 'bad_mode', 1, @() partfrac(1 / (x^2 - 1), x, 'FactorMode', '__bad__'));

nk_probe('subs', 'A', 'single_var',      1, @() double(subs(x^2 + 3 * x - 1, x, 2.5)));
nk_probe('subs', 'A', 'cell_multivar',   1, @() double(subs(x^2 + y * z, {x, y, z}, {2.0, 3.0, -4.0})));
nk_probe('subs', 'D', 'vec_vals_sub',    1, @() double(subs(x^2 + 1, x, [0, 1, 2, 3])));
nk_probe('subs', 'D', 'sym_for_sym',     1, @() sym2poly(subs(x^2 + 1, x, y + 2)));
nk_probe_err('subs', 'E', 'len_mismatch', 1, @() subs(x + y, {x, y}, {1, 2, 3}));

%% ========================================================================
%% int, limit, taylor, pade, symsum
%% ========================================================================
nk_probe('int', 'A', 'indef_poly_diff',  1, @() h_sym_eq(diff(int(3 * x^2 + 2 * x - 5, x), x), 3 * x^2 + 2 * x - 5));
nk_probe('int', 'A', 'def_bounds_2arg',  1, @() double(int(x^2 + 1, x, 0, 3)));
nk_probe('int', 'A', 'def_vec_bounds',   1, @() double(int(exp(-x), x, [0, 2])));
nk_probe('int', 'D', 'vec_integrand',    1, @() double(int([x, x^2, x^3], x, 0, 2)));
nk_probe_err('int', 'E', 'arg0_err',     1, @() int());

nk_probe('limit', 'A', 'sinc_at_0',      1, @() double(limit(sin(x) / x, x, 0)));
nk_probe('limit', 'A', 'to_inf',         1, @() double(limit((1 + 1 / x)^x, x, inf)));
nk_probe('limit', 'B', 'dir_right',      1, @() double(limit(1 / x, x, 0, 'right')));
nk_probe('limit', 'B', 'dir_left',       1, @() double(limit(1 / x, x, 0, 'left')));
nk_probe_err('limit', 'E', 'bad_dir',    1, @() limit(1 / x, x, 0, '__bad_dir__'));

nk_probe('taylor', 'A', 'default_ord6',  1, @() sym2poly(taylor(exp(x), x)));
nk_probe('taylor', 'B', 'nv_order_4',    1, @() sym2poly(taylor(cos(x), x, 'Order', 5)));
nk_probe('taylor', 'B', 'nv_exppoint_1', 1, @() sym2poly(expand(taylor(log(x), x, 'ExpansionPoint', 1, 'Order', 4))));
nk_probe_err('taylor', 'E', 'neg_order', 1, @() taylor(exp(x), x, 'Order', -2));

nk_probe('pade', 'A', 'default_3_3',     1, @() h_sym_eval(pade(exp(x), x), x, [0.1, 0.25, 0.5]));
nk_probe('pade', 'A', 'about_point_1',   1, @() h_sym_eval(pade(log(x), x, 1), x, [0.9, 1.1, 1.25]));
nk_probe('pade', 'B', 'nv_order_2_2',    2, @() h_numden_monic(pade(exp(x), x, 'Order', [2, 2])));
nk_probe_err('pade', 'E', 'neg_order',   1, @() pade(exp(x), x, 'Order', [-1, 2]));

nk_probe('symsum', 'A', 'finite_squares', 1, @() double(symsum(k_idx^2, k_idx, 1, 10)));
nk_probe('symsum', 'A', 'geom_inf_sum',   1, @() double(symsum((sym(1) / sym(2))^k_idx, k_idx, 0, inf)));
nk_probe('symsum', 'D', 'symbolic_upper', 1, @() h_sym_eq(symsum(k_idx, k_idx, 1, x), x * (x + 1) / 2));
nk_probe_err('symsum', 'E', 'arg0_err',   1, @() symsum());

%% ========================================================================
%% matlabFunction, latex, ccode, pretty
%% ========================================================================
nk_probe('matlabFunction', 'A', 'basic_2var_fh', 1, @() h_eval_mf_2var(x^2 + 3 * y, [x, y], 2.5, -1.0));
nk_probe('matlabFunction', 'B', 'nv_vec_input',  1, @() h_eval_mf_vecin(x^2 + y^2, [x; y], [3.0; 4.0]));
nk_probe('matlabFunction', 'C', 'multi_expr_out', 2, @() h_eval_mf_2out(x + y, x * y, [x, y], 3.0, 5.0));
nk_probe_err('matlabFunction', 'E', 'bad_nv',    1, @() matlabFunction(x^2, '__BadKey__', 1));

nk_probe('latex', 'A', 'frac_and_pow',   1, @() h_check_latex(sym(3) / sym(4) * x^2 + 1));
nk_probe('latex', 'D', 'matrix_latex',   1, @() h_check_latex_mat(sym([1, 2; 3, 4])));
nk_probe_err('latex', 'E', 'arg0_err',   1, @() latex());
nk_probe_err('latex', 'E', 'too_many_out', 2, @() latex(x + 1));

nk_probe('ccode', 'A', 'scalar_expr',    1, @() h_check_ccode(x^2 + sin(x)));
nk_probe('ccode', 'D', 'matrix_expr',    1, @() h_check_ccode([x + y, x * y]));
nk_probe_err('ccode', 'E', 'bad_nv',     1, @() ccode(x + 1, '__BadKey__', 'foo'));

nk_probe('pretty', 'A', 'captured_poly', 1, @() h_pretty_capture((x^2 + 1) / (x + 2)));
nk_probe('pretty', 'D', 'captured_mat',  1, @() h_pretty_capture(sym([1, 2; 3, 4])));
nk_probe_err('pretty', 'E', 'nout1_err', 1, @() pretty(x^2 + 1));

%% ========================================================================
%% Local Canonical Symbolic Helpers
%% ========================================================================
function val = h_sym_eval(s, vars, vals)
    val = double(subs(s, vars, vals));
end

function ok = h_sym_eq(s, expected)
    d = simplify(s - expected);
    ok = logical(all(reshape(isAlways(d == 0), [], 1)));
end

function out = h_sym_real_clean()
    r = sym('r_tmp_sym', 'real');
    c = onCleanup(@() assume(r, 'clear'));
    out = {class(r), isAlways(imag(r) == 0)};
end

function out = h_test_syms_basic()
    syms a_s b_s
    out = {class(a_s), class(b_s), double(subs(a_s + 2 * b_s, [a_s, b_s], [3, 4]))};
end

function out = h_test_syms_assumptions()
    syms p_s positive
    c = onCleanup(@() assume(p_s, 'clear'));
    out = {isAlways(p_s > 0), isAlways(imag(p_s) == 0)};
end

function out = h_test_syms_fun()
    syms g_s(u_s)
    g_s(u_s) = u_s^2 + 5;
    out = {isa(g_s, 'symfun'), double(g_s(3))};
end

function out = h_test_syms_bad()
    syms('123_invalid_name');
    out = false;
end

function ok = h_test_assume_ineq()
    u = sym('u_asm_1');
    c = onCleanup(@() assume(u, 'clear'));
    assume(u > 3);
    ok = isAlways(u > 0) && ~isAlways(u > 10, 'Unknown', 'false');
end

function ok = h_test_assume_prop(prop)
    u = sym('u_asm_2');
    c = onCleanup(@() assume(u, 'clear'));
    assume(u, prop);
    ok = isAlways(sin(pi * u) == 0);
end

function ok = h_test_assume_clear()
    u = sym('u_asm_3');
    assume(u > 0);
    has_before = ~isempty(assumptions(u));
    assume(u, 'clear');
    has_after = isempty(assumptions(u));
    ok = has_before && has_after;
end

function ok = h_test_assume_bad()
    u = sym('u_asm_bad');
    c = onCleanup(@() assume(u, 'clear'));
    assume(u, '__not_a_valid_assumption__');
    ok = false;
end

function out = h_test_assumptions_var()
    u = sym('u_asm_4');
    c = onCleanup(@() assume(u, 'clear'));
    assume(u >= 2);
    a = assumptions(u);
    out = {~isempty(a), isAlways(u >= 2)};
end

function out = h_test_digits_roundtrip()
    old_d = digits();
    c = onCleanup(@() digits(old_d));
    prev = digits(50);
    cur  = digits();
    out  = [double(prev == old_d), double(cur)];
end

function ok = h_test_digits_vpa_effect()
    old_d = digits();
    c = onCleanup(@() digits(old_d));
    digits(12);
    s12 = char(vpa(sym(1) / sym(3)));
    digits(24);
    s24 = char(vpa(sym(1) / sym(3)));
    ok = numel(s24) > numel(s12) && strncmp(s12, '0.33333333333', 13);
end

function out = h_test_digits_neg()
    old_d = digits();
    c = onCleanup(@() digits(old_d));
    out = digits(-5);
end

function e = a_sin_expr(x)
    e = 2 * sin(x) + 1 + sin(x);
end

function out = h_unbox_factor_poly(p, x_var, x_val)
    f = factor(p);
    vals = sort(double(subs(f, x_var, x_val)));
    out = {numel(f), vals, h_sym_eq(prod(f), p)};
end

function ok = h_coeffs_nout2_verify(p, x_var)
    [c, t] = coeffs(p, x_var);
    ok = (numel(c) == 3) && h_sym_eq(sum(c .* t), p);
end

function [pN, pD] = h_numden_monic(expr)
    [N, D] = numden(simplify(expr));
    pN = sym2poly(N);
    pD = sym2poly(D);
    pN = pN / pD(1);
    pD = pD / pD(1);
end

function out = h_numden_mat_check(M, x_var, val)
    [N, D] = numden(M);
    out = double(subs(N ./ D, x_var, val));
end

function v = h_eval_mf_2var(expr, vars, a, b)
    fh = matlabFunction(expr, 'Vars', vars);
    v = fh(a, b);
end

function v = h_eval_mf_vecin(expr, vec_var, vec_val)
    fh = matlabFunction(expr, 'Vars', {vec_var});
    v = fh(vec_val);
end

function [o1, o2] = h_eval_mf_2out(e1, e2, vars, a, b)
    fh = matlabFunction(e1, e2, 'Vars', vars);
    [o1, o2] = fh(a, b);
end

function ok = h_check_latex(s)
    L = latex(s);
    ok = ischar(L) && contains(L, 'frac') && contains(L, 'x');
end

function ok = h_check_latex_mat(s)
    L = latex(s);
    ok = ischar(L) && contains(L, '4') && contains(L, '\\');
end

function ok = h_check_ccode(s)
    C = ccode(s);
    ok = ischar(C) && ~isempty(strtrim(C)) && contains(C, ';');
end

function ok = h_pretty_capture(expr) %#ok<INUSD>
    txt = evalc('pretty(expr)');
    ok = ischar(txt) && ~isempty(strtrim(txt));
end
