% SPDX-License-Identifier: 0BSD
% MATLAB R2025b 5-Axis API Conformance Suite — Stats 07: Splines & Curve Fitting Data Utilities
% Functions: csapi, ppmak, fnval, fnder, fnint, fnbrk, fncmb, augknt, aveknt, brk2knt, knt2brk,
%            prepareCurveData, prepareSurfaceData, datastats

F = nk_api_fixtures();

sp_x   = [0.0, 1.0, 2.5, 4.0, 6.0];
sp_y   = [1.0, 3.0, 2.0, 5.0, 4.0];
sp_y2d = [1.0, 3.0, 2.0, 5.0, 4.0;
          0.0, 1.0, 4.0, 2.0, 6.0];
sp_xq  = [0.0, 0.5, 1.5, 3.2, 5.5, 6.0];

% Explicit piecewise quadratic pp on [0, 1, 3]:
% Piece 1 on [0, 1]: 1*(x-0)^2 + 2*(x-0) + 0
% Piece 2 on [1, 3]: -1*(x-1)^2 + 4*(x-1) + 3
try; pp1 = ppmak([0.0, 1.0, 3.0], [1.0, 2.0, 0.0, -1.0, 4.0, 3.0]); catch; end
try; pp2 = ppmak([0.0, 1.0, 3.0], [0.5, -1.0, 2.0, 2.0, 0.0, 1.5]); catch; end

% Discontinuous pp for left-limit fnval test:
% Piece 1 on [0, 1]: x + 1 (right limit at 1 is 2); Piece 2 on [1, 2]: x + 5 (value at 1 is 6)
try; pp_jmp = ppmak([0.0, 1.0, 2.0], [1.0, 1.0, 1.0, 6.0]); catch; end

% Bivariate ndgrid fixture for csapi (size 3 x 4 matching numel(g1)=3, numel(g2)=4)
g1     = [0.0, 1.0, 2.0];
g2     = [0.0, 1.0, 2.0, 3.0];
[G1, G2] = ndgrid(g1, g2);
Z_nd   = G1.^2 + 2.0 * G2;

% Meshgrid fixture for prepareSurfaceData (size 3 x 4 matching length(my)=3, length(mx)=4)
mx = [1.0, 2.0, 3.0, 4.0];
my = [10.0, 20.0, 30.0];
[MX, MY] = meshgrid(mx, my);
MZ = 2.0 * MX + 0.5 * MY;

%% 1. csapi
nk_probe('csapi', 'A', 'pp_struct_1d', 1, @() csapi(sp_x, sp_y));
nk_probe('csapi', 'A', 'direct_eval',  1, @() csapi(sp_x, sp_y, sp_xq));
nk_probe('csapi', 'A', 'vec_valued',   1, @() fnval(csapi(sp_x, sp_y2d), sp_xq));
nk_probe('csapi', 'A', 'gridded_2d',   1, @() csapi({g1, g2}, Z_nd, {[0.5, 1.5], [0.5, 1.5, 2.5]}));
nk_probe('csapi', 'D', 'two_pts_lin',  1, @() fnval(csapi([0.0, 2.0], [1.0, 5.0]), [0.0, 0.5, 1.5, 2.0]));
nk_probe_err('csapi', 'E', 'too_few_args', 1, @() csapi(sp_x));
nk_probe_err('csapi', 'E', 'len_mismatch', 1, @() csapi([0.0, 1.0, 2.0], [1.0, 2.0, 3.0, 4.0]));

%% 2. ppmak
nk_probe('ppmak', 'A', 'two_arg_1x6',  1, @() ppmak([0.0, 1.0, 3.0], [1.0, 2.0, 0.0, -1.0, 4.0, 3.0]));
nk_probe('ppmak', 'A', 'three_arg_d1', 1, @() fnval(ppmak([0.0, 1.0, 3.0], [1.0, 2.0, 0.0; -1.0, 4.0, 3.0], 1), [0.0, 0.5, 1.0, 2.0, 3.0]));
nk_probe('ppmak', 'B', 'vec_dim2_4x2', 1, @() fnval(ppmak([0.0, 1.0, 2.0], [1.0, 0.0; 2.0, 1.0; -1.0, 1.0; 0.0, 3.0], 2), [0.5, 1.5]));
nk_probe_err('ppmak', 'E', 'too_few_args', 1, @() ppmak([0.0, 1.0]));
nk_probe_err('ppmak', 'E', 'unsorted_brk', 1, @() ppmak([0.0, 3.0, 1.0], [1.0, 2.0; 3.0, 4.0]));

%% 3. fnval
nk_probe('fnval', 'A', 'f_then_x',     1, @() fnval(pp1, [0.0, 0.5, 1.0, 2.0, 3.0]));
nk_probe('fnval', 'A', 'x_then_f',     1, @() fnval([0.0, 0.5, 1.0, 2.0, 3.0], pp1));
nk_probe('fnval', 'A', 'mat_query',    1, @() fnval(csapi(sp_x, sp_y), [0.5, 1.5; 2.5, 4.5]));
nk_probe('fnval', 'B', 'left_limit',   1, @() fnval(pp_jmp, [0.5, 1.0, 1.5], 'l'));
nk_probe('fnval', 'B', 'grid_2d_cell', 1, @() fnval(csapi({g1, g2}, Z_nd), {[0.5, 1.5], [0.5, 2.5]}));
nk_probe('fnval', 'B', 'pts_2d_mat',   1, @() fnval(csapi({g1, g2}, Z_nd), [0.5, 1.5; 1.0, 2.5]));
nk_probe_err('fnval', 'E', 'too_few_args', 1, @() fnval(pp1));
nk_probe_err('fnval', 'E', 'bad_struct',   1, @() fnval(struct('bad', 1), 0.5));

%% 4. fnder
nk_probe('fnder', 'A', 'first_deriv',  1, @() fnval(fnder(pp1), [0.25, 0.75, 1.5, 2.5]));
nk_probe('fnder', 'A', 'second_deriv', 1, @() fnval(fnder(pp1, 2), [0.25, 1.5, 2.5]));
nk_probe('fnder', 'A', 'third_zero',   1, @() fnval(fnder(pp1, 3), [0.5, 2.0]));
nk_probe('fnder', 'B', 'zero_order',   1, @() fnval(fnder(pp1, 0), [0.5, 2.0]));
nk_probe('fnder', 'B', 'partial_2d',   1, @() fnval(fnder(csapi({g1, g2}, Z_nd), [1, 0]), {[0.5, 1.5], [1.0, 2.0]}));
nk_probe_err('fnder', 'E', 'no_args',   1, @() fnder());
nk_probe_err('fnder', 'E', 'bad_struct', 1, @() fnder(struct('bad', 1)));

%% 5. fnint
nk_probe('fnint', 'A', 'zero_at_left', 1, @() fnval(fnint(pp1), [0.0, 0.5, 1.0, 2.0, 3.0]));
nk_probe('fnint', 'A', 'const_val_10', 1, @() fnval(fnint(pp1, 10.0), [0.0, 1.0, 3.0]));
nk_probe('fnint', 'D', 'ftc_roundtrp', 1, @() fnval(fnder(fnint(csapi(sp_x, sp_y))), sp_xq));
nk_probe_err('fnint', 'E', 'no_args',    1, @() fnint());
nk_probe_err('fnint', 'E', 'bad_struct', 1, @() fnint(struct('bad', 1)));

%% 6. fnbrk
nk_probe('fnbrk', 'A', 'breaks',       1, @() fnbrk(pp1, 'breaks'));
nk_probe('fnbrk', 'A', 'coefs',        1, @() fnbrk(pp1, 'coefs'));
nk_probe('fnbrk', 'B', 'interval_ord', 2, @() fnbrk(pp1, 'interval', 'order'));
nk_probe('fnbrk', 'B', 'piece_2',      1, @() fnval(fnbrk(pp1, 2), [1.5, 2.5]));
nk_probe('fnbrk', 'B', 'sub_interval', 1, @() fnval(fnbrk(pp1, [0.5, 2.5]), [0.5, 1.0, 2.0, 2.5]));
nk_probe('fnbrk', 'C', 'nout5_parts',  5, @() fnbrk(pp1, 'breaks', 'coefs', 'pieces', 'order', 'dim'));
nk_probe_err('fnbrk', 'E', 'no_args',  1, @() fnbrk());
nk_probe_err('fnbrk', 'E', 'bad_part', 1, @() fnbrk(pp1, '__bad_part__'));

%% 7. fncmb
nk_probe('fncmb', 'A', 'scale_scalar', 1, @() fnval(fncmb(pp1, 2.5), [0.5, 1.5, 2.5]));
nk_probe('fncmb', 'A', 'lin_comb_4',   1, @() fnval(fncmb(pp1, 2.0, pp2, -1.5), [0.5, 1.5, 2.5]));
nk_probe('fncmb', 'B', 'op_plus',      1, @() fnval(fncmb(pp1, '+', pp2), [0.5, 1.5, 2.5]));
nk_probe('fncmb', 'B', 'op_minus',     1, @() fnval(fncmb(pp1, '-', pp2), [0.5, 1.5, 2.5]));
nk_probe('fncmb', 'B', 'op_times',     1, @() fnval(fncmb(pp1, '*', pp2), [0.5, 1.5, 2.5]));
nk_probe('fncmb', 'B', 'mat_transform', 1, @() fnval(fncmb(csapi(sp_x, sp_y2d), [1.0, 2.0; -1.0, 0.5]), [0.5, 2.0, 5.0]));
nk_probe_err('fncmb', 'E', 'no_args', 1, @() fncmb());
nk_probe_err('fncmb', 'E', 'bad_op',  1, @() fncmb(pp1, '__bad__', pp2));

%% 8. augknt
nk_probe('augknt', 'A', 'cubic_k4',   1, @() augknt([0.0, 1.0, 2.0, 3.0], 4));
nk_probe('augknt', 'B', 'mults_2',    1, @() augknt([0.0, 1.0, 2.0, 3.0], 4, 2));
nk_probe('augknt', 'B', 'mults_vec',  2, @() augknt([0.0, 1.0, 2.0, 3.0], 4, [1, 2]));
nk_probe('augknt', 'C', 'nout2_addl', 2, @() augknt([0.0, 1.0, 2.0, 3.0], 4));
nk_probe_err('augknt', 'E', 'too_few_args', 1, @() augknt([0.0, 1.0, 2.0]));

%% 9. aveknt
nk_probe('aveknt', 'A', 'cubic_k4',  1, @() aveknt([0, 0, 0, 0, 1, 2, 3, 3, 3, 3], 4));
nk_probe('aveknt', 'A', 'linear_k2', 1, @() aveknt([0, 0, 1, 2.5, 4, 4], 2));
nk_probe('aveknt', 'D', 'col_quad_k3', 1, @() aveknt([0; 0; 0; 1; 2; 2; 2], 3));
nk_probe_err('aveknt', 'E', 'too_few_args', 1, @() aveknt([0, 0, 1, 1]));
nk_probe_err('aveknt', 'E', 'k_too_large',  1, @() aveknt([0, 1, 2], 5));

%% 10. brk2knt
nk_probe('brk2knt', 'A', 'vec_mults',    1, @() brk2knt([0.0, 1.0, 2.5, 4.0], [4, 1, 2, 4]));
nk_probe('brk2knt', 'A', 'zero_mult',    1, @() brk2knt([0.0, 1.0, 2.0], [2, 0, 3]));
nk_probe('brk2knt', 'A', 'scalar_mult',  1, @() brk2knt([1.0, 2.0, 3.0], 2));
nk_probe_err('brk2knt', 'E', 'too_few_args', 1, @() brk2knt([0.0, 1.0]));

%% 11. knt2brk
nk_probe('knt2brk', 'A', 'xi_only',    1, @() knt2brk([0, 0, 0, 1, 2.5, 2.5, 4, 4, 4]));
nk_probe('knt2brk', 'C', 'nout2_xim',  2, @() knt2brk([0, 0, 0, 1, 2.5, 2.5, 4, 4, 4]));
nk_probe('knt2brk', 'D', 'unsorted_t', 2, @() knt2brk([2, 1, 2, 0, 1, 2]));
nk_probe_err('knt2brk', 'E', 'no_args',       1, @() knt2brk());
nk_probe_err('knt2brk', 'E', 'too_many_outs', 3, @() knt2brk([0, 1, 1, 2]));

%% 12. prepareCurveData
nk_probe('prepareCurveData', 'A', 'row_to_col',  2, @() prepareCurveData([1.0, 2.0, 3.0, 4.0], [2.5, 4.5, 6.5, 8.5]));
nk_probe('prepareCurveData', 'B', 'with_weights', 3, @() prepareCurveData([1.0, 2.0, 3.0], [2.0, 4.0, 6.0], [0.5, 1.0, 2.0]));
nk_probe('prepareCurveData', 'D', 'clean_naninf', 3, @() prepareCurveData([1.0, 2.0, NaN, 4.0, 5.0], [2.0, Inf, 6.0, 8.0, 10.0], [1.0, 1.0, 1.0, 2.0, NaN]));
nk_probe('prepareCurveData', 'D', 'single_to_d',  2, @() prepareCurveData(single([1.0; 2.0; 3.0]), single([3.0; 5.0; 7.0])));
nk_probe_err('prepareCurveData', 'E', 'no_args',      2, @() prepareCurveData());
nk_probe_err('prepareCurveData', 'E', 'len_mismatch', 2, @() prepareCurveData([1, 2, 3], [1, 2]));

%% 13. prepareSurfaceData
nk_probe('prepareSurfaceData', 'A', 'meshgrid_mats', 3, @() prepareSurfaceData(MX, MY, MZ));
nk_probe('prepareSurfaceData', 'A', 'grid_vecs_z',   3, @() prepareSurfaceData(mx, my, MZ));
nk_probe('prepareSurfaceData', 'B', 'with_weights',  4, @() prepareSurfaceData([1; 2; 3; 4], [2; 3; 4; 5], [5; 8; 11; 14], [1; 2; 1; 2]));
nk_probe('prepareSurfaceData', 'D', 'clean_nan_sng', 3, @() prepareSurfaceData(single([1; 2; NaN; 4]), single([1; 2; 3; 4]), single([10; 20; 30; 40])));
nk_probe_err('prepareSurfaceData', 'E', 'too_few_args',  3, @() prepareSurfaceData(mx, my));
nk_probe_err('prepareSurfaceData', 'E', 'size_mismatch', 3, @() prepareSurfaceData([1, 2], [1, 2, 3], ones(4, 4)));

%% 14. datastats
nk_probe('datastats', 'A', 'one_col',   1, @() datastats([2.0; 4.0; 1.0; 9.0; 5.0]));
nk_probe('datastats', 'C', 'two_cols',  2, @() datastats([1.0; 2.0; 3.0; 4.0; 5.0], [2.5; 4.0; 3.5; 8.0; 7.0]));
nk_probe('datastats', 'D', 'clean_nan', 1, @() datastats([2.0; NaN; 4.0; Inf; 6.0]));
nk_probe('datastats', 'D', 'single_in', 1, @() datastats(single([1.0; 3.0; 5.0; 7.0])));
nk_probe_err('datastats', 'E', 'no_args',  1, @() datastats());
nk_probe_err('datastats', 'E', 'mat_2d_x', 1, @() datastats(F.mat));
