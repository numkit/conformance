% SPDX-License-Identifier: 0BSD
% MATLAB R2025b 5-Axis API Conformance Suite — Core 07: Elementary Math (Trig, Exp, Complex, Round)
% Axes: A (overloads/dims), B (flags/string/NV), C (multi-nargout), D (polymorphism), E (negative errors)

F = nk_api_fixtures();

%% 1-6. Radian trig: sin, cos, tan, cot, sec, csc
nk_probe('sin', 'A', 'mat',         1, @() sin(F.mat));
nk_probe('sin', 'D', 'sng_cplx_sp', 1, @() sin(F.cplx));
nk_probe('sin', 'D', 'sparse_pres', 1, @() sin(F.sp));
nk_probe_err('sin', 'E', 'int_err', 1, @() sin(F.i16));

nk_probe('cos', 'A', 'mat',         1, @() cos(F.mat));
nk_probe('cos', 'D', 'single_pres', 1, @() cos(F.sng_row));
nk_probe('cos', 'D', 'complex_mat', 1, @() cos(F.cplx));
nk_probe_err('cos', 'E', 'no_args', 1, @() cos());

nk_probe('tan', 'A', 'vec',         1, @() tan([-1.2, -0.5, 0.0, 0.7, 1.3]));
nk_probe('tan', 'D', 'complex_row', 1, @() tan(F.cplx_row));
nk_probe_err('tan', 'E', 'two_arg', 1, @() tan(1.0, 2.0));

nk_probe('cot', 'A', 'vec',         1, @() cot([-1.2, -0.5, 0.4, 1.1, 1.5]));
nk_probe('cot', 'D', 'single_pres', 1, @() cot(single([0.5, 1.0, 1.2])));
nk_probe_err('cot', 'E', 'no_args', 1, @() cot());

nk_probe('sec', 'A', 'vec',         1, @() sec([-1.0, -0.4, 0.0, 0.6, 1.2]));
nk_probe('sec', 'D', 'complex_row', 1, @() sec(F.cplx_row));
nk_probe_err('sec', 'E', 'no_args', 1, @() sec());

nk_probe('csc', 'A', 'vec',         1, @() csc([-1.3, -0.6, 0.5, 1.0, 2.0]));
nk_probe('csc', 'D', 'single_pres', 1, @() csc(single([0.5, 1.0, 1.5])));
nk_probe_err('csc', 'E', 'no_args', 1, @() csc());

%% 7-14. Degree & pi trig: sind, cosd, tand, cotd, secd, cscd, sinpi, cospi
nk_probe('sind', 'A', 'exact_deg',   1, @() sind([-180, -90, 0, 30, 90, 180]));
nk_probe('sind', 'D', 'single_pres', 1, @() sind(single([0, 30, 90, 180])));
nk_probe('sind', 'D', 'cplx_in',    1, @() sind(1 + 1i));

nk_probe('cosd', 'A', 'exact_deg',   1, @() cosd([-180, -90, 0, 60, 90, 270]));
nk_probe('cosd', 'D', 'empty_0x3',   1, @() cosd(F.e03));
nk_probe('cosd', 'D', 'cplx_in',    1, @() cosd(1 + 1i));

nk_probe('tand', 'A', 'deg_vec',     1, @() tand([-60, -45, 0, 30, 45]));
nk_probe('tand', 'D', 'single_pres', 1, @() tand(single([-45, 0, 45])));
nk_probe_err('tand', 'E', 'no_args', 1, @() tand());

nk_probe('cotd', 'A', 'deg_vec',     1, @() cotd([-45, 30, 45, 90, 135]));
nk_probe('cotd', 'D', 'cplx_in',    1, @() cotd(2 + 1i));

nk_probe('secd', 'A', 'deg_vec',     1, @() secd([-180, -60, 0, 60, 180]));
nk_probe_err('secd', 'E', 'no_args', 1, @() secd());

nk_probe('cscd', 'A', 'deg_vec',     1, @() cscd([-90, -30, 30, 90, 150]));
nk_probe_err('cscd', 'E', 'no_args', 1, @() cscd());

nk_probe('sinpi', 'A', 'half_ints',   1, @() sinpi([-2.0, -1.5, -0.5, 0.0, 0.25, 1.0]));
nk_probe('sinpi', 'D', 'single_pres', 1, @() sinpi(single([0.0, 0.5, 1.0])));
nk_probe('sinpi', 'D', 'complex_in',  1, @() sinpi(0.5 + 0.5i));
nk_probe_err('sinpi', 'E', 'no_args', 1, @() sinpi());

nk_probe('cospi', 'A', 'half_ints',   1, @() cospi([-1.5, -0.5, 0.0, 0.5, 1.0, 2.5]));
nk_probe('cospi', 'D', 'single_pres', 1, @() cospi(single([0.0, 0.5, 1.0])));
nk_probe('cospi', 'D', 'complex_in',  1, @() cospi(0.5 + 0.5i));
nk_probe_err('cospi', 'E', 'no_args', 1, @() cospi());

%% 15-25. Inverse trig: asin, acos, atan, atan2, atan2d, asind, acosd, atand, acot, asec, acsc
nk_probe('asin', 'A', 'unit_dom',    1, @() asin([-1.0, -0.5, 0.0, 0.5, 1.0]));
nk_probe('asin', 'D', 'gt1_complex', 1, @() asin(2.0));
nk_probe_err('asin', 'E', 'no_args', 1, @() asin());

nk_probe('acos', 'A', 'unit_dom',    1, @() acos([-1.0, -0.5, 0.0, 0.5, 1.0]));
nk_probe('acos', 'D', 'gt1_complex', 1, @() acos(1.5));
nk_probe_err('acos', 'E', 'no_args', 1, @() acos());

nk_probe('atan', 'A', 'mat',         1, @() atan(F.mat));
nk_probe('atan', 'D', 'complex_row', 1, @() atan(F.cplx_row));
nk_probe_err('atan', 'E', 'no_args', 1, @() atan());

nk_probe('atan2', 'A', 'quadrants',   1, @() atan2([1.0, 1.0, -1.0, -1.0, 0.0], [1.0, -1.0, -1.0, 1.0, -1.0]));
nk_probe('atan2', 'A', 'scal_bcast',  1, @() atan2(F.row, 2.0));
nk_probe('atan2', 'D', 'single_pres', 1, @() atan2(F.sng_row, single(1.5)));
nk_probe_err('atan2', 'E', 'one_arg',  1, @() atan2(1.0));
nk_probe_err('atan2', 'E', 'cplx_err', 1, @() atan2(1 + 1i, 1.0));

nk_probe('atan2d', 'A', 'quadrants',   1, @() atan2d([1.0, 1.0, -1.0, -1.0, 0.0], [1.0, -1.0, -1.0, 1.0, -1.0]));
nk_probe('atan2d', 'D', 'single_pres', 1, @() atan2d(single([1.0, -1.0]), single([1.0, -1.0])));
nk_probe_err('atan2d', 'E', 'one_arg', 1, @() atan2d(1.0));

nk_probe('asind', 'A', 'unit_dom',   1, @() asind([-1.0, -0.5, 0.0, 0.5, 1.0]));
nk_probe_err('asind', 'E', 'no_arg', 1, @() asind());

nk_probe('acosd', 'A', 'unit_dom',   1, @() acosd([-1.0, -0.5, 0.0, 0.5, 1.0]));
nk_probe_err('acosd', 'E', 'no_arg', 1, @() acosd());

nk_probe('atand', 'A', 'vec',        1, @() atand([-1.0, 0.0, 1.0, sqrt(3.0)]));
nk_probe_err('atand', 'E', 'no_arg', 1, @() atand());

nk_probe('acot', 'A', 'vec',        1, @() acot([-2.0, -1.0, 0.5, 1.0, 2.0]));
nk_probe_err('acot', 'E', 'no_arg', 1, @() acot());

nk_probe('asec', 'A', 'real_dom',    1, @() asec([-2.0, -1.0, 1.0, 2.0, 4.0]));
nk_probe('asec', 'D', 'lt1_complex', 1, @() asec(0.5));
nk_probe_err('asec', 'E', 'no_arg',  1, @() asec());

nk_probe('acsc', 'A', 'real_dom',    1, @() acsc([-2.0, -1.0, 1.0, 2.0, 4.0]));
nk_probe('acsc', 'D', 'lt1_complex', 1, @() acsc(0.5));
nk_probe_err('acsc', 'E', 'no_arg',  1, @() acsc());

%% 26-34. Hyperbolic & inverse hyperbolic
nk_probe('sinh', 'A', 'row',         1, @() sinh([-2.0, -0.5, 0.0, 0.5, 2.0]));
nk_probe('sinh', 'D', 'complex_row', 1, @() sinh(F.cplx_row));
nk_probe_err('sinh', 'E', 'no_arg',  1, @() sinh());

nk_probe('cosh', 'A', 'row',         1, @() cosh([-2.0, -0.5, 0.0, 0.5, 2.0]));
nk_probe('cosh', 'D', 'single_pres', 1, @() cosh(single([-1.0, 0.0, 1.0])));
nk_probe_err('cosh', 'E', 'no_arg',  1, @() cosh());

nk_probe('tanh', 'A', 'mat',         1, @() tanh(F.mat));
nk_probe('tanh', 'D', 'complex_row', 1, @() tanh(F.cplx_row));
nk_probe_err('tanh', 'E', 'no_arg',  1, @() tanh());

nk_probe('coth', 'A', 'nonzero_vec', 1, @() coth([-2.0, -0.5, 0.5, 1.5, 3.0]));
nk_probe_err('coth', 'E', 'no_arg',  1, @() coth());

nk_probe('sech', 'A', 'row',         1, @() sech([-2.0, -0.5, 0.0, 0.5, 2.0]));
nk_probe_err('sech', 'E', 'no_arg',  1, @() sech());

nk_probe('csch', 'A', 'nonzero_vec', 1, @() csch([-2.0, -0.5, 0.5, 1.5, 3.0]));
nk_probe_err('csch', 'E', 'no_arg',  1, @() csch());

nk_probe('asinh', 'A', 'mat',         1, @() asinh(F.mat));
nk_probe('asinh', 'D', 'complex_row', 1, @() asinh(F.cplx_row));
nk_probe_err('asinh', 'E', 'no_arg',  1, @() asinh());

nk_probe('acosh', 'A', 'ge1_real',    1, @() acosh([1.0, 1.5, 2.0, 4.0]));
nk_probe('acosh', 'D', 'lt1_complex', 1, @() acosh(0.5));
nk_probe_err('acosh', 'E', 'no_arg',  1, @() acosh());

nk_probe('atanh', 'A', 'unit_open',   1, @() atanh([-0.8, -0.25, 0.0, 0.5, 0.9]));
nk_probe('atanh', 'D', 'gt1_complex', 1, @() atanh(2.0));
nk_probe_err('atanh', 'E', 'no_arg',  1, @() atanh());

%% 35-48. Exponentials, logarithms, powers & roots
nk_probe('exp', 'A', 'mat',         1, @() exp(F.mat));
nk_probe('exp', 'D', 'complex_mat', 1, @() exp(F.cplx));
nk_probe('exp', 'D', 'single_pres', 1, @() exp(F.sng_row));
nk_probe_err('exp', 'E', 'no_args', 1, @() exp());

nk_probe('expm1', 'A', 'small_vec',   1, @() expm1([-1e-8, 0.0, 1e-8, 0.5, 1.0]));
nk_probe('expm1', 'D', 'complex_row', 1, @() expm1(F.cplx_row));
nk_probe_err('expm1', 'E', 'no_args', 1, @() expm1());

nk_probe('log', 'A', 'pos_vec',     1, @() log([0.25, 1.0, 2.5, 10.0]));
nk_probe('log', 'D', 'neg_complex', 1, @() log(-2.0));
nk_probe('log', 'D', 'complex_mat', 1, @() log(F.cplx));
nk_probe_err('log', 'E', 'no_args', 1, @() log());

nk_probe('log10', 'A', 'decades',     1, @() log10([0.01, 0.1, 1.0, 10.0, 100.0]));
nk_probe('log10', 'D', 'neg_complex', 1, @() log10(-10.0));
nk_probe_err('log10', 'E', 'no_args', 1, @() log10());

nk_probe('log2', 'A', 'nout1_pow2',  1, @() log2([0.25, 0.5, 1.0, 4.0, 8.0]));
nk_probe('log2', 'C', 'nout2_frexp', 2, @() log2([0.0, -0.75, 1.0, 6.0, 12.0]));
nk_probe('log2', 'D', 'neg_complex', 1, @() log2(-4.0));
nk_probe('log2', 'D', 'single_2out', 2, @() log2(single([0.5, 3.0, -5.0])));
nk_probe_err('log2', 'E', 'no_args',       1, @() log2());
nk_probe_err('log2', 'E', 'too_many_outs', 3, @() log2(4.0));

nk_probe('log1p', 'A', 'small_vec',   1, @() log1p([-0.5, -1e-9, 0.0, 1e-9, 3.0]));
nk_probe('log1p', 'D', 'complex_row', 1, @() log1p(F.cplx_row));
nk_probe_err('log1p', 'E', 'no_args', 1, @() log1p());

nk_probe('pow2', 'A', 'one_arg_exp', 1, @() pow2([-2.0, 0.0, 1.0, 3.0, 5.0]));
nk_probe('pow2', 'A', 'two_arg_fe',  1, @() pow2([0.5, -0.75, 0.625], [1, 3, -2]));
nk_probe('pow2', 'D', 'single_pres', 1, @() pow2(single([0.5, 1.0]), single([2, -1])));
nk_probe_err('pow2', 'E', 'no_args', 1, @() pow2());

nk_probe('nextpow2', 'A', 'mixed_ints', 1, @() nextpow2([0, 1, 2, 3, 5, 16, -9]));
nk_probe('nextpow2', 'D', 'int32_in',   1, @() nextpow2(int32([0, 7, 32])));
nk_probe_err('nextpow2', 'E', 'no_args', 1, @() nextpow2());

nk_probe('reallog', 'A', 'pos_vec',       1, @() reallog([0.5, 1.0, 2.0, 10.0]));
nk_probe_err('reallog', 'E', 'neg_input', 1, @() reallog(-1.0));
nk_probe_err('reallog', 'E', 'cplx_in',   1, @() reallog(1 + 1i));

nk_probe('realpow', 'A', 'pos_base',         1, @() realpow([2.0, 3.0, 4.0], [3.0, 0.5, -1.0]));
nk_probe('realpow', 'D', 'neg_int_exp',      1, @() realpow(-2.0, 3));
nk_probe_err('realpow', 'E', 'neg_frac_exp', 1, @() realpow(-2.0, 0.5));

nk_probe('realsqrt', 'A', 'nonneg_vec',    1, @() realsqrt([0.0, 0.25, 4.0, 9.0]));
nk_probe_err('realsqrt', 'E', 'neg_input', 1, @() realsqrt(-4.0));
nk_probe_err('realsqrt', 'E', 'cplx_in',   1, @() realsqrt(4 + 1i));

nk_probe('sqrt', 'A', 'nonneg_vec',  1, @() sqrt([0.0, 0.25, 4.0, 9.0]));
nk_probe('sqrt', 'D', 'neg_complex', 1, @() sqrt(-4.0));
nk_probe('sqrt', 'D', 'complex_mat', 1, @() sqrt(F.cplx));
nk_probe_err('sqrt', 'E', 'no_args', 1, @() sqrt());

nk_probe('nthroot', 'A', 'odd_neg_real',  1, @() nthroot([-27.0, -8.0, 0.0, 8.0, 27.0], 3));
nk_probe('nthroot', 'A', 'vec_roots',     1, @() nthroot([16.0, -32.0, 81.0], [4, 5, 4]));
nk_probe('nthroot', 'D', 'single_pres',   1, @() nthroot(single([-8.0, 27.0]), 3));
nk_probe_err('nthroot', 'E', 'even_neg',  1, @() nthroot(-8.0, 2));
nk_probe_err('nthroot', 'E', 'cplx_err',  1, @() nthroot(1 + 1i, 3));

nk_probe('hypot', 'A', 'pythag_vec',  1, @() hypot([3.0, 5.0, 0.0], [4.0, 12.0, -7.0]));
nk_probe('hypot', 'A', 'scal_bcast',  1, @() hypot(F.row, 3.0));
nk_probe('hypot', 'D', 'complex_in',  1, @() hypot(3 + 4i, 12.0));
nk_probe('hypot', 'D', 'single_pres', 1, @() hypot(single(3.0), single(4.0)));
nk_probe_err('hypot', 'E', 'one_arg', 1, @() hypot(3.0));

%% 49-56. Complex & phase utilities: abs, angle, complex, conj, imag, real, unwrap, cplxpair
nk_probe('abs', 'A', 'mat',         1, @() abs(F.mat));
nk_probe('abs', 'D', 'complex_mat', 1, @() abs(F.cplx));
nk_probe('abs', 'D', 'int16_pres',  1, @() abs(F.i16));
nk_probe('abs', 'D', 'sparse_pres', 1, @() abs(F.sp));
nk_probe_err('abs', 'E', 'no_args', 1, @() abs());

nk_probe('angle', 'A', 'complex_mat', 1, @() angle(F.cplx));
nk_probe('angle', 'D', 'axes_pts',    1, @() angle([-1.0, 1.0, 1i, -1i]));
nk_probe_err('angle', 'E', 'no_args', 1, @() angle());

nk_probe('complex', 'A', 'one_arg',     1, @() complex([1.0, -2.0, 3.5]));
nk_probe('complex', 'A', 'two_arg',     1, @() complex([1.0, 2.0, -3.0], [4.0, 0.0, -1.5]));
nk_probe('complex', 'A', 'scal_bcast',  1, @() complex(F.row, -1.5));
nk_probe('complex', 'D', 'single_cplx', 1, @() complex(single([3.0, -4.0]), single([1.0, 2.0])));
nk_probe_err('complex', 'E', 'no_args', 1, @() complex());
nk_probe_err('complex', 'E', 'cplx_in', 1, @() complex(F.cplx, 1.0));

nk_probe('conj', 'A', 'complex_mat', 1, @() conj(F.cplx));
nk_probe('conj', 'D', 'real_noop',   1, @() conj(F.row));
nk_probe_err('conj', 'E', 'no_args', 1, @() conj());

nk_probe('imag', 'A', 'complex_mat', 1, @() imag(F.cplx));
nk_probe('imag', 'D', 'real_zeros',  1, @() imag(F.sng_row));
nk_probe_err('imag', 'E', 'no_args', 1, @() imag());

nk_probe('real', 'A', 'complex_mat', 1, @() real(F.cplx));
nk_probe('real', 'D', 'single_cplx', 1, @() real(single(F.cplx_row)));
nk_probe_err('real', 'E', 'no_args', 1, @() real());

nk_probe('unwrap', 'A', 'vec_1arg',     1, @() unwrap([0.0, 1.0, 3.0, -3.0, -2.5, 3.1]));
nk_probe('unwrap', 'A', 'custom_tol',   1, @() unwrap([0.0, 2.0, 4.2, 0.5], 3.5));
nk_probe('unwrap', 'A', 'empty_tol_d2', 1, @() unwrap([0.0, 4.0, 0.2; 0.0, -3.8, 0.1], [], 2));
nk_probe_err('unwrap', 'E', 'no_args',  1, @() unwrap());

nk_probe('cplxpair', 'A', 'vec_1arg',   1, @() cplxpair([1+2i, 3.0, 1-2i, -1-1i, -1+1i]));
nk_probe('cplxpair', 'A', 'custom_tol', 1, @() cplxpair([1+2.0001i, 1-2i, 4.0], 1e-2));
nk_probe('cplxpair', 'A', 'mat_dim1',   1, @() cplxpair([1+2i, 2.0; 1-2i, 5.0], [], 1));
nk_probe_err('cplxpair', 'E', 'unpaired', 1, @() cplxpair([1+2i, 1-3i]));

%% 57-63. Rounding & remainder: fix, floor, ceil, round, mod, rem, sign
nk_probe('fix', 'A', 'mixed_vec',   1, @() fix([-2.7, -2.5, -2.1, 0.0, 2.1, 2.5, 2.7]));
nk_probe('fix', 'D', 'complex_mat', 1, @() fix(F.cplx));
nk_probe_err('fix', 'E', 'no_args', 1, @() fix());

nk_probe('floor', 'A', 'mixed_vec',   1, @() floor([-2.7, -2.5, -2.1, 0.0, 2.1, 2.5, 2.7]));
nk_probe('floor', 'D', 'single_pres', 1, @() floor(single([-1.2, 0.0, 1.8])));
nk_probe_err('floor', 'E', 'no_args', 1, @() floor());

nk_probe('ceil', 'A', 'mixed_vec',   1, @() ceil([-2.7, -2.5, -2.1, 0.0, 2.1, 2.5, 2.7]));
nk_probe('ceil', 'D', 'complex_row', 1, @() ceil([1.2 - 2.7i, -0.4 + 3.1i]));
nk_probe_err('ceil', 'E', 'no_args', 1, @() ceil());

nk_probe('round', 'A', 'ties_away',    1, @() round([-2.5, -1.5, -0.4, 0.5, 1.5, 2.5]));
nk_probe('round', 'A', 'pos_decimals', 1, @() round([123.456, -78.912], 2));
nk_probe('round', 'A', 'neg_tens',     1, @() round([1234.5, 5678.9], -2));
nk_probe('round', 'B', 'significant',  1, @() round([0.012345, 1234.5], 3, 'significant'));
nk_probe('round', 'B', 'str_decimals', 1, @() round(12.3456, 2, "decimals"));
nk_probe('round', 'B', 'tie_even_nv',  1, @() round([-2.5, -1.5, 0.5, 1.5, 2.5], TieBreaker="even"));
nk_probe('round', 'B', 'tie_tozero',   1, @() round([-2.5, -1.5, 1.5, 2.5], 'TieBreaker', 'tozero'));
nk_probe('round', 'D', 'complex_mat',  1, @() round([1.5 - 2.5i, -3.2 + 0.5i]));
nk_probe_err('round', 'E', 'no_args',  1, @() round());
nk_probe_err('round', 'E', 'sig_zero', 1, @() round(12.34, 0, 'significant'));
nk_probe_err('round', 'E', 'bad_flag',    1, @() round(12.34, 1, '__bad__'));
nk_probe_err('round', 'E', 'dangling_nv', 1, @() round(12.34, 'TieBreaker'));

nk_probe('mod', 'A', 'four_signs',  1, @() mod([7, -7, 7, -7], [3, 3, -3, -3]));
nk_probe('mod', 'D', 'mod_by_zero', 1, @() mod(5.0, 0.0));
nk_probe('mod', 'D', 'int16_pres',  1, @() mod(int16([17, -17]), int16(5)));
nk_probe_err('mod', 'E', 'one_arg', 1, @() mod(7));
nk_probe_err('mod', 'E', 'cplx_in', 1, @() mod(1 + 1i, 2));

nk_probe('rem', 'A', 'four_signs',  1, @() rem([7, -7, 7, -7], [3, 3, -3, -3]));
nk_probe('rem', 'D', 'rem_by_zero', 1, @() rem(5.0, 0.0));
nk_probe('rem', 'D', 'int16_pres',  1, @() rem(int16([17, -17]), int16(5)));
nk_probe_err('rem', 'E', 'one_arg', 1, @() rem(7));
nk_probe_err('rem', 'E', 'cplx_in', 1, @() rem(1 + 1i, 2));

nk_probe('sign', 'A', 'real_vec',    1, @() sign([-3.5, 0.0, 4.2, NaN]));
nk_probe('sign', 'D', 'complex_unit',1, @() sign([3.0 + 4.0i, 0.0 + 0.0i]));
nk_probe('sign', 'D', 'int16_pres',  1, @() sign(F.i16));
nk_probe_err('sign', 'E', 'no_args', 1, @() sign());

%% 64-69. Angle & coordinate transforms: deg2rad, rad2deg, cart2pol, pol2cart, cart2sph, sph2cart
nk_probe('deg2rad', 'A', 'cardinal',    1, @() deg2rad([-180, -90, 0, 45, 90, 180]));
nk_probe('deg2rad', 'D', 'single_pres', 1, @() deg2rad(single([0, 90, 180])));
nk_probe_err('deg2rad', 'E', 'no_args', 1, @() deg2rad());

nk_probe('rad2deg', 'A', 'cardinal',    1, @() rad2deg([-pi, -pi/2, 0, pi/4, pi]));
nk_probe('rad2deg', 'D', 'single_pres', 1, @() rad2deg(single([0, pi/2, pi])));
nk_probe_err('rad2deg', 'E', 'no_args', 1, @() rad2deg());

nk_probe('cart2pol', 'A', 'xy_2out',   2, @() cart2pol([1.0, 0.0, -1.0, 0.0], [0.0, 1.0, 0.0, -1.0]));
nk_probe('cart2pol', 'C', 'xyz_3out',  3, @() cart2pol([3.0, 0.0], [4.0, 5.0], [10.0, -2.0]));
nk_probe('cart2pol', 'C', 'xy_1out',   1, @() cart2pol(1.0, 1.0));
nk_probe_err('cart2pol', 'E', 'one_arg', 2, @() cart2pol(1.0));

nk_probe('pol2cart', 'A', 'thr_2out',  2, @() pol2cart([0.0, pi/2, pi], [2.0, 3.0, 4.0]));
nk_probe('pol2cart', 'C', 'thrz_3out', 3, @() pol2cart([0.0, pi/4], [2.0, sqrt(2.0)], [5.0, -1.0]));
nk_probe_err('pol2cart', 'E', 'one_arg', 2, @() pol2cart(0.5));

nk_probe('cart2sph', 'C', 'xyz_3out',  3, @() cart2sph([1.0, 0.0, 0.0], [0.0, 1.0, 0.0], [0.0, 0.0, 2.0]));
nk_probe('cart2sph', 'C', 'xyz_1out',  1, @() cart2sph(1.0, 1.0, 1.0));
nk_probe_err('cart2sph', 'E', 'two_arg', 3, @() cart2sph(1.0, 2.0));

nk_probe('sph2cart', 'C', 'aer_3out',  3, @() sph2cart([0.0, pi/2, 0.0], [0.0, 0.0, pi/2], [2.0, 3.0, 4.0]));
nk_probe('sph2cart', 'D', 'single_3',  3, @() sph2cart(single(0.0), single(0.0), single(5.0)));
nk_probe_err('sph2cart', 'E', 'two_arg', 3, @() sph2cart(0.0, 0.0));
