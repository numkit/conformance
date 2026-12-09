% SPDX-License-Identifier: 0BSD
% MATLAB R2025b 5-Axis API Conformance Suite — Core 08: Special Functions, Discrete, Poly & Interp
% Axes: A (overloads/dims), B (flags/string/NV), C (multi-nargout), D (polymorphism), E (negative errors)

F = nk_api_fixtures();

%% 1-9. Gamma, psi & beta family
nk_probe('gamma', 'A', 'pos_vec',     1, @() gamma([0.5, 1.0, 2.5, 4.0, 5.0]), 1e-10);
nk_probe('gamma', 'D', 'neg_nonint',  1, @() gamma([-1.5, -0.5, 3.0]), 1e-10);
nk_probe('gamma', 'D', 'single_pres', 1, @() gamma(single([0.5, 2.0, 4.0])), 1e-5);
nk_probe_err('gamma', 'E', 'cplx_err', 1, @() gamma(1.0 + 1.0i));

nk_probe('gammaln', 'A', 'pos_vec',     1, @() gammaln([0.5, 1.0, 2.5, 5.0, 10.0]), 1e-10);
nk_probe('gammaln', 'D', 'single_pres', 1, @() gammaln(single([1.0, 3.5, 6.0])), 1e-5);
nk_probe_err('gammaln', 'E', 'neg_err', 1, @() gammaln(-1.5));

nk_probe('gammainc', 'A', 'default_low',  1, @() gammainc([0.5, 1.0, 2.0, 4.0], 2.5), 1e-10);
nk_probe('gammainc', 'B', 'upper_flag',   1, @() gammainc([0.5, 1.0, 2.0], 2.5, 'upper'), 1e-10);
nk_probe('gammainc', 'B', 'scaledlower',  1, @() gammainc([0.5, 1.5, 3.0], 2.0, 'scaledlower'), 1e-10);
nk_probe('gammainc', 'B', 'str_scaledup', 1, @() gammainc([0.5, 1.5, 3.0], 2.0, "scaledupper"), 1e-10);
nk_probe_err('gammainc', 'E', 'neg_a',    1, @() gammainc(1.0, -2.0));
nk_probe_err('gammainc', 'E', 'bad_tail', 1, @() gammainc(1.0, 2.0, '__bad__'));

nk_probe('gammaincinv', 'A', 'default_low', 1, @() gammaincinv([0.1, 0.25, 0.5, 0.9], 2.5), 1e-9);
nk_probe('gammaincinv', 'B', 'str_upper',   1, @() gammaincinv([0.1, 0.5, 0.8], 2.0, "upper"), 1e-9);
nk_probe_err('gammaincinv', 'E', 'y_gt_1',  1, @() gammaincinv(1.5, 2.0));

nk_probe('psi', 'A', 'digamma_1arg', 1, @() psi([0.5, 1.0, 2.0, 4.5]), 1e-10);
nk_probe('psi', 'A', 'poly_k1',      1, @() psi(1, [1.0, 2.0, 3.0]), 1e-10);
nk_probe('psi', 'A', 'poly_k2',      1, @() psi(2, [1.0, 2.5]), 1e-10);
nk_probe('psi', 'D', 'single_pres',  1, @() psi(single([1.0, 2.0, 3.0])), 1e-5);
nk_probe_err('psi', 'E', 'neg_x',    1, @() psi(-1.5));
nk_probe_err('psi', 'E', 'neg_k',    1, @() psi(-1, 2.0));

nk_probe('beta', 'A', 'vec_zw',      1, @() beta([0.5, 1.0, 2.0, 3.0], [0.5, 2.0, 3.0, 4.0]), 1e-10);
nk_probe('beta', 'A', 'scal_bcast',  1, @() beta([1.0, 2.0, 3.0], 2.5), 1e-10);
nk_probe('beta', 'D', 'single_pres', 1, @() beta(single(2.0), single(3.0)), 1e-6);
nk_probe_err('beta', 'E', 'neg_in',  1, @() beta(-1.5, 2.0));

nk_probe('betaln', 'A', 'vec_zw',     1, @() betaln([0.5, 1.0, 2.5], [1.5, 2.0, 3.5]), 1e-10);
nk_probe_err('betaln', 'E', 'neg_in', 1, @() betaln(2.0, -0.5));

nk_probe('betainc', 'A', 'default_low', 1, @() betainc([0.1, 0.25, 0.5, 0.8], 2.0, 3.0), 1e-10);
nk_probe('betainc', 'B', 'upper_flag',  1, @() betainc([0.2, 0.5, 0.8], 2.0, 3.0, 'upper'), 1e-10);
nk_probe('betainc', 'B', 'str_lower',   1, @() betainc(0.4, 1.5, 2.5, "lower"), 1e-10);
nk_probe_err('betainc', 'E', 'x_oob',   1, @() betainc(1.5, 2.0, 3.0));

nk_probe('betaincinv', 'A', 'default_low', 1, @() betaincinv([0.1, 0.5, 0.9], 2.0, 3.0), 1e-9);
nk_probe('betaincinv', 'B', 'upper_flag',  1, @() betaincinv([0.2, 0.7], 2.0, 3.0, 'upper'), 1e-9);
nk_probe_err('betaincinv', 'E', 'y_oob',   1, @() betaincinv(-0.2, 2.0, 3.0));

%% 10-14. Error functions: erf, erfc, erfcx, erfinv, erfcinv
nk_probe('erf', 'A', 'real_vec',    1, @() erf([-2.0, -0.5, 0.0, 0.5, 2.0]), 1e-10);
nk_probe('erf', 'D', 'single_pres', 1, @() erf(single([-1.0, 0.0, 1.0])), 1e-6);
nk_probe_err('erf', 'E', 'cplx_in', 1, @() erf(1.0 + 1.0i));

nk_probe('erfc', 'A', 'real_vec',    1, @() erfc([-2.0, -0.5, 0.0, 0.5, 2.0]), 1e-10);
nk_probe_err('erfc', 'E', 'no_args', 1, @() erfc());

nk_probe('erfcx', 'A', 'large_pos',   1, @() erfcx([-0.5, 0.0, 1.0, 5.0, 20.0]), 1e-10);
nk_probe_err('erfcx', 'E', 'cplx_in', 1, @() erfcx(1.0 + 1.0i));

nk_probe('erfinv', 'A', 'unit_dom',   1, @() erfinv([-1.0, -0.5, 0.0, 0.5, 0.9]), 1e-10);
nk_probe('erfinv', 'D', 'oob_is_nan', 1, @() erfinv(1.5));
nk_probe_err('erfinv', 'E', 'cplx',   1, @() erfinv(0.5 + 0.5i));

nk_probe('erfcinv', 'A', 'dom_0_2',   1, @() erfcinv([0.1, 0.5, 1.0, 1.5, 2.0]), 1e-10);
nk_probe_err('erfcinv', 'E', 'two_arg', 1, @() erfcinv(0.5, 1.0));

%% 15-22. Bessel, Airy, Elliptic, Legendre & Expint
nk_probe('besselj', 'A', 'nu_vec_z',   1, @() besselj([0, 1, 2], [0.5, 1.5, 3.0]), 1e-9);
nk_probe('besselj', 'A', 'scaled_1',   1, @() besselj(1, [0.5, 1.5, 2.5], 1), 1e-9);
nk_probe_err('besselj', 'E', 'nout2_removed_err', 2, @() besselj(0.5, [1.0, 2.0]));
nk_probe('besselj', 'D', 'complex_z',  1, @() besselj(1, 1.5 + 0.5i), 1e-9);
nk_probe_err('besselj', 'E', 'one_arg', 1, @() besselj(1));

nk_probe('bessely', 'A', 'pos_z',      1, @() bessely(1, [0.5, 1.5, 3.0]), 1e-9);
nk_probe('bessely', 'A', 'scaled_1',   1, @() bessely(0, [1.0, 2.0], 1), 1e-9);
nk_probe_err('bessely', 'E', 'nout2_removed_err', 2, @() bessely(1, [1.0, 2.5]));
nk_probe_err('bessely', 'E', 'one_arg', 1, @() bessely(0));

nk_probe('besseli', 'A', 'pos_z',      1, @() besseli(1, [0.5, 1.5, 3.0]), 1e-9);
nk_probe('besseli', 'A', 'scaled_1',   1, @() besseli(0, [1.0, 3.0, 5.0], 1), 1e-9);
nk_probe_err('besseli', 'E', 'nout2_removed_err', 2, @() besseli(2, [1.0, 2.0], 1));
nk_probe_err('besseli', 'E', 'one_arg', 1, @() besseli(1));

nk_probe('besselk', 'A', 'pos_z',      1, @() besselk(1, [0.5, 1.5, 3.0]), 1e-9);
nk_probe('besselk', 'A', 'scaled_1',   1, @() besselk(0.5, [1.0, 2.5], 1), 1e-9);
nk_probe_err('besselk', 'E', 'nout2_removed_err', 2, @() besselk(1, [0.5, 2.0]));
nk_probe_err('besselk', 'E', 'one_arg', 1, @() besselk(1));

nk_probe('airy', 'A', 'ai_1arg',    1, @() airy([-1.0, 0.0, 1.0, 2.0]), 1e-9);
nk_probe('airy', 'A', 'bi_k2',      1, @() airy(2, [-1.0, 0.0, 1.0]), 1e-9);
nk_probe('airy', 'A', 'aip_scaled', 1, @() airy(1, [0.5, 1.5], 1), 1e-9);
nk_probe_err('airy', 'E', 'nout2_removed_err', 2, @() airy(3, [0.5, 1.5], 0));
nk_probe_err('airy', 'E', 'bad_k4', 1, @() airy(4, 1.0));

nk_probe('ellipke', 'A', 'nout1_k',    1, @() ellipke([0.0, 0.25, 0.5, 0.75]), 1e-9);
nk_probe('ellipke', 'C', 'nout2_ke',   2, @() ellipke([0.0, 0.25, 0.5, 0.75]), 1e-9);
nk_probe('ellipke', 'A', 'custom_tol', 2, @() ellipke([0.1, 0.5], 1e-6), 1e-5);
nk_probe_err('ellipke', 'E', 'm_gt_1', 2, @() ellipke(1.5));

nk_probe('legendre', 'A', 'unnorm_def', 1, @() legendre(2, [-0.75, 0.0, 0.5, 1.0]), 1e-10);
nk_probe('legendre', 'B', 'sch_flag',   1, @() legendre(2, [-0.5, 0.0, 0.5], 'sch'), 1e-10);
nk_probe('legendre', 'B', 'str_norm',   1, @() legendre(3, [-0.5, 0.25, 0.8], "norm"), 1e-10);
nk_probe_err('legendre', 'E', 'x_oob',  1, @() legendre(2, 1.5));
nk_probe_err('legendre', 'E', 'neg_n',  1, @() legendre(-1, 0.5));

nk_probe('expint', 'A', 'pos_vec',    1, @() expint([0.5, 1.0, 2.0, 4.0]), 1e-9);
nk_probe('expint', 'D', 'complex_in', 1, @() expint(1.0 + 1.0i), 1e-9);
nk_probe_err('expint', 'E', 'no_arg', 1, @() expint());

%% 23-32. Combinatorics, number theory & rational approximations
nk_probe('factorial', 'A', 'nonneg_vec',  1, @() factorial([0, 1, 4, 6, 10]));
nk_probe('factorial', 'D', 'single_pres', 1, @() factorial(single([0, 3, 5])));
nk_probe_err('factorial', 'E', 'neg_err', 1, @() factorial(-1));
nk_probe_err('factorial', 'E', 'non_int', 1, @() factorial(2.5));

nk_probe('nchoosek', 'A', 'scalar_nk',   1, @() nchoosek(7, 3));
nk_probe('nchoosek', 'A', 'vec_combos',  1, @() nchoosek([10, 20, 30, 40], 2));
nk_probe('nchoosek', 'D', 'char_combos', 1, @() nchoosek('abcd', 3));
nk_probe_err('nchoosek', 'E', 'k_gt_n',  1, @() nchoosek(5, 7));

nk_probe('perms', 'A', 'num_vec3',   1, @() perms([10, 20, 30]));
nk_probe('perms', 'D', 'char_vec3',  1, @() perms('abc'));
nk_probe('perms', 'D', 'mat2x2_flattened', 1, @() perms([1, 2; 3, 4]));

nk_probe('primes', 'A', 'up_to_20',    1, @() primes(20));
nk_probe('primes', 'D', 'lt2_empty',   1, @() primes(1));
nk_probe('primes', 'D', 'single_pres', 1, @() primes(single(15)));
nk_probe_err('primes', 'E', 'nonscal', 1, @() primes([10, 20]));

nk_probe('isprime', 'A', 'mixed_vec',  1, @() isprime([0, 1, 2, 3, 4, 17, 25]));
nk_probe('isprime', 'D', 'uint8_in',   1, @() isprime(uint8([2, 9, 13])));
nk_probe_err('isprime', 'E', 'neg_in', 1, @() isprime(-3));

nk_probe('factor', 'A', 'composite',  1, @() factor(360));
nk_probe('factor', 'D', 'int32_pres', 1, @() factor(int32(60)));
nk_probe('factor', 'D', 'unit_one',   1, @() factor(1));
nk_probe_err('factor', 'E', 'neg_in', 1, @() factor(-12));

nk_probe('gcd', 'A', 'nout1_vec',   1, @() gcd([12, 18, -24, 0], [8, 30, 16, 7]));
nk_probe('gcd', 'C', 'nout3_bez',   3, @() gcd([12, 35], [8, 15]));
nk_probe('gcd', 'D', 'int32_pres',  1, @() gcd(int32([18, 42]), int32(12)));
nk_probe('gcd', 'C', 'nout2_partial', 2, @() gcd(12, 8));
nk_probe_err('gcd', 'E', 'non_int',   1, @() gcd(2.5, 4.0));

nk_probe('lcm', 'A', 'pos_vecs',   1, @() lcm([4, 6, 12], [6, 15, 8]));
nk_probe('lcm', 'D', 'int32_pres', 1, @() lcm(int32([6, 10]), int32(15)));
nk_probe_err('lcm', 'E', 'zero_in', 1, @() lcm(0, 5));

nk_probe('rat', 'A', 'nout1_char',  1, @() rat(1.75));
nk_probe('rat', 'C', 'nout2_nd',    2, @() rat([1.5, -2.25, 0.125]));
nk_probe('rat', 'A', 'custom_tol',  2, @() rat(pi, 1e-2));
nk_probe_err('rat', 'E', 'no_args', 1, @() rat());

nk_probe('rats', 'A', 'default_len', 1, @() rats([1.5, -0.25, 0.5]));
nk_probe('rats', 'A', 'strlen_10',   1, @() rats(pi, 10));
nk_probe_err('rats', 'E', 'no_args', 1, @() rats());

%% 33-39. Polynomials: poly, roots, polyval, polyfit, polyder, polyint, residue
nk_probe('poly', 'A', 'from_roots',  1, @() poly([1.0, 2.0, 3.0]));
nk_probe('poly', 'A', 'char_poly2d', 1, @() poly([1.0, 2.0; 3.0, 4.0]));
nk_probe('poly', 'D', 'conj_roots',  1, @() poly([1.0 + 1.0i, 1.0 - 1.0i]));
nk_probe_err('poly', 'E', 'nonsq',   1, @() poly(F.mat));

nk_probe('roots', 'A', 'cubic_real',  1, @() roots([1.0, -6.0, 11.0, -6.0]), 1e-9);
nk_probe('roots', 'D', 'lead_trail0', 1, @() roots([0.0, 1.0, -3.0, 0.0]), 1e-9);
nk_probe('roots', 'D', 'const_empty', 1, @() roots(5.0));
nk_probe_err('roots', 'E', 'mat_err', 1, @() roots(F.mat));
nk_probe_err('roots', 'E', 'nan_err', 1, @() roots([1.0, NaN, 2.0]));

nk_probe('polyval', 'A', 'vec_eval',    1, @() polyval([2.0, -3.0, 1.0], [-1.0, 0.0, 1.0, 2.0]));
nk_probe('polyval', 'A', 'mat_eval',    1, @() polyval([1.0, -2.0, 3.0], F.mat));
nk_probe('polyval', 'A', 'mu_4arg',     1, @() polyval([2.0, -1.0, 3.0], [10.0, 20.0, 30.0], [], [20.0, 10.0]));
nk_probe('polyval', 'C', 'nout2_delta', 2, @() polyval([2.0, 1.0], [0.0, 1.0, 2.0], struct('R', [2.0, 1.0; 0.0, 1.5], 'df', 3, 'normr', 0.5)));
nk_probe('polyval', 'C', 'nout2_s_mu',  2, @() polyval([2.0, 1.0], [1.0, 2.0, 3.0], struct('R', [2.0, 1.0; 0.0, 1.5], 'df', 3, 'normr', 0.5), [2.0, 1.0]));
nk_probe_err('polyval', 'E', 'one_arg', 1, @() polyval([1.0, 2.0]));

nk_probe('polyfit', 'A', 'nout1_quad',   1, @() polyfit([0, 1, 2, 3], [1, 3, 7, 13], 2), 1e-9);
nk_probe('polyfit', 'C', 'nout2_struct', 2, @() polyfit([0, 1, 2, 3, 4], [1.0, 2.8, 5.1, 7.2, 8.9], 1), 1e-9);
nk_probe('polyfit', 'C', 'nout3_mu',     3, @() polyfit([10, 20, 30, 40, 50], [2.0, 5.0, 10.0, 17.0, 26.0], 2), 1e-9);
nk_probe_err('polyfit', 'E', 'xy_len',   1, @() polyfit([1, 2], [3, 4, 5], 1));

nk_probe('polyder', 'A', 'single_poly', 1, @() polyder([3, -2, 5, 7]));
nk_probe('polyder', 'A', 'prod_2arg',   1, @() polyder([1, 2], [1, -3, 1]));
nk_probe('polyder', 'C', 'quot_2out',   2, @() polyder([1, 2], [1, 3]));
nk_probe('polyder', 'D', 'const_zero',  1, @() polyder(5));
nk_probe_err('polyder', 'E', 'no_args', 1, @() polyder());

nk_probe('polyint', 'A', 'default_k0',  1, @() polyint([3, 4, -2]));
nk_probe('polyint', 'A', 'const_k7',    1, @() polyint([3, 4, -2], 7));
nk_probe_err('polyint', 'E', 'no_args', 1, @() polyint());

nk_probe('residue', 'C', 'fwd_proper',   3, @() residue([1.0, 3.0], [1.0, 3.0, 2.0]), 1e-9);
nk_probe('residue', 'C', 'fwd_improper', 3, @() residue([2.0, 5.0, 3.0, 1.0], [1.0, 3.0, 2.0]), 1e-9);
nk_probe('residue', 'C', 'inv_2out',     2, @() residue([2.0; -1.0], [-1.0; -2.0], 3.0), 1e-9);
nk_probe_err('residue', 'E', 'one_arg',  3, @() residue([1.0, 2.0]));

%% 40-47. Interpolation & piecewise polynomials: interp1, interp2, pchip, spline, makima, ppval, mkpp, unmkpp
nk_probe('interp1', 'A', 'implicit_x',  1, @() interp1([10.0, 20.0, 40.0, 80.0], [1.5, 2.5, 3.5]));
nk_probe('interp1', 'A', 'linear_3arg', 1, @() interp1([0, 1, 2, 4], [0.0, 2.0, 4.0, 12.0], [0.5, 1.5, 3.0]));
nk_probe('interp1', 'A', 'mat_cols',    1, @() interp1([0; 1; 2], [1, 10; 2, 20; 5, 50], [0.5; 1.5]));
nk_probe('interp1', 'B', 'nearest',     1, @() interp1([0, 1, 2], [10, 20, 30], [0.4, 0.6, 1.5], 'nearest'));
nk_probe('interp1', 'B', 'next_prev',   1, @() [interp1([0, 1, 2], [10, 20, 30], 0.4, 'next'), interp1([0, 1, 2], [10, 20, 30], 0.4, 'previous')]);
nk_probe('interp1', 'B', 'pchip_flag',  1, @() interp1([0, 1, 2, 3], [0, 1, 0, 1], [0.5, 1.5, 2.5], 'pchip'));
nk_probe('interp1', 'B', 'str_makima',  1, @() interp1([0, 1, 2, 3, 4], [0, 1, 1, 2, 5], [0.5, 2.5], "makima"));
nk_probe('interp1', 'B', 'spline_flag', 1, @() interp1([0, 1, 2, 3], [0, 1, 8, 27], [0.5, 1.5, 2.5], 'spline'));
nk_probe('interp1', 'B', 'lin_extrap',  1, @() interp1([0, 1, 2], [0, 10, 20], [-1.0, 0.5, 3.0], 'linear', 'extrap'));
nk_probe('interp1', 'B', 'extrap_val',  1, @() interp1([0, 1, 2], [0, 10, 20], [-1.0, 0.5, 3.0], 'linear', -99.0));
nk_probe('interp1', 'B', 'pp_struct',   1, @() interp1([0, 1, 2, 3], [0, 1, 4, 9], 'pchip', 'pp'));
nk_probe_err('interp1', 'E', 'dup_x',      1, @() interp1([0, 1, 1], [1, 2, 3], 0.5));
nk_probe_err('interp1', 'E', 'bad_method', 1, @() interp1([0, 1, 2], [1, 2, 3], 0.5, '__bad__'));

nk_probe('interp2', 'A', 'implicit_xy', 1, @() interp2(F.sq, [1.5, 2.5], [1.5; 3.5]));
nk_probe('interp2', 'A', 'grid_vecs',   1, @() interp2([0, 1, 2, 3], [0, 1, 2, 3], F.sq, [0.5, 2.5], [1.5, 2.5]));
nk_probe('interp2', 'B', 'nearest',     1, @() interp2([0, 1, 2, 3], [0, 1, 2, 3], F.sq, [0.4, 2.6], [1.4, 2.6], 'nearest'));
nk_probe('interp2', 'B', 'cubic_flag',  1, @() interp2([0, 1, 2, 3], [0, 1, 2, 3], F.sq, [1.5, 2.2], [1.5, 2.2], 'cubic'), 1e-9);
nk_probe('interp2', 'B', 'str_spline',  1, @() interp2([0, 1, 2, 3], [0, 1, 2, 3], F.sq, [0.5, 2.5], [0.5, 2.5], "spline"), 1e-9);
nk_probe('interp2', 'B', 'extrap_val',  1, @() interp2([0, 1, 2, 3], [0, 1, 2, 3], F.sq, [-1.0, 1.5], [0.5, 4.0], 'linear', -1.0));
nk_probe_err('interp2', 'E', 'bad_method', 1, @() interp2(F.sq, 1.5, 1.5, '__bad__'));

nk_probe('pchip', 'A', 'eval_3arg', 1, @() pchip([0, 1, 2, 3], [0, 1, 0, 1], [0.5, 1.5, 2.5]));
nk_probe('pchip', 'A', 'pp_2arg',   1, @() pchip([0, 1, 2, 3], [0, 1, 0, 1]));
nk_probe_err('pchip', 'E', 'one_arg', 1, @() pchip([0, 1, 2]));

nk_probe('spline', 'A', 'eval_3arg',   1, @() spline([0, 1, 2, 3], [0, 1, 8, 27], [0.5, 1.5, 2.5]));
nk_probe('spline', 'A', 'clamped_end', 1, @() spline([0, 1, 2], [0.0, 0.0, 1.0, 4.0, 4.0], [0.5, 1.5]));
nk_probe('spline', 'A', 'pp_2arg',     1, @() spline([0, 1, 2, 3], [0, 1, 4, 9]));
nk_probe_err('spline', 'E', 'dup_x',   1, @() spline([0, 1, 1], [1, 2, 3]));

nk_probe('makima', 'A', 'eval_3arg', 1, @() makima([0, 1, 2, 3, 4], [0, 0, 1, 1, 3], [0.5, 1.5, 3.5]));
nk_probe('makima', 'A', 'pp_2arg',   1, @() makima([0, 1, 2, 3, 4], [0, 0, 1, 1, 3]));
nk_probe_err('makima', 'E', 'one_arg', 1, @() makima([0, 1, 2]));

nk_probe('ppval', 'A', 'eval_mkpp',   1, @() ppval(mkpp([0, 1, 3], [1, 0; 2, 1]), [0.5, 1.0, 2.5]));
nk_probe('ppval', 'A', 'eval_spline', 1, @() ppval(spline([0, 1, 2], [0, 1, 4]), [0.5, 1.5]));
nk_probe_err('ppval', 'E', 'one_arg', 1, @() ppval(mkpp([0, 1], [1, 0])));

nk_probe('mkpp', 'A', 'quad_2pc',      1, @() mkpp([0, 1, 3], [2, -1, 0; 1, 3, 1]));
nk_probe('mkpp', 'A', 'vec_dim_d2',    1, @() mkpp([0, 1, 2], [1, 0; 2, 0; 3, 1; 4, 2], 2));
nk_probe_err('mkpp', 'E', 'one_break', 1, @() mkpp(0, [1, 2]));

nk_probe('unmkpp', 'C', 'nout5_full',  5, @() unmkpp(mkpp([0, 1, 3], [2, -1, 0; 1, 3, 1])));
nk_probe('unmkpp', 'C', 'nout5_vecd2', 5, @() unmkpp(mkpp([0, 1, 2], [1, 0; 2, 0; 3, 1; 4, 2], 2)));
nk_probe('unmkpp', 'A', 'nout1_brk',   1, @() unmkpp(mkpp([0, 1, 3], [1, 2; 3, 4])));
nk_probe_err('unmkpp', 'E', 'bad_struct',    5, @() unmkpp(struct('a', 1)));
nk_probe_err('unmkpp', 'E', 'too_many_outs', 6, @() unmkpp(mkpp([0, 1], [1, 2])));
