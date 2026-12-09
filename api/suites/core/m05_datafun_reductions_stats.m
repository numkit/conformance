% SPDX-License-Identifier: 0BSD
% MATLAB R2025b 5-Axis API Conformance Suite — Core 05: Data Reductions & Descriptive Stats
% Axes: A (overloads/dims), B (flags/string/NV), C (multi-nargout), D (polymorphism), E (negative errors)

F = nk_api_fixtures();

%% 1. sum
nk_probe('sum', 'A', 'default_mat',   1, @() sum(F.mat));
nk_probe('sum', 'A', 'dim2',          1, @() sum(F.mat, 2));
nk_probe('sum', 'A', 'dim_gt_ndims',  1, @() sum(F.mat, 5));
nk_probe('sum', 'A', 'vecdim_13',     1, @() sum(F.nd3, [1 3]));
nk_probe('sum', 'A', 'all_flag',      1, @() sum(F.mat, 'all'));
nk_probe('sum', 'B', 'omitnan',       1, @() sum(F.nan_mat, 'omitnan'));
nk_probe('sum', 'B', 'includenan',    1, @() sum(F.nan_row, 'includenan'));
nk_probe('sum', 'B', 'native_i16',    1, @() sum(F.i16, 'native'));
nk_probe('sum', 'B', 'double_sng',    1, @() sum(F.sng, 'double'));
nk_probe('sum', 'B', 'default_i16',   1, @() sum(F.i16, 2, 'default'));
nk_probe('sum', 'B', 'str_mixedcase', 1, @() sum(F.nan_mat, "ALL", "OmitMissing"));
nk_probe('sum', 'D', 'row_1xn',       1, @() sum(F.row));
nk_probe('sum', 'D', 'col_nx1',       1, @() sum(F.col));
nk_probe('sum', 'D', 'empty_0x0',     1, @() sum(F.e00));
nk_probe('sum', 'D', 'empty_0x3',     1, @() sum(F.e03));
nk_probe('sum', 'D', 'single_pres',   1, @() sum(F.sng));
nk_probe('sum', 'D', 'complex_mat',   1, @() sum(F.cplx));
nk_probe('sum', 'D', 'sparse_mat',    1, @() sum(F.sp));
nk_probe('sum', 'D', 'logical_mat',   1, @() sum(F.log_mat));
nk_probe_err('sum', 'E', 'no_args',       1, @() sum());
nk_probe_err('sum', 'E', 'bad_dim0',      1, @() sum(F.mat, 0));
nk_probe_err('sum', 'E', 'bad_flag',      1, @() sum(F.mat, '__bad__'));
nk_probe_err('sum', 'E', 'too_many_outs', 2, @() sum(F.mat));

%% 2. prod
nk_probe('prod', 'A', 'default_mat',   1, @() prod(F.mat));
nk_probe('prod', 'A', 'dim2',          1, @() prod(F.mat, 2));
nk_probe('prod', 'A', 'vecdim_12',     1, @() prod(F.nd3, [1 2]));
nk_probe('prod', 'A', 'all_flag',      1, @() prod(F.mat, 'all'));
nk_probe('prod', 'B', 'omitnan',       1, @() prod(F.nan_row, 'omitnan'));
nk_probe('prod', 'B', 'native_i16',    1, @() prod(int16([2, 3, -4; 5, -2, 3]), 2, 'native'));
nk_probe('prod', 'B', 'double_sng',    1, @() prod(F.sng_row, 'double'));
nk_probe('prod', 'B', 'str_omitmiss',  1, @() prod(F.nan_mat, "ALL", "OmitNaN"));
nk_probe('prod', 'D', 'row_1xn',       1, @() prod(F.row));
nk_probe('prod', 'D', 'empty_0x0',     1, @() prod(F.e00));
nk_probe('prod', 'D', 'empty_0x3',     1, @() prod(F.e03));
nk_probe('prod', 'D', 'single_pres',   1, @() prod(F.sng));
nk_probe('prod', 'D', 'complex_row',   1, @() prod(F.cplx_row));
nk_probe_err('prod', 'E', 'no_args',  1, @() prod());
nk_probe_err('prod', 'E', 'bad_dim',  1, @() prod(F.mat, -1));
nk_probe_err('prod', 'E', 'bad_flag', 1, @() prod(F.mat, '__bad__'));

%% 3. cumsum
nk_probe('cumsum', 'A', 'default_mat',  1, @() cumsum(F.mat));
nk_probe('cumsum', 'A', 'dim2',         1, @() cumsum(F.mat, 2));
nk_probe('cumsum', 'A', 'dim_gt_ndims', 1, @() cumsum(F.mat, 4));
nk_probe('cumsum', 'B', 'reverse',      1, @() cumsum(F.mat, 1, 'reverse'));
nk_probe('cumsum', 'B', 'forward_omit', 1, @() cumsum(F.nan_row, 'forward', 'omitnan'));
nk_probe('cumsum', 'B', 'str_rev_omit', 1, @() cumsum(F.nan_mat, 2, "REVERSE", "OmitMissing"));
nk_probe('cumsum', 'D', 'row_1xn',      1, @() cumsum(F.row));
nk_probe('cumsum', 'D', 'empty_0x3',    1, @() cumsum(F.e03));
nk_probe('cumsum', 'D', 'single_pres',  1, @() cumsum(F.sng));
nk_probe('cumsum', 'D', 'int16_pres',   1, @() cumsum(F.i16));
nk_probe('cumsum', 'D', 'logical_row',  1, @() cumsum(F.log_row));
nk_probe_err('cumsum', 'E', 'no_args',  1, @() cumsum());
nk_probe_err('cumsum', 'E', 'bad_dim0', 1, @() cumsum(F.mat, 0));
nk_probe_err('cumsum', 'E', 'bad_flag', 1, @() cumsum(F.mat, '__bad__'));

%% 4. cumprod
nk_probe('cumprod', 'A', 'default_mat',  1, @() cumprod(F.mat));
nk_probe('cumprod', 'A', 'dim2',         1, @() cumprod(F.mat, 2));
nk_probe('cumprod', 'B', 'reverse_dim2', 1, @() cumprod(F.mat, 2, 'reverse'));
nk_probe('cumprod', 'B', 'omitnan',      1, @() cumprod(F.nan_row, 'omitnan'));
nk_probe('cumprod', 'B', 'str_rev_omit', 1, @() cumprod(F.nan_mat, 1, "reverse", "omitmissing"));
nk_probe('cumprod', 'D', 'row_1xn',      1, @() cumprod(F.row));
nk_probe('cumprod', 'D', 'empty_3x0',    1, @() cumprod(F.e30));
nk_probe('cumprod', 'D', 'single_pres',  1, @() cumprod(F.sng));
nk_probe('cumprod', 'D', 'complex_row',  1, @() cumprod(F.cplx_row));
nk_probe_err('cumprod', 'E', 'no_args', 1, @() cumprod());
nk_probe_err('cumprod', 'E', 'bad_dim', 1, @() cumprod(F.mat, -2));

%% 5. mean
nk_probe('mean', 'A', 'default_mat',  1, @() mean(F.mat));
nk_probe('mean', 'A', 'dim2',         1, @() mean(F.mat, 2));
nk_probe('mean', 'A', 'vecdim_23',    1, @() mean(F.nd3, [2 3]));
nk_probe('mean', 'A', 'all_flag',     1, @() mean(F.mat, 'all'));
nk_probe('mean', 'B', 'omitnan',      1, @() mean(F.nan_mat, 'omitnan'));
nk_probe('mean', 'B', 'native_i16',   1, @() mean(F.i16, 'native'));
nk_probe('mean', 'B', 'double_sng',   1, @() mean(F.sng, 'double'));
nk_probe('mean', 'B', 'str_omitmiss', 1, @() mean(F.nan_row, "OmitMissing"));
nk_probe('mean', 'D', 'row_1xn',      1, @() mean(F.row));
nk_probe('mean', 'D', 'col_nx1',      1, @() mean(F.col));
nk_probe('mean', 'D', 'empty_0x0',    1, @() mean(F.e00));
nk_probe('mean', 'D', 'empty_0x3',    1, @() mean(F.e03));
nk_probe('mean', 'D', 'single_pres',  1, @() mean(F.sng));
nk_probe('mean', 'D', 'complex_mat',  1, @() mean(F.cplx));
nk_probe_err('mean', 'E', 'no_args',  1, @() mean());
nk_probe_err('mean', 'E', 'bad_dim0', 1, @() mean(F.mat, 0));
nk_probe_err('mean', 'E', 'bad_flag', 1, @() mean(F.mat, '__bad__'));

%% 6. median
nk_probe('median', 'A', 'default_mat',  1, @() median(F.mat));
nk_probe('median', 'A', 'dim2',         1, @() median(F.mat, 2));
nk_probe('median', 'A', 'vecdim_12',    1, @() median(F.nd3, [1 2]));
nk_probe('median', 'A', 'all_flag',     1, @() median(F.mat, 'all'));
nk_probe('median', 'B', 'omitnan',      1, @() median(F.nan_mat, 'omitnan'));
nk_probe('median', 'B', 'includenan',   1, @() median(F.nan_row, 'includenan'));
nk_probe('median', 'B', 'str_omitmiss', 1, @() median(F.nan_row, "OmitMissing"));
nk_probe('median', 'D', 'odd_row',      1, @() median(F.row));
nk_probe('median', 'D', 'even_row',     1, @() median([4.0, 1.0, 9.0, 2.0]));
nk_probe('median', 'D', 'empty_0x0',    1, @() median(F.e00));
nk_probe('median', 'D', 'single_pres',  1, @() median(F.sng));
nk_probe('median', 'D', 'int16_pres',   1, @() median(F.i16));
nk_probe_err('median', 'E', 'no_args',  1, @() median());
nk_probe_err('median', 'E', 'bad_dim0', 1, @() median(F.mat, 0));
nk_probe_err('median', 'E', 'bad_flag', 1, @() median(F.mat, '__bad__'));

%% 7. mode
nk_probe('mode', 'A', 'default_mat',   1, @() mode([3, 1, 3, 2; 1, 2, 2, 3; 3, 2, 1, 2]));
nk_probe('mode', 'A', 'dim2',          1, @() mode([3, 1, 3, 2; 1, 2, 2, 3], 2));
nk_probe('mode', 'A', 'all_flag',      1, @() mode([3, 1, 3; 2, 3, 1], 'all'));
nk_probe('mode', 'A', 'vecdim_12',     1, @() mode(reshape([2, 1, 2, 3, 2, 1, 3, 3], 2, 2, 2), [1 2]));
nk_probe('mode', 'B', 'str_all',       1, @() mode([3, 1, 3; 2, 3, 1], "ALL"));
nk_probe('mode', 'C', 'nout2_freq',    2, @() mode([3, 1, 3, 1, 2]));
nk_probe('mode', 'C', 'nout3_ties',    3, @() mode([3, 1, 3, 1, 2; 4, 4, 4, 2, 5], 2));
nk_probe('mode', 'D', 'single_pres',   1, @() mode(single([2, 5, 2, 1])));
nk_probe('mode', 'D', 'nan_ignored',   1, @() mode([NaN, 4, 2, 4, NaN]));
nk_probe('mode', 'D', 'empty_0x3',     1, @() mode(F.e03));
nk_probe_err('mode', 'E', 'no_args',       1, @() mode());
nk_probe_err('mode', 'E', 'bad_dim0',      1, @() mode(F.mat, 0));
nk_probe_err('mode', 'E', 'too_many_outs', 4, @() mode(F.row));

%% 8. std
nk_probe('std', 'A', 'w0_default',   1, @() std(F.mat));
nk_probe('std', 'A', 'w1_pop',       1, @() std(F.mat, 1));
nk_probe('std', 'A', 'weight_vec',   1, @() std(F.mat, [0.2, 0.5, 0.3], 1));
nk_probe('std', 'A', 'w0_dim2',      1, @() std(F.mat, 0, 2));
nk_probe('std', 'A', 'w0_all',       1, @() std(F.mat, 0, 'all'));
nk_probe('std', 'A', 'vecdim_12',    1, @() std(F.nd3, 1, [1 2]));
nk_probe('std', 'B', 'omitnan_1arg', 1, @() std(F.nan_mat, 'omitnan'));
nk_probe('std', 'B', 'str_omitnan',  1, @() std(F.nan_mat, 1, 2, "OmitNaN"));
nk_probe('std', 'C', 'nout2_mean',   2, @() std(F.mat, 0, 2));
nk_probe('std', 'C', 'nout2_wvec',   2, @() std(F.mat, [0.2, 0.5, 0.3], 1));
nk_probe('std', 'D', 'row_1xn',      1, @() std(F.row));
nk_probe('std', 'D', 'empty_0x0',    1, @() std(F.e00));
nk_probe('std', 'D', 'single_pres',  1, @() std(F.sng));
nk_probe('std', 'D', 'complex_mat',  1, @() std(F.cplx));
nk_probe_err('std', 'E', 'no_args',       1, @() std());
nk_probe_err('std', 'E', 'bad_weight_2',  1, @() std(F.mat, 2));
nk_probe_err('std', 'E', 'bad_dim0',      1, @() std(F.mat, 0, 0));
nk_probe_err('std', 'E', 'too_many_outs', 3, @() std(F.mat));

%% 9. var
nk_probe('var', 'A', 'w0_default',   1, @() var(F.mat));
nk_probe('var', 'A', 'w1_pop',       1, @() var(F.mat, 1));
nk_probe('var', 'A', 'weight_vec',   1, @() var(F.mat, [0.2, 0.5, 0.3], 1));
nk_probe('var', 'A', 'w0_dim2',      1, @() var(F.mat, 0, 2));
nk_probe('var', 'A', 'w0_all',       1, @() var(F.mat, 0, 'all'));
nk_probe('var', 'A', 'vecdim_23',    1, @() var(F.nd3, 0, [2 3]));
nk_probe('var', 'B', 'omitnan',      1, @() var(F.nan_mat, 'omitnan'));
nk_probe('var', 'B', 'str_omitmiss', 1, @() var(F.nan_row, 1, "OmitMissing"));
nk_probe('var', 'C', 'nout2_mean',   2, @() var(F.mat, 0, 2));
nk_probe('var', 'C', 'nout2_omit',   2, @() var(F.nan_mat, 1, 1, 'omitnan'));
nk_probe('var', 'D', 'col_nx1',      1, @() var(F.col));
nk_probe('var', 'D', 'single_pres',  1, @() var(F.sng));
nk_probe('var', 'D', 'complex_mat',  1, @() var(F.cplx));
nk_probe('var', 'D', 'empty_0x3',    1, @() var(F.e03));
nk_probe_err('var', 'E', 'no_args',       1, @() var());
nk_probe_err('var', 'E', 'bad_dim_neg',   1, @() var(F.mat, 0, -1));
nk_probe_err('var', 'E', 'too_many_outs', 3, @() var(F.mat));

%% 10. min
nk_probe('min', 'A', 'unary_mat',     1, @() min(F.mat));
nk_probe('min', 'A', 'binary_elem',   1, @() min(F.mat, F.mat2));
nk_probe('min', 'A', 'binary_scal',   1, @() min(F.mat, 0.0));
nk_probe('min', 'A', 'empty_ph_dim2', 1, @() min(F.mat, [], 2));
nk_probe('min', 'A', 'empty_ph_all',  1, @() min(F.mat, [], 'all'));
nk_probe('min', 'A', 'vecdim_13',     1, @() min(F.nd3, [], [1 3]));
nk_probe('min', 'B', 'omitnan_dim1',  1, @() min(F.nan_mat, [], 1, 'omitnan'));
nk_probe('min', 'B', 'includenan',    1, @() min(F.nan_row, [], 'includenan'));
nk_probe('min', 'B', 'bin_includenan',1, @() min(F.nan_row, 0.0, "includenan"));
nk_probe('min', 'B', 'cmp_abs',       1, @() min(F.row, [], 'ComparisonMethod', 'abs'));
nk_probe('min', 'B', 'cmp_real_nv',   1, @() min(F.cplx_row, [], ComparisonMethod="real"));
nk_probe('min', 'C', 'nout2_default', 2, @() min(F.mat));
nk_probe('min', 'C', 'nout2_dim2',    2, @() min(F.mat, [], 2));
nk_probe('min', 'C', 'nout2_linear',  2, @() min(F.mat, [], 2, 'linear'));
nk_probe('min', 'C', 'nout2_all',     2, @() min(F.mat, [], 'all'));
nk_probe('min', 'D', 'row_1xn',       1, @() min(F.row));
nk_probe('min', 'D', 'empty_0x0',     1, @() min(F.e00));
nk_probe('min', 'D', 'empty_0x3',     1, @() min(F.e03));
nk_probe('min', 'D', 'single_pres',   1, @() min(F.sng));
nk_probe('min', 'D', 'complex_abs',   1, @() min(F.cplx_row));
nk_probe('min', 'D', 'int16_pres',    1, @() min(F.i16));
nk_probe_err('min', 'E', 'no_args',       1, @() min());
nk_probe_err('min', 'E', 'bin_with_dim',  1, @() min(F.mat, F.mat2, 2));
nk_probe_err('min', 'E', 'bin_nout2',     2, @() min(F.mat, F.mat2));
nk_probe_err('min', 'E', 'bad_dim0',      1, @() min(F.mat, [], 0));
nk_probe_err('min', 'E', 'dangling_nv',   1, @() min(F.row, [], 'ComparisonMethod'));

%% 11. max
nk_probe('max', 'A', 'unary_mat',     1, @() max(F.mat));
nk_probe('max', 'A', 'binary_elem',   1, @() max(F.mat, F.mat2));
nk_probe('max', 'A', 'binary_scal',   1, @() max(F.mat, 2.0));
nk_probe('max', 'A', 'empty_ph_dim2', 1, @() max(F.mat, [], 2));
nk_probe('max', 'A', 'empty_ph_all',  1, @() max(F.mat, [], 'all'));
nk_probe('max', 'A', 'vecdim_13',     1, @() max(F.nd3, [], [1 3]));
nk_probe('max', 'B', 'omitnan_dim2',  1, @() max(F.nan_mat, [], 2, 'omitnan'));
nk_probe('max', 'B', 'str_omitmiss',  1, @() max(F.nan_row, [], "OmitMissing"));
nk_probe('max', 'B', 'cmp_abs',       1, @() max([-9.0, 4.0, -2.0, 5.0], [], 'ComparisonMethod', 'abs'));
nk_probe('max', 'B', 'cmp_real_nv',   1, @() max(F.cplx, [], 1, ComparisonMethod="real"));
nk_probe('max', 'C', 'nout2_default', 2, @() max(F.mat));
nk_probe('max', 'C', 'nout2_linear',  2, @() max(F.mat, [], 2, 'linear'));
nk_probe('max', 'C', 'nout2_veclin',  2, @() max(F.nd3, [], [1 2], 'linear'));
nk_probe('max', 'D', 'col_nx1',       1, @() max(F.col));
nk_probe('max', 'D', 'empty_0x3',     1, @() max(F.e03));
nk_probe('max', 'D', 'single_pres',   1, @() max(F.sng));
nk_probe('max', 'D', 'complex_row',   1, @() max(F.cplx_row));
nk_probe('max', 'D', 'sparse_mat',    1, @() max(F.sp));
nk_probe_err('max', 'E', 'no_args',      1, @() max());
nk_probe_err('max', 'E', 'bin_with_dim', 1, @() max(F.mat, F.mat2, 1));
nk_probe_err('max', 'E', 'bad_flag',     1, @() max(F.mat, [], '__bad__'));

%% 12. bounds
nk_probe('bounds', 'A', 'mat_dim1',     2, @() bounds(F.mat));
nk_probe('bounds', 'A', 'mat_dim2',     2, @() bounds(F.mat, 2));
nk_probe('bounds', 'A', 'all_flag',     2, @() bounds(F.mat, 'all'));
nk_probe('bounds', 'A', 'vecdim_12',    2, @() bounds(F.nd3, [1 2]));
nk_probe('bounds', 'B', 'omitnan',      2, @() bounds(F.nan_mat, 'omitnan'));
nk_probe('bounds', 'B', 'includenan',   2, @() bounds(F.nan_row, 'includenan'));
nk_probe('bounds', 'B', 'str_omitmiss', 2, @() bounds(F.nan_mat, 2, "OmitMissing"));
nk_probe('bounds', 'C', 'nout1_minonly',1, @() bounds(F.row));
nk_probe('bounds', 'C', 'nout2_both',   2, @() bounds(F.row));
nk_probe('bounds', 'D', 'single_pres',  2, @() bounds(F.sng));
nk_probe('bounds', 'D', 'int16_pres',   2, @() bounds(F.i16));
nk_probe('bounds', 'D', 'empty_0x3',    2, @() bounds(F.e03));
nk_probe_err('bounds', 'E', 'no_args',       1, @() bounds());
nk_probe_err('bounds', 'E', 'bad_dim0',      2, @() bounds(F.mat, 0));
nk_probe_err('bounds', 'E', 'too_many_outs', 3, @() bounds(F.mat));

%% 13. cummin
nk_probe('cummin', 'A', 'default_mat',  1, @() cummin(F.mat));
nk_probe('cummin', 'A', 'dim2',         1, @() cummin(F.mat, 2));
nk_probe('cummin', 'B', 'reverse',      1, @() cummin(F.mat, 1, 'reverse'));
nk_probe('cummin', 'B', 'omitnan',      1, @() cummin(F.nan_row, 'omitnan'));
nk_probe('cummin', 'B', 'includenan',   1, @() cummin(F.nan_row, 'includenan'));
nk_probe('cummin', 'B', 'str_rev_omit', 1, @() cummin(F.nan_mat, 2, "reverse", "OmitMissing"));
nk_probe_err('cummin', 'E', 'err_nout2', 2, @() cummin(F.row));
nk_probe('cummin', 'B', 'mat_dim2_rev',  1, @() cummin(F.mat, 2, 'reverse'));
nk_probe('cummin', 'D', 'col_nx1',      1, @() cummin(F.col));
nk_probe('cummin', 'D', 'empty_0x3',    1, @() cummin(F.e03));
nk_probe('cummin', 'D', 'single_pres',  1, @() cummin(F.sng));
nk_probe('cummin', 'D', 'int16_pres',   1, @() cummin(F.i16));
nk_probe_err('cummin', 'E', 'no_args',       1, @() cummin());
nk_probe_err('cummin', 'E', 'bad_dim0',      1, @() cummin(F.mat, 0));
nk_probe_err('cummin', 'E', 'too_many_outs', 3, @() cummin(F.row));

%% 14. cummax
nk_probe('cummax', 'A', 'default_mat',  1, @() cummax(F.mat));
nk_probe('cummax', 'A', 'dim2',         1, @() cummax(F.mat, 2));
nk_probe('cummax', 'B', 'reverse_dim2', 1, @() cummax(F.mat, 2, 'reverse'));
nk_probe('cummax', 'B', 'omitnan',      1, @() cummax(F.nan_row, 'omitnan'));
nk_probe('cummax', 'B', 'str_rev_omit', 1, @() cummax(F.nan_row, "reverse", "OmitNaN"));
nk_probe_err('cummax', 'E', 'err_nout2', 2, @() cummax(F.row));
nk_probe('cummax', 'B', 'nan_omit_1out', 1, @() cummax(F.nan_row, 'omitnan'));
nk_probe('cummax', 'D', 'single_row',   1, @() cummax(F.sng_row));
nk_probe('cummax', 'D', 'empty_3x0',    1, @() cummax(F.e30));
nk_probe('cummax', 'D', 'int32_pres',   1, @() cummax(F.i32));
nk_probe_err('cummax', 'E', 'no_args',  1, @() cummax());
nk_probe_err('cummax', 'E', 'bad_flag', 1, @() cummax(F.mat, '__bad__'));

%% 15. any
nk_probe('any', 'A', 'default_mat', 1, @() any(F.log_mat));
nk_probe('any', 'A', 'dim2',        1, @() any(F.log_mat, 2));
nk_probe('any', 'A', 'all_flag',    1, @() any(F.log_mat, 'all'));
nk_probe('any', 'A', 'vecdim_12',   1, @() any(reshape([0, 0, 1, 0, 0, 0, 0, 0], 2, 2, 2), [1 2]));
nk_probe('any', 'B', 'str_all',     1, @() any(F.log_mat, "ALL"));
nk_probe('any', 'D', 'row_1xn',     1, @() any(F.log_row));
nk_probe('any', 'D', 'empty_0x0',   1, @() any(F.e00));
nk_probe('any', 'D', 'empty_0x3',   1, @() any(F.e03));
nk_probe('any', 'D', 'nan_nonzero', 1, @() any([0.0, NaN, 0.0]));
nk_probe('any', 'D', 'sparse_mat',  1, @() any(F.sp));
nk_probe_err('any', 'E', 'no_args',  1, @() any());
nk_probe_err('any', 'E', 'bad_dim0', 1, @() any(F.log_mat, 0));
nk_probe_err('any', 'E', 'bad_flag', 1, @() any(F.log_mat, '__bad__'));

%% 16. all
nk_probe('all', 'A', 'default_mat', 1, @() all(F.log_mat));
nk_probe('all', 'A', 'dim2',        1, @() all(F.log_mat, 2));
nk_probe('all', 'A', 'all_flag',    1, @() all(F.log_mat, 'all'));
nk_probe('all', 'A', 'vecdim_12',   1, @() all(reshape([1, 1, 1, 1, 1, 0, 1, 1], 2, 2, 2), [1 2]));
nk_probe('all', 'B', 'str_all',     1, @() all(F.log_mat, "ALL"));
nk_probe('all', 'D', 'row_1xn',     1, @() all(F.log_row));
nk_probe('all', 'D', 'empty_0x0',   1, @() all(F.e00));
nk_probe('all', 'D', 'empty_0x3',   1, @() all(F.e03));
nk_probe('all', 'D', 'nan_nonzero', 1, @() all([2.0, NaN, -1.0]));
nk_probe('all', 'D', 'int32_mat',   1, @() all(F.i32));
nk_probe_err('all', 'E', 'no_args', 1, @() all());
nk_probe_err('all', 'E', 'bad_dim', 1, @() all(F.log_mat, -1));

%% 17. find
nk_probe('find', 'A', 'unary_mat',     1, @() find(F.log_mat));
nk_probe('find', 'A', 'k_limit',       1, @() find(F.log_mat, 3));
nk_probe('find', 'A', 'k_first',       1, @() find(F.log_mat, 2, 'first'));
nk_probe('find', 'A', 'k_last',        1, @() find(F.log_mat, 2, 'last'));
nk_probe('find', 'B', 'str_last',      1, @() find(F.log_mat, 2, "LAST"));
nk_probe('find', 'C', 'nout2_rc',      2, @() find(F.log_mat));
nk_probe('find', 'C', 'nout3_rcv_sp',  3, @() find(F.sp));
nk_probe('find', 'C', 'nout3_k_last',  3, @() find([0, 3.5, 0, -1.5], 1, 'last'));
nk_probe('find', 'D', 'row_orient',    1, @() find([0, 4, 0, -2, 5]));
nk_probe('find', 'D', 'col_orient',    1, @() find([0; 4; 0; -2; 5]));
nk_probe('find', 'D', 'empty_0x0',     1, @() find(F.e00));
nk_probe('find', 'D', 'empty_0x3',     1, @() find(F.e03));
nk_probe('find', 'D', 'single_val3',   3, @() find(single([0, 2.5, 0, -1.0])));
nk_probe_err('find', 'E', 'no_args',       1, @() find());
nk_probe_err('find', 'E', 'k_zero',        1, @() find(F.log_mat, 0));
nk_probe_err('find', 'E', 'bad_dir',       1, @() find(F.log_mat, 2, '__bad__'));
nk_probe_err('find', 'E', 'too_many_outs', 4, @() find(F.log_mat));

%% 18. corrcoef
nk_probe('corrcoef', 'A', 'single_mat',    1, @() corrcoef(F.sq));
nk_probe('corrcoef', 'A', 'two_vecs',      1, @() corrcoef(F.row, F.col));
nk_probe('corrcoef', 'B', 'rows_complete', 1, @() corrcoef([1, 2; NaN, 5; 3, 4; 4, 8; 5, 9], 'Rows', 'complete'));
nk_probe('corrcoef', 'B', 'rows_pairwise', 1, @() corrcoef([1, 2, 3; NaN, 5, 2; 3, 4, NaN; 4, 8, 7; 5, 9, 6], Rows="pairwise"));
nk_probe('corrcoef', 'B', 'alpha_nv_4out', 4, @() corrcoef([1, 2; 2, 5; 3, 4; 4, 8; 5, 9], Alpha=0.01));
nk_probe('corrcoef', 'C', 'nout2_pval',    2, @() corrcoef([1, 2; 2, 5; 3, 4; 4, 8; 5, 9]));
nk_probe('corrcoef', 'D', 'single_pres',   1, @() corrcoef(single([1, 2; 2, 5; 3, 4; 4, 8])));
nk_probe_err('corrcoef', 'E', 'no_args',      1, @() corrcoef());
nk_probe_err('corrcoef', 'E', 'bad_rows_val', 1, @() corrcoef(F.sq, 'Rows', '__bad__'));
nk_probe_err('corrcoef', 'E', 'size_mismatch',1, @() corrcoef(F.row, [1.0, 2.0]));
nk_probe_err('corrcoef', 'E', 'dangling_nv',  1, @() corrcoef(F.sq, 'Alpha'));

%% 19. cov
nk_probe('cov', 'A', 'mat_w0',        1, @() cov(F.mat));
nk_probe('cov', 'A', 'mat_w1',        1, @() cov(F.mat, 1));
nk_probe('cov', 'A', 'two_vecs_w0',   1, @() cov(F.row, F.col));
nk_probe('cov', 'A', 'two_vecs_w1',   1, @() cov(F.row, F.col, 1));
nk_probe('cov', 'B', 'omitrows',      1, @() cov([1, 2; NaN, 5; 3, 4; 4, 8], 'omitrows'));
nk_probe('cov', 'B', 'partialrows',   1, @() cov(F.nan_mat, "partialrows"));
nk_probe('cov', 'B', 'includenan_w1', 1, @() cov(F.nan_mat, 1, 'includenan'));
nk_probe('cov', 'D', 'vec_scalar',    1, @() cov(F.row));
nk_probe('cov', 'D', 'single_pres',   1, @() cov(F.sng));
nk_probe('cov', 'D', 'complex_mat',   1, @() cov(F.cplx));
nk_probe_err('cov', 'E', 'no_args',       1, @() cov());
nk_probe_err('cov', 'E', 'size_mismatch', 1, @() cov(F.row, [1.0, 2.0, 3.0]));
nk_probe_err('cov', 'E', 'bad_flag',      1, @() cov(F.mat, '__bad__'));

%% 20. rmmissing
nk_probe('rmmissing', 'A', 'vec_default', 1, @() rmmissing(F.nan_row));
nk_probe('rmmissing', 'A', 'mat_dim1',    1, @() rmmissing([1, 2, 3; 4, NaN, 6; 7, 8, 9], 1));
nk_probe('rmmissing', 'A', 'mat_dim2',    1, @() rmmissing([1, 2, 3; 4, NaN, 6; 7, 8, 9], 2));
nk_probe('rmmissing', 'B', 'min_num_nv',  1, @() rmmissing([1, 2, 3; 4, NaN, 6; NaN, NaN, 9], 'MinNumMissing', 2));
nk_probe('rmmissing', 'B', 'min_num_eq',  1, @() rmmissing([1, NaN, 3; 4, NaN, 6], 2, MinNumMissing=2));
nk_probe('rmmissing', 'C', 'nout2_mat',   2, @() rmmissing([1, 2, 3; 4, NaN, 6; 7, 8, 9]));
nk_probe('rmmissing', 'C', 'nout2_vec',   2, @() rmmissing(F.nan_row));
nk_probe('rmmissing', 'D', 'str_missing', 1, @() rmmissing(F.str_miss));
nk_probe('rmmissing', 'D', 'single_vec',  1, @() rmmissing(single([1.0, NaN, 3.5])));
nk_probe_err('rmmissing', 'E', 'no_args',  1, @() rmmissing());
nk_probe_err('rmmissing', 'E', 'bad_dim0', 1, @() rmmissing(F.nan_row, 0));

%% 21. fillmissing
nk_probe('fillmissing', 'A', 'const_vec',     1, @() fillmissing(F.nan_row, 'constant', 0));
nk_probe('fillmissing', 'A', 'const_mat_d2',  1, @() fillmissing([1.0, NaN, 4.0; NaN, 2.0, 6.0], 'constant', -1.0, 2));
nk_probe('fillmissing', 'B', 'previous',      1, @() fillmissing(F.nan_row, 'previous'));
nk_probe('fillmissing', 'B', 'next',          1, @() fillmissing(F.nan_row, 'next'));
nk_probe('fillmissing', 'B', 'str_linear',    1, @() fillmissing([1.0, NaN, 5.0, NaN, 9.0], "linear"));
nk_probe('fillmissing', 'B', 'endvals_nv',    1, @() fillmissing(F.nan_row, 'nearest', EndValues="none"));
nk_probe('fillmissing', 'C', 'nout2_const',   2, @() fillmissing(F.nan_row, 'constant', 99.0));
nk_probe('fillmissing', 'C', 'nout2_linear',  2, @() fillmissing([1.0, NaN, 3.0, 7.0], 'linear'));
nk_probe('fillmissing', 'D', 'str_missing',   1, @() fillmissing(F.str_miss, 'constant', "FILLED"));
nk_probe('fillmissing', 'D', 'single_pres',   1, @() fillmissing(single([2.0, NaN, 6.0]), 'linear'));
nk_probe_err('fillmissing', 'E', 'no_args',    1, @() fillmissing());
nk_probe_err('fillmissing', 'E', 'one_arg',    1, @() fillmissing(F.nan_row));
nk_probe_err('fillmissing', 'E', 'bad_method', 1, @() fillmissing(F.nan_row, '__bad__'));

%% 22. normalize
nk_probe('normalize', 'A', 'default_zscore', 1, @() normalize(F.mat));
nk_probe('normalize', 'A', 'dim2',           1, @() normalize(F.mat, 2));
nk_probe('normalize', 'B', 'zscore_flag',    1, @() normalize(F.row, 'zscore'));
nk_probe('normalize', 'B', 'range_default',  1, @() normalize(F.row, 'range'));
nk_probe('normalize', 'B', 'range_bounds',   1, @() normalize(F.mat, 2, "range", [-1, 1]));
nk_probe('normalize', 'B', 'norm_p2',        1, @() normalize(F.mat, 'norm', 2));
nk_probe('normalize', 'B', 'norm_inf',       1, @() normalize(F.row, "norm", Inf));
nk_probe('normalize', 'C', 'nout3_cs',       3, @() normalize(F.mat));
nk_probe('normalize', 'D', 'single_pres',    1, @() normalize(F.sng));
nk_probe('normalize', 'D', 'nan_omit_def',   1, @() normalize([1.0, NaN, 3.0, 5.0]));
nk_probe_err('normalize', 'E', 'no_args',    1, @() normalize());
nk_probe_err('normalize', 'E', 'bad_dim0',   1, @() normalize(F.mat, 0));
nk_probe_err('normalize', 'E', 'bad_method', 1, @() normalize(F.mat, '__bad__'));
