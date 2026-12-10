% SPDX-License-Identifier: 0BSD
% MATLAB R2025b 5-Axis API Conformance Suite — Stats 01: Descriptive, Moving & Missing Data Stats
% Axes: A (overloads/dims), B (flags/string/NV), C (multi-nargout), D (polymorphism), E (negative errors)

F = nk_api_fixtures();

pos_mat = [2.0, 4.0, 8.0, 1.0;
           3.0, 9.0, 27.0, 3.0;
           4.0, 16.0, 2.0, 8.0];
pos_nan = [2.0, NaN, 8.0;
           4.0, 6.0, NaN;
           NaN, 3.0, 2.0];
tie_vec = [5.0, 2.0, 5.0, 1.0, 2.0, 9.0, 2.0];
out_vec = [2.0, 2.5, 2.1, 100.0, 2.3, 1.9, -80.0, 2.2, 2.4];
out_mat = [1.0,  2.0,  3.0;
           1.2, 50.0,  3.1;
           0.9,  2.1,  2.9;
           1.1,  1.9, -40.0;
           1.0,  2.2,  3.0];
grp_num = [1; 2; 1; 2; 3; 3];
grp_dat = [10.0, 1.0;
           20.0, 4.0;
           14.0, 3.0;
           24.0, 6.0;
           30.0, 5.0;
           36.0, 7.0];

%% 1. bounds
nk_probe('bounds', 'A', 'default_mat',  1, @() bounds(F.mat));
nk_probe('bounds', 'A', 'dim2',         2, @() bounds(F.mat, 2));
nk_probe('bounds', 'A', 'vecdim_13',    2, @() bounds(F.nd3, [1 3]));
nk_probe('bounds', 'A', 'all_flag',     2, @() bounds(F.mat, 'all'));
nk_probe('bounds', 'B', 'omitnan',      2, @() bounds(F.nan_mat, 'omitnan'));
nk_probe('bounds', 'B', 'includenan',   2, @() bounds(F.nan_row, 'includenan'));
nk_probe('bounds', 'C', 'nout2_row',    2, @() bounds(F.row));
nk_probe('bounds', 'D', 'single_mat',   2, @() bounds(F.sng));
nk_probe('bounds', 'D', 'int16_mat',    2, @() bounds(F.i16));
nk_probe('bounds', 'D', 'empty_0x3',    2, @() bounds(F.e03));
nk_probe_err('bounds', 'E', 'no_args',       1, @() bounds());
nk_probe_err('bounds', 'E', 'bad_dim0',      1, @() bounds(F.mat, 0));
nk_probe_err('bounds', 'E', 'too_many_outs', 3, @() bounds(F.mat));

%% 2. std
nk_probe('std', 'A', 'default_mat',  1, @() std(F.mat));
nk_probe('std', 'A', 'w0_dim2',      1, @() std(F.mat, 0, 2));
nk_probe('std', 'A', 'w1_dim1',      1, @() std(F.mat, 1, 1));
nk_probe('std', 'A', 'weights_vec',  1, @() std(F.mat, [1; 2; 1], 1));
nk_probe('std', 'A', 'vecdim_12',    1, @() std(F.nd3, 0, [1 2]));
nk_probe('std', 'A', 'all_flag',     1, @() std(F.mat, 0, 'all'));
nk_probe('std', 'B', 'omitnan',      1, @() std(F.nan_mat, 0, 1, 'omitnan'));
nk_probe('std', 'B', 'includenan',   1, @() std(F.nan_row, 'includenan'));
nk_probe('std', 'C', 'nout2_std_mu', 2, @() std(F.mat, 0, 2));
nk_probe('std', 'D', 'single_mat',   1, @() std(F.sng), 1e-6);
nk_probe('std', 'D', 'complex_row',  1, @() std(F.cplx_row));
nk_probe('std', 'D', 'sparse_mat',   1, @() std(F.sp));
nk_probe('std', 'D', 'empty_0x0',    1, @() std(F.e00));
nk_probe_err('std', 'E', 'no_args',  1, @() std());
nk_probe_err('std', 'E', 'bad_w',    1, @() std(F.mat, 2));
nk_probe_err('std', 'E', 'int_type', 1, @() std(F.i32));

%% 3. var
nk_probe('var', 'A', 'default_mat',  1, @() var(F.mat));
nk_probe('var', 'A', 'w0_dim2',      1, @() var(F.mat, 0, 2));
nk_probe('var', 'A', 'w1_dim1',      1, @() var(F.mat, 1, 1));
nk_probe('var', 'A', 'weights_vec',  1, @() var(F.mat, [1, 2, 1, 3], 2));
nk_probe('var', 'A', 'vecdim_23',    1, @() var(F.nd3, 1, [2 3]));
nk_probe('var', 'A', 'all_flag',     1, @() var(F.mat, 0, 'all'));
nk_probe('var', 'B', 'omitnan',      1, @() var(F.nan_mat, 0, 1, 'omitnan'));
nk_probe('var', 'B', 'includenan',   1, @() var(F.nan_row, 'includenan'));
nk_probe('var', 'C', 'nout2_var_mu', 2, @() var(F.mat, 0, 1));
nk_probe('var', 'D', 'single_mat',   1, @() var(F.sng), 1e-5);
nk_probe('var', 'D', 'complex_mat',  1, @() var(F.cplx));
nk_probe('var', 'D', 'sparse_mat',   1, @() var(F.sp));
nk_probe('var', 'D', 'empty_0x0',    1, @() var(F.e00));
nk_probe_err('var', 'E', 'no_args',  1, @() var());
nk_probe_err('var', 'E', 'neg_w',    1, @() var(F.mat, [-1; 2; 1]));
nk_probe_err('var', 'E', 'int_type', 1, @() var(F.i16));

%% 4. cov
nk_probe('cov', 'A', 'vec_1d',       1, @() cov(F.row));
nk_probe('cov', 'A', 'mat_2d',       1, @() cov(F.mat));
nk_probe('cov', 'A', 'two_vecs',     1, @() cov(F.row, F.col));
nk_probe('cov', 'A', 'norm_n_w1',    1, @() cov(F.mat, 1));
nk_probe('cov', 'A', 'two_vecs_w1',  1, @() cov(F.row, F.col, 1));
nk_probe('cov', 'B', 'omitrows',     1, @() cov([1, 2; NaN, 4; 3, 5; 6, 1], 'omitrows'));
nk_probe('cov', 'B', 'partialrows',  1, @() cov([1, 2, 3; NaN, 4, 2; 3, 5, NaN; 6, 1, 4], 'partialrows'));
nk_probe('cov', 'B', 'w1_omitrows',  1, @() cov([1, 2; NaN, 4; 3, 5; 6, 1], 1, 'omitrows'));
nk_probe('cov', 'D', 'single_mat',   1, @() cov(F.sng), 1e-5);
nk_probe('cov', 'D', 'complex_mat',  1, @() cov(F.cplx));
nk_probe('cov', 'D', 'empty_0x0',    1, @() cov(F.e00));
nk_probe_err('cov', 'E', 'no_args',       1, @() cov());
nk_probe_err('cov', 'E', 'size_mismatch', 1, @() cov([1, 2], [1, 2, 3]));
nk_probe_err('cov', 'E', 'bad_flag',      1, @() cov(F.mat, '__bad__'));

%% 5. median
nk_probe('median', 'A', 'default_mat', 1, @() median(F.mat));
nk_probe('median', 'A', 'dim2',        1, @() median(F.mat, 2));
nk_probe('median', 'A', 'vecdim_12',   1, @() median(F.nd3, [1 2]));
nk_probe('median', 'A', 'all_flag',    1, @() median(F.mat, 'all'));
nk_probe('median', 'B', 'omitnan',     1, @() median(F.nan_mat, 'omitnan'));
nk_probe('median', 'B', 'includenan',  1, @() median(F.nan_row, 'includenan'));
nk_probe('median', 'D', 'even_row',    1, @() median([4.0, 1.0, 9.0, 2.0]));
nk_probe('median', 'D', 'single_mat',  1, @() median(F.sng));
nk_probe('median', 'D', 'int16_mat',   1, @() median(F.i16));
nk_probe('median', 'D', 'empty_0x0',   1, @() median(F.e00));
nk_probe_err('median', 'E', 'no_args',  1, @() median());
nk_probe_err('median', 'E', 'bad_dim0', 1, @() median(F.mat, 0));
nk_probe_err('median', 'E', 'bad_flag', 1, @() median(F.mat, '__bad__'));

%% 6. mode
nk_probe('mode', 'A', 'vec_ties',    1, @() mode(tie_vec));
nk_probe('mode', 'A', 'default_mat', 1, @() mode([1, 2, 2; 1, 3, 2; 4, 2, 5]));
nk_probe('mode', 'A', 'dim2',        1, @() mode([1, 2, 2; 3, 3, 1], 2));
nk_probe('mode', 'A', 'all_flag',    1, @() mode([1, 2, 2; 3, 2, 1], 'all'));
nk_probe('mode', 'C', 'nout2_mf',    2, @() mode(tie_vec));
nk_probe('mode', 'C', 'nout3_mfc',   3, @() mode([1, 2, 1, 2, 3]));
nk_probe('mode', 'D', 'single_vec',  1, @() mode(single(tie_vec)));
nk_probe('mode', 'D', 'int32_mat',   1, @() mode(int32([2, 2, 5; 2, 5, 5]), 2));
nk_probe('mode', 'D', 'empty_0x0',   1, @() mode(F.e00));
nk_probe_err('mode', 'E', 'no_args',       1, @() mode());
nk_probe_err('mode', 'E', 'bad_dim_neg',   1, @() mode(F.mat, -1));
nk_probe_err('mode', 'E', 'too_many_outs', 4, @() mode(tie_vec));

%% 7. nanmean
nk_probe('nanmean', 'A', 'nan_row',     1, @() nanmean(F.nan_row));
nk_probe('nanmean', 'A', 'nan_mat_d1',  1, @() nanmean(F.nan_mat));
nk_probe('nanmean', 'A', 'nan_mat_d2',  1, @() nanmean(F.nan_mat, 2));
nk_probe('nanmean', 'D', 'all_nan',     1, @() nanmean([NaN, NaN]));
nk_probe('nanmean', 'D', 'single_nan',  1, @() nanmean(single(F.nan_row)), 1e-6);
nk_probe('nanmean', 'D', 'empty_0x0',   1, @() nanmean(F.e00));
nk_probe_err('nanmean', 'E', 'no_args',       1, @() nanmean());
nk_probe_err('nanmean', 'E', 'too_many_args', 1, @() nanmean(F.nan_mat, 1, 2, 3));

%% 8. nanmedian
nk_probe('nanmedian', 'A', 'nan_row',    1, @() nanmedian(F.nan_row));
nk_probe('nanmedian', 'A', 'nan_mat_d1', 1, @() nanmedian(F.nan_mat));
nk_probe('nanmedian', 'A', 'nan_mat_d2', 1, @() nanmedian(F.nan_mat, 2));
nk_probe('nanmedian', 'D', 'all_nan',    1, @() nanmedian([NaN, NaN]));
nk_probe('nanmedian', 'D', 'single_nan', 1, @() nanmedian(single(F.nan_mat)));
nk_probe('nanmedian', 'D', 'empty_0x0',  1, @() nanmedian(F.e00));
nk_probe_err('nanmedian', 'E', 'no_args',       1, @() nanmedian());
nk_probe_err('nanmedian', 'E', 'too_many_outs', 2, @() nanmedian(F.nan_row));

%% 9. nanstd
nk_probe('nanstd', 'A', 'nan_row',    1, @() nanstd(F.nan_row));
nk_probe('nanstd', 'A', 'nan_mat_d1', 1, @() nanstd(F.nan_mat));
nk_probe('nanstd', 'A', 'w1_dim2',    1, @() nanstd(F.nan_mat, 1, 2));
nk_probe('nanstd', 'B', 'w0_dim2',    1, @() nanstd(F.nan_mat, 0, 2));
nk_probe('nanstd', 'D', 'all_nan',    1, @() nanstd([NaN, NaN]));
nk_probe('nanstd', 'D', 'single_nan', 1, @() nanstd(single(F.nan_row)), 1e-6);
nk_probe_err('nanstd', 'E', 'no_args', 1, @() nanstd());
nk_probe_err('nanstd', 'E', 'bad_w',   1, @() nanstd(F.nan_row, 2));

%% 10. nanvar
nk_probe('nanvar', 'A', 'nan_row',     1, @() nanvar(F.nan_row));
nk_probe('nanvar', 'A', 'nan_mat_d1',  1, @() nanvar(F.nan_mat));
nk_probe('nanvar', 'A', 'w1_dim2',     1, @() nanvar(F.nan_mat, 1, 2));
nk_probe('nanvar', 'B', 'weights_vec', 1, @() nanvar(F.nan_mat, [1; 2; 1], 1));
nk_probe('nanvar', 'D', 'all_nan',     1, @() nanvar([NaN, NaN]));
nk_probe('nanvar', 'D', 'single_nan',  1, @() nanvar(single(F.nan_row)), 1e-5);
nk_probe_err('nanvar', 'E', 'no_args', 1, @() nanvar());
nk_probe_err('nanvar', 'E', 'neg_w',   1, @() nanvar(F.nan_row, -1));

%% 11. nansum
nk_probe('nansum', 'A', 'nan_row',    1, @() nansum(F.nan_row));
nk_probe('nansum', 'A', 'nan_mat_d1', 1, @() nansum(F.nan_mat));
nk_probe('nansum', 'A', 'nan_mat_d2', 1, @() nansum(F.nan_mat, 2));
nk_probe('nansum', 'D', 'all_nan',    1, @() nansum([NaN, NaN]));
nk_probe('nansum', 'D', 'single_nan', 1, @() nansum(single(F.nan_row)));
nk_probe('nansum', 'D', 'empty_0x3',  1, @() nansum(F.e03));
nk_probe_err('nansum', 'E', 'no_args',       1, @() nansum());
nk_probe_err('nansum', 'E', 'too_many_outs', 2, @() nansum(F.nan_row));

%% 12. nancov
nk_probe('nancov', 'A', 'nan_vec',    1, @() nancov(F.nan_row));
nk_probe('nancov', 'A', 'nan_mat',    1, @() nancov([1, 2; NaN, 4; 3, 5; 6, 1]));
nk_probe('nancov', 'A', 'two_vecs',   1, @() nancov([1; NaN; 3; 5], [2; 4; 6; 1]));
nk_probe('nancov', 'B', 'w1_norm_n',  1, @() nancov([1, 2; NaN, 4; 3, 5; 6, 1], 1));
nk_probe('nancov', 'B', 'pairwise',   1, @() nancov([1, 2, 3; NaN, 4, 2; 3, 5, NaN; 6, 1, 4], 'pairwise'));
nk_probe('nancov', 'D', 'single_mat', 1, @() nancov(single([1, 2; NaN, 4; 3, 5; 6, 1])), 1e-5);
nk_probe_err('nancov', 'E', 'no_args',       1, @() nancov());
nk_probe_err('nancov', 'E', 'size_mismatch', 1, @() nancov([1, 2], [1, 2, 3]));

%% 13. prctile
nk_probe('prctile', 'A', 'vec_scalar_p', 1, @() prctile(F.row, 50));
nk_probe('prctile', 'A', 'vec_multi_p',  1, @() prctile(F.row, [0, 25, 50, 75, 100]));
nk_probe('prctile', 'A', 'mat_default',  1, @() prctile(F.mat, [25, 75]));
nk_probe('prctile', 'A', 'mat_dim2',     1, @() prctile(F.mat, [25, 75], 2));
nk_probe('prctile', 'B', 'all_flag',     1, @() prctile(F.mat, [10, 50, 90], 'all'));
nk_probe('prctile', 'B', 'vecdim_12',    1, @() prctile(F.nd3, 50, [1 2]));
nk_probe('prctile', 'D', 'nan_ignores',  1, @() prctile(F.nan_row, [25, 50, 75]));
nk_probe('prctile', 'D', 'single_row',   1, @() prctile(F.sng_row, [20, 80]), 1e-6);
nk_probe_err('prctile', 'E', 'no_args',  1, @() prctile());
nk_probe_err('prctile', 'E', 'p_gt_100', 1, @() prctile(F.row, 105));
nk_probe_err('prctile', 'E', 'p_lt_0',   1, @() prctile(F.row, -5));

%% 14. quantile
nk_probe('quantile', 'A', 'vec_scalar_q', 1, @() quantile(F.row, 0.5));
nk_probe('quantile', 'A', 'vec_int_n',    1, @() quantile([1, 2, 3, 4, 5, 6, 7, 8, 9], 3));
nk_probe('quantile', 'A', 'vec_multi_q',  1, @() quantile(F.row, [0.0, 0.25, 0.5, 0.75, 1.0]));
nk_probe('quantile', 'A', 'mat_dim2',     1, @() quantile(F.mat, [0.25, 0.75], 2));
nk_probe('quantile', 'B', 'all_flag',     1, @() quantile(F.mat, [0.1, 0.9], 'all'));
nk_probe('quantile', 'B', 'vecdim_13',    1, @() quantile(F.nd3, 0.5, [1 3]));
nk_probe('quantile', 'D', 'nan_ignores',  1, @() quantile(F.nan_row, [0.25, 0.75]));
nk_probe('quantile', 'D', 'single_mat',   1, @() quantile(F.sng, 0.5), 1e-6);
nk_probe_err('quantile', 'E', 'no_args', 1, @() quantile());
nk_probe_err('quantile', 'E', 'q_neg',   1, @() quantile(F.row, -0.1));
nk_probe_err('quantile', 'E', 'q_nonint_gt1', 1, @() quantile(F.row, 1.5));

%% 15. iqr
nk_probe('iqr', 'A', 'vec_1d',      1, @() iqr(F.row));
nk_probe('iqr', 'A', 'mat_default', 1, @() iqr(F.mat));
nk_probe('iqr', 'A', 'mat_dim2',    1, @() iqr(F.mat, 2));
nk_probe('iqr', 'B', 'all_flag',    1, @() iqr(F.mat, 'all'));
nk_probe('iqr', 'B', 'vecdim_12',   1, @() iqr(F.nd3, [1 2]));
nk_probe('iqr', 'D', 'nan_row',     1, @() iqr(F.nan_row));
nk_probe('iqr', 'D', 'single_mat',  1, @() iqr(F.sng), 1e-6);
nk_probe_err('iqr', 'E', 'no_args',  1, @() iqr());
nk_probe_err('iqr', 'E', 'bad_dim0', 1, @() iqr(F.mat, 0));

%% 16. range
nk_probe('range', 'A', 'vec_1d',      1, @() range(F.row));
nk_probe('range', 'A', 'mat_default', 1, @() range(F.mat));
nk_probe('range', 'A', 'mat_dim2',    1, @() range(F.mat, 2));
nk_probe('range', 'B', 'all_flag',    1, @() range(F.mat, 'all'));
nk_probe('range', 'B', 'vecdim_23',   1, @() range(F.nd3, [2 3]));
nk_probe('range', 'D', 'nan_mat',     1, @() range(F.nan_mat));
nk_probe('range', 'D', 'single_mat',  1, @() range(F.sng));
nk_probe_err('range', 'E', 'no_args',  1, @() range());
nk_probe_err('range', 'E', 'bad_dim0', 1, @() range(F.mat, 0));

%% 17. mad
nk_probe('mad', 'A', 'mean_ad_default', 1, @() mad(F.row));
nk_probe('mad', 'A', 'mean_ad_mat',     1, @() mad(F.mat, 0));
nk_probe('mad', 'A', 'median_ad_vec',   1, @() mad(F.row, 1));
nk_probe('mad', 'A', 'median_ad_dim2',  1, @() mad(F.mat, 1, 2));
nk_probe('mad', 'D', 'nan_row_f0',      1, @() mad(F.nan_row, 0));
nk_probe('mad', 'D', 'nan_row_f1',      1, @() mad(F.nan_row, 1));
nk_probe('mad', 'D', 'single_mat',      1, @() mad(F.sng, 0, 2), 1e-6);
nk_probe_err('mad', 'E', 'no_args',       1, @() mad());
nk_probe_err('mad', 'E', 'too_many_args', 1, @() mad(F.mat, 1, 2, 3));

%% 18. trimmean
nk_probe('trimmean', 'A', 'vec_p20',     1, @() trimmean([1, 2, 3, 4, 5, 6, 7, 8, 9, 100], 20));
nk_probe('trimmean', 'A', 'mat_default', 1, @() trimmean([1, 10; 2, 20; 3, 30; 4, 40; 50, 5], 40));
nk_probe('trimmean', 'A', 'mat_dim2',    1, @() trimmean(F.mat, 50, 2));
nk_probe('trimmean', 'B', 'flag_round',  1, @() trimmean([1, 2, 3, 4, 5, 20], 25, 'round', 2));
nk_probe('trimmean', 'B', 'flag_floor',  1, @() trimmean([1, 2, 3, 4, 5, 20], 25, 'floor', 2));
nk_probe('trimmean', 'B', 'flag_weight', 1, @() trimmean([1, 2, 3, 4, 5, 20], 25, 'weighted', 2));
nk_probe('trimmean', 'D', 'nan_ignores', 1, @() trimmean([1, NaN, 2, 3, 4, 50], 40));
nk_probe_err('trimmean', 'E', 'no_args',  1, @() trimmean());
nk_probe_err('trimmean', 'E', 'p_ge_100', 1, @() trimmean(F.row, 100));
nk_probe_err('trimmean', 'E', 'p_lt_0',   1, @() trimmean(F.row, -10));

%% 19. geomean
nk_probe('geomean', 'A', 'pos_vec',    1, @() geomean([1.0, 2.0, 4.0, 8.0]));
nk_probe('geomean', 'A', 'pos_mat_d1', 1, @() geomean(pos_mat));
nk_probe('geomean', 'A', 'pos_mat_d2', 1, @() geomean(pos_mat, 2));
nk_probe('geomean', 'B', 'all_flag',   1, @() geomean(pos_mat, 'all'));
nk_probe('geomean', 'B', 'omitnan',    1, @() geomean(pos_nan, 'omitnan'));
nk_probe('geomean', 'D', 'with_zero',  1, @() geomean([2.0, 0.0, 8.0]));
nk_probe('geomean', 'D', 'single_pos', 1, @() geomean(single(pos_mat)), 1e-5);
nk_probe_err('geomean', 'E', 'no_args', 1, @() geomean());
nk_probe_err('geomean', 'E', 'neg_val', 1, @() geomean([2.0, -1.0, 4.0]));

%% 20. harmmean
nk_probe('harmmean', 'A', 'pos_vec',    1, @() harmmean([1.0, 2.0, 4.0]));
nk_probe('harmmean', 'A', 'pos_mat_d1', 1, @() harmmean(pos_mat));
nk_probe('harmmean', 'A', 'pos_mat_d2', 1, @() harmmean(pos_mat, 2));
nk_probe('harmmean', 'B', 'all_flag',   1, @() harmmean(pos_mat, 'all'));
nk_probe('harmmean', 'B', 'omitnan',    1, @() harmmean(pos_nan, 'omitnan'));
nk_probe('harmmean', 'D', 'with_zero',  1, @() harmmean([2.0, 0.0, 4.0]));
nk_probe('harmmean', 'D', 'single_pos', 1, @() harmmean(single(pos_mat)), 1e-5);
nk_probe_err('harmmean', 'E', 'no_args', 1, @() harmmean());
nk_probe_err('harmmean', 'E', 'bad_dim', 1, @() harmmean(pos_mat, 0));

%% 21. skewness
nk_probe('skewness', 'A', 'vec_biased',   1, @() skewness(F.row));
nk_probe('skewness', 'A', 'mat_default',  1, @() skewness(F.mat));
nk_probe('skewness', 'A', 'mat_dim2',     1, @() skewness(F.mat, 1, 2));
nk_probe('skewness', 'B', 'unbiased_f0',  1, @() skewness([1.0, 2.0, 3.0, 5.0, 12.0], 0));
nk_probe('skewness', 'B', 'all_flag',     1, @() skewness(F.mat, 1, 'all'));
nk_probe('skewness', 'D', 'nan_ignores',  1, @() skewness([1.0, NaN, 2.0, 3.0, 10.0]));
nk_probe('skewness', 'D', 'single_row',   1, @() skewness(F.sng_row), 1e-5);
nk_probe_err('skewness', 'E', 'no_args',  1, @() skewness());
nk_probe_err('skewness', 'E', 'bad_flag', 1, @() skewness(F.row, 2));

%% 22. kurtosis
nk_probe('kurtosis', 'A', 'vec_biased',  1, @() kurtosis(F.row));
nk_probe('kurtosis', 'A', 'mat_default', 1, @() kurtosis([F.mat; 2.0, -3.0, 1.0, 4.0]));
nk_probe('kurtosis', 'A', 'mat_dim2',    1, @() kurtosis(F.mat, 1, 2));
nk_probe('kurtosis', 'B', 'unbiased_f0', 1, @() kurtosis([1.0, 2.0, 3.0, 5.0, 12.0], 0));
nk_probe('kurtosis', 'B', 'all_flag',    1, @() kurtosis(F.mat, 1, 'all'));
nk_probe('kurtosis', 'D', 'nan_ignores', 1, @() kurtosis([1.0, NaN, 2.0, 3.0, 10.0, 4.0]));
nk_probe('kurtosis', 'D', 'single_row',  1, @() kurtosis(F.sng_row), 1e-5);
nk_probe_err('kurtosis', 'E', 'no_args',  1, @() kurtosis());
nk_probe_err('kurtosis', 'E', 'bad_flag', 1, @() kurtosis(F.row, 3));

%% 23. moment
nk_probe('moment', 'A', 'order1_zero', 1, @() moment(F.row, 1));
nk_probe('moment', 'A', 'order2_varn', 1, @() moment(F.row, 2));
nk_probe('moment', 'A', 'order3_mat',  1, @() moment(F.mat, 3));
nk_probe('moment', 'A', 'order4_dim2', 1, @() moment(F.mat, 4, 2));
nk_probe('moment', 'B', 'all_flag',    1, @() moment(F.mat, 2, 'all'));
nk_probe('moment', 'D', 'nan_ignores', 1, @() moment(F.nan_row, 2));
nk_probe('moment', 'D', 'single_row',  1, @() moment(F.sng_row, 3), 1e-4);
nk_probe_err('moment', 'E', 'too_few_args', 1, @() moment(F.row));
nk_probe_err('moment', 'E', 'bad_dim0',     1, @() moment(F.mat, 2, 0));

%% 24. zscore
nk_probe('zscore', 'A', 'vec_default', 1, @() zscore(F.row));
nk_probe('zscore', 'A', 'mat_default', 1, @() zscore(F.mat));
nk_probe('zscore', 'A', 'flag1_dim2',  1, @() zscore(F.mat, 1, 2));
nk_probe('zscore', 'B', 'all_flag',    1, @() zscore(F.mat, 0, 'all'));
nk_probe('zscore', 'B', 'vecdim_12',   1, @() zscore(F.nd3, 0, [1 2]));
nk_probe('zscore', 'C', 'nout2_z_mu',  2, @() zscore(F.mat));
nk_probe('zscore', 'C', 'nout3_z_ms',  3, @() zscore(F.mat, 1, 2));
nk_probe('zscore', 'D', 'const_zero',  1, @() zscore([5.0, 5.0, 5.0]));
nk_probe('zscore', 'D', 'single_mat',  1, @() zscore(F.sng), 1e-6);
nk_probe_err('zscore', 'E', 'no_args',  1, @() zscore());
nk_probe_err('zscore', 'E', 'bad_flag', 1, @() zscore(F.row, 2));

%% 25. normalize
nk_probe('normalize', 'A', 'default_mat',  1, @() normalize(F.mat));
nk_probe('normalize', 'A', 'dim2',         1, @() normalize(F.mat, 2));
nk_probe('normalize', 'B', 'zscore_rob',   1, @() normalize(F.row, 'zscore', 'robust'));
nk_probe('normalize', 'B', 'norm_2',       1, @() normalize(F.mat, 2, 'norm', 2));
nk_probe('normalize', 'B', 'norm_inf',     1, @() normalize(F.row, 'norm', Inf));
nk_probe('normalize', 'B', 'center_mean',  1, @() normalize(F.mat, 'center', 'mean'));
nk_probe('normalize', 'B', 'scale_iqr',    1, @() normalize(F.row, 'scale', 'iqr'));
nk_probe('normalize', 'B', 'range_01',     1, @() normalize(F.mat, 'range'));
nk_probe('normalize', 'B', 'range_ab',     1, @() normalize(F.row, 'range', [-1, 1]));
nk_probe('normalize', 'B', 'medianiqr',    1, @() normalize(F.row, 'medianiqr'));
nk_probe('normalize', 'C', 'nout3_ncs',    3, @() normalize(F.mat, 2, 'zscore'));
nk_probe('normalize', 'D', 'nan_omit',     1, @() normalize(F.nan_row));
nk_probe('normalize', 'D', 'single_mat',   1, @() normalize(F.sng), 1e-6);
nk_probe_err('normalize', 'E', 'no_args',    1, @() normalize());
nk_probe_err('normalize', 'E', 'bad_method', 1, @() normalize(F.row, '__bad__'));

%% 26. rescale
nk_probe('rescale', 'A', 'default_01', 1, @() rescale(F.mat));
nk_probe('rescale', 'A', 'bounds_ab',  1, @() rescale(F.row, -2.0, 3.0));
nk_probe('rescale', 'B', 'input_min',  1, @() rescale([2.0, 4.0, 6.0], 0.0, 10.0, 'InputMin', 0.0, 'InputMax', 10.0));
nk_probe('rescale', 'B', 'col_minmax', 1, @() rescale(F.mat, 0.0, 1.0, 'InputMin', min(F.mat, [], 1), 'InputMax', max(F.mat, [], 1)));
nk_probe('rescale', 'D', 'nan_row',    1, @() rescale(F.nan_row, -1.0, 1.0));
nk_probe('rescale', 'D', 'int32_in',   1, @() rescale(F.i32));
nk_probe('rescale', 'D', 'single_in',  1, @() rescale(F.sng), 1e-6);
nk_probe_err('rescale', 'E', 'no_args',   1, @() rescale());
nk_probe_err('rescale', 'E', 'l_gt_u',    1, @() rescale(F.row, 5.0, 1.0));

%% 27. mink
nk_probe('mink', 'A', 'vec_k3',     1, @() mink(F.row, 3));
nk_probe('mink', 'A', 'mat_k2_d1',  1, @() mink(F.mat, 2));
nk_probe('mink', 'A', 'mat_k2_d2',  1, @() mink(F.mat, 2, 2));
nk_probe('mink', 'A', 'k_gt_len',   1, @() mink([3.0, 1.0], 5));
nk_probe('mink', 'A', 'k_zero',     1, @() mink(F.row, 0));
nk_probe('mink', 'B', 'cmp_abs',    2, @() mink([-4.0, 1.5, -0.5, 3.0], 2, 'ComparisonMethod', 'abs'));
nk_probe('mink', 'B', 'cmp_real',   1, @() mink(F.cplx_row, 2, 'ComparisonMethod', 'real'));
nk_probe('mink', 'C', 'nout2_bi',   2, @() mink(F.mat, 2, 2));
nk_probe('mink', 'D', 'nan_ignore', 2, @() mink(F.nan_row, 2));
nk_probe('mink', 'D', 'int16_mat',  2, @() mink(F.i16, 2, 2));
nk_probe_err('mink', 'E', 'too_few_args', 1, @() mink(F.row));
nk_probe_err('mink', 'E', 'neg_k',        1, @() mink(F.row, -1));

%% 28. maxk
nk_probe('maxk', 'A', 'vec_k3',     1, @() maxk(F.row, 3));
nk_probe('maxk', 'A', 'mat_k2_d1',  1, @() maxk(F.mat, 2));
nk_probe('maxk', 'A', 'mat_k2_d2',  1, @() maxk(F.mat, 2, 2));
nk_probe('maxk', 'A', 'k_gt_len',   1, @() maxk([3.0, 1.0], 5));
nk_probe('maxk', 'B', 'cmp_abs',    2, @() maxk([-4.0, 1.5, -0.5, 3.0], 2, 'ComparisonMethod', 'abs'));
nk_probe('maxk', 'B', 'cmp_real',   1, @() maxk(F.cplx_row, 2, 'ComparisonMethod', 'real'));
nk_probe('maxk', 'C', 'nout2_bi',   2, @() maxk(F.mat, 2, 1));
nk_probe('maxk', 'D', 'nan_ignore', 2, @() maxk(F.nan_row, 2));
nk_probe('maxk', 'D', 'uint8_mat',  2, @() maxk(F.u8, 2, 2));
nk_probe_err('maxk', 'E', 'too_few_args', 1, @() maxk(F.row));
nk_probe_err('maxk', 'E', 'neg_k',        1, @() maxk(F.row, -2));

%% 29. rmse
nk_probe('rmse', 'A', 'vec_1d',     1, @() rmse([1.5, 2.0, 3.5, 4.0], [1.0, 2.5, 3.0, 5.0]));
nk_probe('rmse', 'A', 'mat_d1',     1, @() rmse(F.mat, F.mat2));
nk_probe('rmse', 'A', 'mat_d2',     1, @() rmse(F.mat, F.mat2, 2));
nk_probe('rmse', 'B', 'all_flag',   1, @() rmse(F.mat, F.mat2, 'all'));
nk_probe('rmse', 'B', 'vecdim_12',  1, @() rmse(F.nd3, F.nd3 + 0.5, [1 2]));
nk_probe('rmse', 'B', 'omitnan',    1, @() rmse([1.0, NaN, 3.0], [1.5, 2.0, 2.0], 'omitnan'));
nk_probe('rmse', 'B', 'weights',    1, @() rmse([1.0, 2.0, 4.0], [2.0, 2.0, 1.0], 'Weights', [1.0, 2.0, 3.0]));
nk_probe('rmse', 'D', 'single_mat', 1, @() rmse(single(F.mat), single(F.mat2)), 1e-6);
nk_probe_err('rmse', 'E', 'too_few_args',  1, @() rmse(F.row));
nk_probe_err('rmse', 'E', 'size_mismatch', 1, @() rmse([1, 2], [1, 2, 3]));

%% 30. mape
nk_probe('mape', 'A', 'vec_1d',     1, @() mape([1.2, 1.8, 3.3, 4.4], [1.0, 2.0, 3.0, 4.0]));
nk_probe('mape', 'A', 'mat_d1',     1, @() mape(pos_mat + 0.5, pos_mat));
nk_probe('mape', 'A', 'mat_d2',     1, @() mape(pos_mat + 0.5, pos_mat, 2));
nk_probe('mape', 'B', 'all_flag',   1, @() mape(pos_mat + 1.0, pos_mat, 'all'));
nk_probe('mape', 'B', 'omitnan',    1, @() mape([1.5, NaN, 3.0], [1.0, 2.0, 2.0], 'omitnan'));
nk_probe('mape', 'B', 'vecdim_12',  1, @() mape(F.nd3 + 2.5, F.nd3 + 2.0, [1 2]));
nk_probe('mape', 'B', 'weights',    1, @() mape([1.5, 2.5, 3.0], [1.0, 2.0, 4.0], 'Weights', [1.0, 2.0, 1.0]));
nk_probe('mape', 'D', 'single_pos', 1, @() mape(single(pos_mat + 0.5), single(pos_mat)), 1e-5);
nk_probe_err('mape', 'E', 'too_few_args',  1, @() mape(pos_mat));
nk_probe_err('mape', 'E', 'size_mismatch', 1, @() mape([1, 2], [1, 2, 3]));

%% 31. detrend
nk_probe('detrend', 'A', 'vec_linear',   1, @() detrend([1.0, 3.2, 4.8, 7.1, 9.0, 11.2]));
nk_probe('detrend', 'A', 'mat_cols',     1, @() detrend([1, 10; 2, 8; 3, 6; 4, 4; 5, 2]));
nk_probe('detrend', 'A', 'deg0_const',   1, @() detrend(F.row, 0));
nk_probe('detrend', 'A', 'deg2_quad',    1, @() detrend((1:7).^2 + [0.1, -0.1, 0.05, 0.0, -0.05, 0.1, -0.1], 2));
nk_probe('detrend', 'B', 'str_constant', 1, @() detrend(F.col, 'constant'));
nk_probe('detrend', 'B', 'str_linear',   1, @() detrend(F.col, 'linear'));
nk_probe('detrend', 'B', 'breakpoints',  1, @() detrend([1, 2, 3, 4, 3, 2, 1], 1, 4));
nk_probe('detrend', 'B', 'discont_bp',   1, @() detrend([1, 2, 3, 10, 11, 12], 1, 4, 'Continuous', false));
nk_probe('detrend', 'B', 'omitnan',      1, @() detrend([1.0, 2.0, NaN, 4.0, 5.0], 'omitnan'));
nk_probe('detrend', 'D', 'single_vec',   1, @() detrend(single([1.0, 3.1, 4.9, 7.0])), 1e-5);
nk_probe_err('detrend', 'E', 'no_args', 1, @() detrend());
nk_probe_err('detrend', 'E', 'neg_deg', 1, @() detrend(F.row, -1));

%% 32. dummyvar
nk_probe('dummyvar', 'A', 'col_1d',     1, @() dummyvar([1; 3; 2; 1; 3]));
nk_probe('dummyvar', 'A', 'mat_2cols',  1, @() dummyvar([1, 1; 1, 2; 2, 1; 2, 2]));
nk_probe('dummyvar', 'D', 'row_1d',     1, @() dummyvar([2, 1, 2, 3]));
nk_probe('dummyvar', 'D', 'cat_col',    1, @() dummyvar(categorical({'red'; 'blue'; 'red'; 'green'})));
nk_probe('dummyvar', 'D', 'with_nan',   1, @() dummyvar([1; NaN; 2; 1]));
nk_probe_err('dummyvar', 'E', 'no_args',  1, @() dummyvar());
nk_probe_err('dummyvar', 'E', 'zero_grp', 1, @() dummyvar([0; 1; 2]));

%% 33. grp2idx
nk_probe('grp2idx', 'A', 'num_vec',     1, @() grp2idx([20; 10; 20; 30; 10]));
nk_probe('grp2idx', 'C', 'nout2_cell',  2, @() grp2idx({'pear'; 'apple'; 'orange'; 'apple'}));
nk_probe('grp2idx', 'C', 'nout3_num',   3, @() grp2idx([10; 30; NaN; 10]));
nk_probe('grp2idx', 'D', 'str_arr',     2, @() grp2idx(["beta"; "alpha"; missing; "beta"]));
nk_probe('grp2idx', 'D', 'logical_col', 2, @() grp2idx([true; false; true; true]));
nk_probe('grp2idx', 'D', 'char_2d',     2, @() grp2idx(['cat'; 'dog'; 'cat']));
nk_probe_err('grp2idx', 'E', 'no_args',   1, @() grp2idx());
nk_probe_err('grp2idx', 'E', 'num_2dmat', 1, @() grp2idx(F.mat));

%% 34. grpstats
nk_probe('grpstats', 'A', 'default_mean', 1, @() grpstats(grp_dat, grp_num));
nk_probe('grpstats', 'B', 'stat_median',  1, @() grpstats(grp_dat, grp_num, 'median'));
nk_probe('grpstats', 'B', 'cell_stats',   3, @() grpstats(grp_dat, grp_num, {'mean', 'std', 'numel'}));
nk_probe('grpstats', 'B', 'custom_fn',    1, @() grpstats(grp_dat, grp_num, @(x) max(x, [], 1) - min(x, [], 1)));
nk_probe('grpstats', 'C', 'nout3_m_sem',  3, @() grpstats(grp_dat, grp_num, {'mean', 'sem', 'gname'}));
nk_probe('grpstats', 'D', 'cellstr_grp',  2, @() grpstats(grp_dat(:, 1), {'A'; 'B'; 'A'; 'B'; 'C'; 'C'}, {'mean', 'gname'}));
nk_probe('grpstats', 'D', 'multi_grp',    1, @() grpstats((1:6)', {[1; 1; 1; 2; 2; 2], [1; 2; 1; 1; 2; 2]}));
nk_probe_err('grpstats', 'E', 'no_args',       1, @() grpstats());
nk_probe_err('grpstats', 'E', 'len_mismatch',  1, @() grpstats(grp_dat, [1; 2]));

%% 35. tabulate
nk_probe('tabulate', 'A', 'pos_ints',    1, @() tabulate([2, 4, 2, 1, 2, 4]));
nk_probe('tabulate', 'D', 'neg_floats',  1, @() tabulate([-1.5, 0.0, 2.5, -1.5, 2.5]));
nk_probe('tabulate', 'D', 'cellstr_in',  1, @() tabulate({'cat', 'dog', 'cat', 'bird', 'cat'}));
nk_probe('tabulate', 'D', 'str_with_na', 1, @() tabulate(["a", "b", "a", string(NaN)]));
nk_probe('tabulate', 'D', 'cat_input',   1, @() tabulate(categorical({'low', 'high', 'low', 'med'})));
nk_probe_err('tabulate', 'E', 'no_args',  1, @() tabulate());
nk_probe_err('tabulate', 'E', 'mat_2d',   1, @() tabulate(F.mat));

%% 36. crosstab
nk_probe('crosstab', 'A', 'two_vecs',    1, @() crosstab([1, 1, 2, 2, 1, 2], [1, 2, 1, 2, 1, 2]));
nk_probe('crosstab', 'A', 'three_vecs',  1, @() crosstab([1, 1, 2, 2, 1, 2], [1, 2, 1, 2, 2, 1], [1, 1, 1, 2, 2, 2]));
nk_probe('crosstab', 'C', 'nout3_chi2p', 3, @() crosstab([1, 1, 1, 2, 2, 2, 1, 2], [1, 1, 2, 2, 2, 1, 1, 2]));
nk_probe('crosstab', 'C', 'nout4_lbls',  4, @() crosstab({'A', 'A', 'B', 'B', 'A', 'B'}, {'X', 'Y', 'X', 'Y', 'X', 'Y'}));
nk_probe('crosstab', 'D', 'nan_dropped', 1, @() crosstab([1, 2, NaN, 1, 2], [1, 1, 2, 2, 1]));
nk_probe_err('crosstab', 'E', 'no_args',      1, @() crosstab());
nk_probe_err('crosstab', 'E', 'len_mismatch', 1, @() crosstab([1, 2, 1], [1, 2]));

%% 37. tiedrank
nk_probe('tiedrank', 'A', 'vec_ties',    1, @() tiedrank(tie_vec));
nk_probe('tiedrank', 'A', 'mat_cols',    1, @() tiedrank([1, 5; 3, 2; 1, 5; 4, 8]));
nk_probe('tiedrank', 'B', 'tieflag1',    2, @() tiedrank(tie_vec, 1));
nk_probe('tiedrank', 'B', 'bidir_ext',   2, @() tiedrank(tie_vec, 0, 1));
nk_probe('tiedrank', 'C', 'nout2_adj',   2, @() tiedrank(tie_vec));
nk_probe('tiedrank', 'D', 'with_nan',    2, @() tiedrank([4.0, NaN, 2.0, 4.0, 1.0]));
nk_probe('tiedrank', 'D', 'single_vec',  1, @() tiedrank(single(tie_vec)));
nk_probe_err('tiedrank', 'E', 'no_args',       1, @() tiedrank());
nk_probe_err('tiedrank', 'E', 'too_many_outs', 3, @() tiedrank(tie_vec));

%% 38. movmean
nk_probe('movmean', 'A', 'vec_k3',      1, @() movmean(F.row, 3));
nk_probe('movmean', 'A', 'vec_kb_kf',   1, @() movmean(F.row, [2 1]));
nk_probe('movmean', 'A', 'mat_dim2',    1, @() movmean(F.mat, 3, 2));
nk_probe('movmean', 'B', 'omitnan',     1, @() movmean(F.nan_row, 3, 'omitnan'));
nk_probe('movmean', 'B', 'includenan',  1, @() movmean(F.nan_row, 3, 'includenan'));
nk_probe('movmean', 'B', 'ep_discard',  1, @() movmean(F.row, 3, 'Endpoints', 'discard'));
nk_probe('movmean', 'B', 'ep_fill_nan', 1, @() movmean(F.row, 3, 'Endpoints', 'fill'));
nk_probe('movmean', 'B', 'ep_scalar0',  1, @() movmean(F.row, 3, 'Endpoints', 0));
nk_probe('movmean', 'B', 'sample_pts',  1, @() movmean([2.0, 4.0, 6.0, 8.0], 2.5, 'SamplePoints', [0.0, 1.0, 3.0, 4.0]));
nk_probe('movmean', 'D', 'single_row',  1, @() movmean(F.sng_row, 3), 1e-6);
nk_probe('movmean', 'D', 'int32_mat',   1, @() movmean(F.i32, 2, 2));
nk_probe_err('movmean', 'E', 'too_few_args', 1, @() movmean(F.row));
nk_probe_err('movmean', 'E', 'zero_win',     1, @() movmean(F.row, 0));
nk_probe_err('movmean', 'E', 'bad_ep',       1, @() movmean(F.row, 3, 'Endpoints', '__bad__'));

%% 39. movstd
nk_probe('movstd', 'A', 'vec_k3',      1, @() movstd(F.row, 3));
nk_probe('movstd', 'A', 'vec_kb_kf',   1, @() movstd(F.row, [1 2]));
nk_probe('movstd', 'A', 'w1_dim2',     1, @() movstd(F.mat, 3, 1, 2));
nk_probe('movstd', 'B', 'w0_omitnan',  1, @() movstd(F.nan_row, 3, 0, 'omitnan'));
nk_probe('movstd', 'B', 'ep_discard',  1, @() movstd(F.row, 3, 'Endpoints', 'discard'));
nk_probe('movstd', 'B', 'sample_pts',  1, @() movstd([1.0, 4.0, 2.0, 8.0], 2.5, 'SamplePoints', [0.0, 1.0, 3.0, 4.0]));
nk_probe('movstd', 'D', 'single_row',  1, @() movstd(F.sng_row, 3), 1e-6);
nk_probe_err('movstd', 'E', 'too_few_args', 1, @() movstd(F.row));
nk_probe_err('movstd', 'E', 'bad_w2',       1, @() movstd(F.mat, 3, 2));

%% 40. movvar
nk_probe('movvar', 'A', 'vec_k3',     1, @() movvar(F.row, 3));
nk_probe('movvar', 'A', 'vec_kb_kf',  1, @() movvar(F.row, [2 0]));
nk_probe('movvar', 'A', 'w1_dim2',    1, @() movvar(F.mat, 3, 1, 2));
nk_probe('movvar', 'B', 'w0_omitnan', 1, @() movvar(F.nan_row, 3, 0, 'omitnan'));
nk_probe('movvar', 'B', 'ep_discard', 1, @() movvar(F.row, 3, 'Endpoints', 'discard'));
nk_probe('movvar', 'B', 'sample_pts', 1, @() movvar([1.0, 4.0, 2.0, 8.0], 2.5, 'SamplePoints', [0.0, 1.0, 3.0, 4.0]));
nk_probe('movvar', 'D', 'single_row', 1, @() movvar(F.sng_row, 3), 1e-5);
nk_probe_err('movvar', 'E', 'too_few_args', 1, @() movvar(F.row));
nk_probe_err('movvar', 'E', 'bad_w2',       1, @() movvar(F.mat, 3, 2));

%% 41. movsum
nk_probe('movsum', 'A', 'vec_k3',     1, @() movsum(F.row, 3));
nk_probe('movsum', 'A', 'vec_kb_kf',  1, @() movsum(F.row, [1 2]));
nk_probe('movsum', 'A', 'mat_dim2',   1, @() movsum(F.mat, 2, 2));
nk_probe('movsum', 'B', 'omitnan',    1, @() movsum(F.nan_row, 3, 'omitnan'));
nk_probe('movsum', 'B', 'ep_discard', 1, @() movsum(F.row, 3, 'Endpoints', 'discard'));
nk_probe('movsum', 'B', 'ep_scalar',  1, @() movsum(F.row, 3, 'Endpoints', -1));
nk_probe('movsum', 'D', 'logical_in', 1, @() movsum(F.log_row, 3));
nk_probe('movsum', 'D', 'single_row', 1, @() movsum(F.sng_row, 3), 1e-6);
nk_probe_err('movsum', 'E', 'too_few_args', 1, @() movsum(F.row));
nk_probe_err('movsum', 'E', 'neg_win',      1, @() movsum(F.row, -2));

%% 42. movprod
nk_probe('movprod', 'A', 'vec_k3',     1, @() movprod(F.row, 3));
nk_probe('movprod', 'A', 'vec_kb_kf',  1, @() movprod(F.row, [2 1]));
nk_probe('movprod', 'A', 'mat_dim2',   1, @() movprod(F.mat, 2, 2));
nk_probe('movprod', 'B', 'omitnan',    1, @() movprod(F.nan_row, 3, 'omitnan'));
nk_probe('movprod', 'B', 'ep_discard', 1, @() movprod(F.row, 3, 'Endpoints', 'discard'));
nk_probe('movprod', 'B', 'ep_scalar1', 1, @() movprod(F.row, 3, 'Endpoints', 1));
nk_probe('movprod', 'D', 'single_row', 1, @() movprod(F.sng_row, 3), 1e-5);
nk_probe_err('movprod', 'E', 'too_few_args', 1, @() movprod(F.row));
nk_probe_err('movprod', 'E', 'zero_win',     1, @() movprod(F.row, 0));

%% 43. movmedian
nk_probe('movmedian', 'A', 'vec_k3',     1, @() movmedian(F.row, 3));
nk_probe('movmedian', 'A', 'vec_kb_kf',  1, @() movmedian(F.row, [1 2]));
nk_probe('movmedian', 'A', 'mat_dim2',   1, @() movmedian(F.mat, 3, 2));
nk_probe('movmedian', 'B', 'omitnan',    1, @() movmedian(F.nan_row, 3, 'omitnan'));
nk_probe('movmedian', 'B', 'ep_discard', 1, @() movmedian(F.row, 3, 'Endpoints', 'discard'));
nk_probe('movmedian', 'B', 'sample_pts', 1, @() movmedian([1.0, 9.0, 2.0, 8.0], 2.5, 'SamplePoints', [0.0, 1.0, 3.0, 4.0]));
nk_probe('movmedian', 'D', 'single_row', 1, @() movmedian(F.sng_row, 3));
nk_probe_err('movmedian', 'E', 'too_few_args', 1, @() movmedian(F.row));
nk_probe_err('movmedian', 'E', 'neg_win',      1, @() movmedian(F.row, -1));

%% 44. movmad
nk_probe('movmad', 'A', 'vec_k3',     1, @() movmad(F.row, 3));
nk_probe('movmad', 'A', 'vec_kb_kf',  1, @() movmad(F.row, [2 1]));
nk_probe('movmad', 'A', 'mat_dim2',   1, @() movmad(F.mat, 3, 2));
nk_probe('movmad', 'B', 'omitnan',    1, @() movmad(F.nan_row, 3, 'omitnan'));
nk_probe('movmad', 'B', 'ep_discard', 1, @() movmad(F.row, 3, 'Endpoints', 'discard'));
nk_probe('movmad', 'B', 'sample_pts', 1, @() movmad([1.0, 9.0, 2.0, 8.0], 2.5, 'SamplePoints', [0.0, 1.0, 3.0, 4.0]));
nk_probe('movmad', 'D', 'single_row', 1, @() movmad(F.sng_row, 3), 1e-6);
nk_probe_err('movmad', 'E', 'too_few_args', 1, @() movmad(F.row));
nk_probe_err('movmad', 'E', 'zero_win',     1, @() movmad(F.row, 0));

%% 45. movmin
nk_probe('movmin', 'A', 'vec_k3',     1, @() movmin(F.row, 3));
nk_probe('movmin', 'A', 'vec_kb_kf',  1, @() movmin(F.row, [1 2]));
nk_probe('movmin', 'A', 'mat_dim2',   1, @() movmin(F.mat, 2, 2));
nk_probe('movmin', 'B', 'includenan', 1, @() movmin(F.nan_row, 3, 'includenan'));
nk_probe('movmin', 'B', 'ep_discard', 1, @() movmin(F.row, 3, 'Endpoints', 'discard'));
nk_probe('movmin', 'D', 'int16_mat',  1, @() movmin(F.i16, 2, 2));
nk_probe('movmin', 'D', 'single_row', 1, @() movmin(F.sng_row, 3));
nk_probe_err('movmin', 'E', 'too_few_args', 1, @() movmin(F.row));
nk_probe_err('movmin', 'E', 'neg_win',      1, @() movmin(F.row, -3));

%% 46. movmax
nk_probe('movmax', 'A', 'vec_k3',     1, @() movmax(F.row, 3));
nk_probe('movmax', 'A', 'vec_kb_kf',  1, @() movmax(F.row, [2 1]));
nk_probe('movmax', 'A', 'mat_dim2',   1, @() movmax(F.mat, 2, 2));
nk_probe('movmax', 'B', 'includenan', 1, @() movmax(F.nan_row, 3, 'includenan'));
nk_probe('movmax', 'B', 'ep_discard', 1, @() movmax(F.row, 3, 'Endpoints', 'discard'));
nk_probe('movmax', 'D', 'uint8_mat',  1, @() movmax(F.u8, 2, 2));
nk_probe('movmax', 'D', 'single_row', 1, @() movmax(F.sng_row, 3));
nk_probe_err('movmax', 'E', 'too_few_args', 1, @() movmax(F.row));
nk_probe_err('movmax', 'E', 'zero_win',     1, @() movmax(F.row, 0));

%% 47. rmmissing
nk_probe('rmmissing', 'A', 'nan_row',     1, @() rmmissing(F.nan_row));
nk_probe('rmmissing', 'A', 'mat_rows',    1, @() rmmissing([1, 2; NaN, 4; 5, 6]));
nk_probe('rmmissing', 'A', 'mat_cols_d2', 1, @() rmmissing([1, NaN, 3; 4, 5, 6], 2));
nk_probe('rmmissing', 'B', 'min_num_2',   1, @() rmmissing([1, NaN, 3; NaN, NaN, 6; 7, 8, 9], 'MinNumMissing', 2));
nk_probe('rmmissing', 'C', 'nout2_r_tf',  2, @() rmmissing([1, 2; NaN, 4; 5, 6]));
nk_probe('rmmissing', 'D', 'str_missing', 2, @() rmmissing(["a", string(NaN), "c", ""]));
nk_probe('rmmissing', 'D', 'cat_undef',   1, @() rmmissing(categorical({'a', '', 'b'})));
nk_probe_err('rmmissing', 'E', 'no_args',  1, @() rmmissing());
nk_probe_err('rmmissing', 'E', 'bad_dim3', 1, @() rmmissing(F.nan_mat, 3));

%% 48. fillmissing
nk_probe('fillmissing', 'A', 'const_val',   1, @() fillmissing(F.nan_row, 'constant', 0.0));
nk_probe('fillmissing', 'A', 'const_cols',  1, @() fillmissing(F.nan_mat, 'constant', [10, 20, 30]));
nk_probe('fillmissing', 'B', 'previous',    1, @() fillmissing([1.0, NaN, NaN, 4.0, NaN], 'previous'));
nk_probe('fillmissing', 'B', 'next',        1, @() fillmissing([NaN, 2.0, NaN, 4.0], 'next'));
nk_probe('fillmissing', 'B', 'nearest',     1, @() fillmissing([NaN, 2.0, NaN, NaN, 8.0, NaN], 'nearest'));
nk_probe('fillmissing', 'B', 'linear',      1, @() fillmissing([1.0, NaN, 5.0, NaN, 9.0], 'linear'));
nk_probe('fillmissing', 'B', 'pchip',       1, @() fillmissing([1.0, NaN, 4.0, 9.0, NaN, 36.0], 'pchip'));
nk_probe('fillmissing', 'B', 'movmean_k3',  1, @() fillmissing([1.0, 2.0, NaN, 4.0, 5.0], 'movmean', 3));
nk_probe('fillmissing', 'B', 'dim2_endval', 1, @() fillmissing(F.nan_mat, 'linear', 2, 'EndValues', 'nearest'));
nk_probe('fillmissing', 'C', 'nout2_r_tf',  2, @() fillmissing(F.nan_row, 'constant', -1.0));
nk_probe('fillmissing', 'D', 'str_const',   2, @() fillmissing(["a", string(NaN), "c"], 'constant', "NONE"));
nk_probe_err('fillmissing', 'E', 'too_few_args', 1, @() fillmissing(F.nan_row));
nk_probe_err('fillmissing', 'E', 'bad_method',   1, @() fillmissing(F.nan_row, '__bad__'));

%% 49. standardizeMissing
nk_probe('standardizeMissing', 'A', 'num_single', 1, @() standardizeMissing([1.0, -99.0, 3.0, -99.0], -99.0));
nk_probe('standardizeMissing', 'A', 'num_multi',  1, @() standardizeMissing([1.0, -99.0, 0.0, 4.0], [-99.0, 0.0]));
nk_probe('standardizeMissing', 'D', 'str_empty',  1, @() standardizeMissing(["a", "", "NA", "b"], ["", "NA"]));
nk_probe('standardizeMissing', 'D', 'cellstr_na', 1, @() standardizeMissing({'x', 'N/A', 'y'}, 'N/A'));
nk_probe('standardizeMissing', 'D', 'cat_na',     1, @() standardizeMissing(categorical({'a', 'none', 'b'}), 'none'));
nk_probe_err('standardizeMissing', 'E', 'too_few_args', 1, @() standardizeMissing([1, 2]));
nk_probe_err('standardizeMissing', 'E', 'type_mismatch', 1, @() standardizeMissing([1.0, 2.0], "bad"));

%% 50. isoutlier
nk_probe('isoutlier', 'A', 'vec_median',   1, @() isoutlier(out_vec));
nk_probe('isoutlier', 'A', 'mat_dim1',     1, @() isoutlier(out_mat));
nk_probe('isoutlier', 'A', 'mat_dim2',     1, @() isoutlier([1, 2, 100, 1.5, 2.1; 3, -90, 3.2, 2.9, 3.1], 2));
nk_probe('isoutlier', 'B', 'method_mean',  1, @() isoutlier(out_vec, 'mean'));
nk_probe('isoutlier', 'B', 'quartiles',    1, @() isoutlier(out_vec, 'quartiles'));
nk_probe('isoutlier', 'B', 'percentiles',  1, @() isoutlier(out_vec, 'percentiles', [15, 85]));
nk_probe('isoutlier', 'B', 'movmedian_5',  1, @() isoutlier(out_vec, 'movmedian', 5));
nk_probe('isoutlier', 'B', 'thresh_fac',   1, @() isoutlier(out_vec, 'median', 'ThresholdFactor', 2.0));
nk_probe('isoutlier', 'C', 'nout4_tfluc',  4, @() isoutlier(out_vec, 'quartiles'));
nk_probe('isoutlier', 'D', 'single_vec',   1, @() isoutlier(single(out_vec)));
nk_probe_err('isoutlier', 'E', 'no_args',    1, @() isoutlier());
nk_probe_err('isoutlier', 'E', 'bad_method', 1, @() isoutlier(out_vec, '__bad__'));

%% 51. rmoutliers
nk_probe('rmoutliers', 'A', 'vec_default', 1, @() rmoutliers(out_vec));
nk_probe('rmoutliers', 'A', 'mat_rows',    1, @() rmoutliers(out_mat));
nk_probe('rmoutliers', 'A', 'mat_cols_d2', 1, @() rmoutliers([1, 2, 100, 1.5, 2.1; 3, 4, 200, 3.2, 3.9], 2));
nk_probe('rmoutliers', 'B', 'quartiles',   1, @() rmoutliers(out_vec, 'quartiles'));
nk_probe('rmoutliers', 'B', 'percentiles', 1, @() rmoutliers(out_vec, 'percentiles', [15, 85]));
nk_probe('rmoutliers', 'B', 'min_num_2',   1, @() rmoutliers([1, 2; 100, 200; 1.1, 2.1; 0.9, 1.9; 1.2, 50; 1.0, 2.0], 'MinNumOutliers', 2));
nk_probe('rmoutliers', 'C', 'nout2_b_tf',  2, @() rmoutliers(out_mat));
nk_probe('rmoutliers', 'C', 'nout6_full',  6, @() rmoutliers(out_vec, 'quartiles'));
nk_probe_err('rmoutliers', 'E', 'no_args',    1, @() rmoutliers());
nk_probe_err('rmoutliers', 'E', 'bad_method', 1, @() rmoutliers(out_vec, '__bad__'));

%% 52. filloutliers
nk_probe('filloutliers', 'A', 'vec_nearest', 1, @() filloutliers(out_vec, 'nearest'));
nk_probe('filloutliers', 'A', 'vec_scalar',  1, @() filloutliers(out_vec, 0.0));
nk_probe('filloutliers', 'A', 'mat_center',  1, @() filloutliers(out_mat, 'center'));
nk_probe('filloutliers', 'B', 'clip_quart',  1, @() filloutliers(out_vec, 'clip', 'quartiles'));
nk_probe('filloutliers', 'B', 'linear_mean', 1, @() filloutliers(out_vec, 'linear', 'mean'));
nk_probe('filloutliers', 'B', 'pct_dim2',    1, @() filloutliers([1, 2, 100, 1.5, 2.1; 3, -90, 3.2, 2.9, 3.1], 'previous', 'percentiles', [20, 80], 2));
nk_probe('filloutliers', 'C', 'nout5_full',  5, @() filloutliers(out_vec, 'clip', 'quartiles'));
nk_probe('filloutliers', 'D', 'single_vec',  1, @() filloutliers(single(out_vec), 'center'), 1e-6);
nk_probe_err('filloutliers', 'E', 'too_few_args', 1, @() filloutliers(out_vec));
nk_probe_err('filloutliers', 'E', 'bad_fill',     1, @() filloutliers(out_vec, '__bad__'));

%% 53. hampel
nk_probe('hampel', 'A', 'vec_default', 1, @() hampel(out_vec));
nk_probe('hampel', 'A', 'vec_k2',      1, @() hampel(out_vec, 2));
nk_probe('hampel', 'A', 'vec_k2_ns2',  1, @() hampel(out_vec, 2, 2.0));
nk_probe('hampel', 'A', 'mat_cols',    1, @() hampel(out_mat, 2));
nk_probe('hampel', 'C', 'nout2_yi',    2, @() hampel(out_vec, 2));
nk_probe('hampel', 'C', 'nout4_full',  4, @() hampel(out_vec, 2, 2.5));
nk_probe('hampel', 'D', 'single_vec',  2, @() hampel(single(out_vec), 2), 1e-5);
nk_probe_err('hampel', 'E', 'no_args', 1, @() hampel());
nk_probe_err('hampel', 'E', 'neg_k',   1, @() hampel(out_vec, -1));

%% 54. smoothdata
nk_probe('smoothdata', 'A', 'vec_default',  1, @() smoothdata([1.0, 5.0, 2.0, 6.0, 3.0, 7.0], 3));
nk_probe('smoothdata', 'A', 'mat_dim2',     1, @() smoothdata(F.mat, 2, 'movmean', 3));
nk_probe('smoothdata', 'B', 'movmedian_3',  1, @() smoothdata(out_vec, 'movmedian', 3));
nk_probe('smoothdata', 'B', 'gaussian_5',   1, @() smoothdata([1.0, 4.0, 2.0, 5.0, 3.0, 6.0], 'gaussian', 5));
nk_probe('smoothdata', 'B', 'lowess_5',     1, @() smoothdata([1.0, 2.2, 2.9, 4.1, 5.0, 5.8, 7.1], 'lowess', 5));
nk_probe('smoothdata', 'B', 'loess_5',      1, @() smoothdata([1.0, 4.1, 8.9, 16.2, 25.0, 35.9], 'loess', 5));
nk_probe('smoothdata', 'B', 'sgolay_5',     1, @() smoothdata([1.0, 4.1, 8.9, 16.2, 25.0, 35.9], 'sgolay', 5));
nk_probe('smoothdata', 'B', 'omitnan',      1, @() smoothdata(F.nan_row, 'movmean', 3, 'omitnan'));
nk_probe('smoothdata', 'B', 'smooth_fac',   2, @() smoothdata([1.0, 5.0, 2.0, 6.0, 3.0, 7.0, 4.0], 'gaussian', 'SmoothingFactor', 0.4));
nk_probe('smoothdata', 'C', 'nout2_bw',     2, @() smoothdata([1.0, 5.0, 2.0, 6.0, 3.0, 7.0], 'movmean'));
nk_probe('smoothdata', 'D', 'single_vec',   1, @() smoothdata(single([1.0, 5.0, 2.0, 6.0, 3.0]), 'movmean', 3), 1e-6);
nk_probe_err('smoothdata', 'E', 'no_args',    1, @() smoothdata());
nk_probe_err('smoothdata', 'E', 'bad_method', 1, @() smoothdata(F.row, '__bad__'));
