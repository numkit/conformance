% SPDX-License-Identifier: 0BSD
% m20_data_text_archive_sys_ext.m — 5-Axis MATLAB R2025b API conformance probes:
% Data reductions/padding/grouping, modern & legacy text/boundary functions,
% date helpers, zip/gzip archives, environment/workspace state, and reflection.

F = nk_api_fixtures();

unbox_tbl = @(T) {size(T), string(T.Properties.VariableNames), table2cell(T)};

T_grp = table(["G1"; "G2"; "G1"; "G2"; "G1"], ...
              [10.0; 20.0; 30.0; 40.0; 50.0], ...
              [1.0;  2.0;  3.0;  4.0;  5.0], ...
              'VariableNames', {'grp', 'v1', 'v2'});
T_log = table([true; true; true], [12.0; 18.0; 30.0], ...
              'VariableNames', {'flag', 'x'});

%% ========================================================================
%% 1. Data, Reductions, Padding & Table Grouping
%% ========================================================================

%% maxk
nk_probe('maxk', 'A', 'vec_and_mat_k2',      1, @() {maxk(F.row, 2), maxk(F.mat, 2)});
nk_probe('maxk', 'A', 'mat_dim2',            1, @() maxk(F.mat, 2, 2));
nk_probe('maxk', 'C', 'nout2_vals_idx',      2, @() maxk([10, 50, 30, 50, 20], 3));
nk_probe('maxk', 'B', 'comparison_abs_real', 1, @() {maxk([-10, 3, -7, 5], 2, 'ComparisonMethod', 'abs'), maxk(F.cplx_row, 2, 'ComparisonMethod', 'real')});
nk_probe('maxk', 'D', 'single_nan_empty',    1, @() {maxk(F.sng_row, 2), maxk(F.nan_row, 2), maxk(F.e03, 2)});
nk_probe_err('maxk', 'E', 'neg_k_err',       1, @() maxk(F.row, -1));

%% mink
nk_probe('mink', 'A', 'vec_and_mat_k2',      1, @() {mink(F.row, 2), mink(F.mat, 2)});
nk_probe('mink', 'A', 'mat_dim2',            1, @() mink(F.mat, 2, 2));
nk_probe('mink', 'C', 'nout2_vals_idx',      2, @() mink([40, 10, 30, 10, 20], 3));
nk_probe('mink', 'B', 'comparison_abs_real', 1, @() {mink([-10, 3, -1, 5], 2, 'ComparisonMethod', 'abs'), mink(F.cplx_row, 2, 'ComparisonMethod', 'real')});
nk_probe('mink', 'D', 'single_nan_empty',    1, @() {mink(F.sng_row, 2), mink(F.nan_row, 2), mink(F.e30, 2)});
nk_probe_err('mink', 'E', 'neg_k_err',       1, @() mink(F.row, -2));

%% rms
nk_probe('rms', 'A', 'vec_and_mat_dims',     1, @() {rms(F.row), rms(F.mat), rms(F.mat, 2)});
nk_probe('rms', 'A', 'all_and_vecdim',       1, @() {rms(F.nd3, 'all'), rms(F.nd3, [1, 2])});
nk_probe('rms', 'B', 'omitnan_includenan',   1, @() {rms(F.nan_row, 'omitnan'), rms(F.nan_row, 'includenan')});
nk_probe('rms', 'D', 'complex_and_single',   1, @() {rms(F.cplx_row), rms(F.sng_row)});
nk_probe_err('rms', 'E', 'bad_flag_err',     1, @() rms(F.row, 'not_a_valid_flag'));

%% allunique
nk_probe('allunique', 'A', 'vec_true_and_false',     1, @() [allunique([10, 20, 30, 40]), allunique([10, 20, 10, 30])]);
nk_probe('allunique', 'B', 'rows_flag_mat',          1, @() [allunique([1, 2; 2, 1; 3, 4], 'rows'), allunique([1, 2; 3, 4; 1, 2], 'rows')]);
nk_probe('allunique', 'D', 'nan_distinct_and_empty', 1, @() [allunique([1.0, NaN, NaN]), allunique(F.e00)]);
nk_probe('allunique', 'D', 'str_and_table_rows',     1, @() [allunique(["a", "b", "a "]), allunique(table([1; 2; 1], ["x"; "y"; "x"]))]);
nk_probe_err('allunique', 'E', 'bad_flag_err',       1, @() allunique([1, 2, 3], 'not_a_valid_flag'));

%% numunique
nk_probe('numunique', 'A', 'vec_and_mat',            1, @() [numunique([10, 20, 10, 30, 20]), numunique([1, 2; 2, 3])]);
nk_probe('numunique', 'B', 'rows_flag_mat',          1, @() [numunique([1, 2; 3, 4; 1, 2], 'rows'), numunique([1, 2; 2, 1], 'rows')]);
nk_probe('numunique', 'D', 'nan_distinct_and_empty', 1, @() [numunique([1.0, NaN, NaN, 1.0]), numunique(F.e03)]);
nk_probe('numunique', 'D', 'str_and_table_rows',     1, @() [numunique(["a", "b", "a", "a "]), numunique(table([1; 2; 1], ["x"; "y"; "x"]))]);
nk_probe_err('numunique', 'E', 'bad_flag_err',       1, @() numunique([1, 2, 3], 'not_a_valid_flag'));

%% isuniform
nk_probe('isuniform', 'A', 'uniform_and_nonuniform_1out', 1, @() [isuniform(0:0.5:2), isuniform([1, 2, 4])]);
nk_probe('isuniform', 'C', 'nout2_uniform_step',          2, @() isuniform(0:0.5:2));
nk_probe('isuniform', 'C', 'nout2_nonuniform_nan',        2, @() isuniform([1, 2, 4]));
nk_probe('isuniform', 'D', 'single_elem_and_single_prec', 1, @() {h_isuniform_pair([5]), h_isuniform_pair(single([10, 7, 4, 1]))});
nk_probe_err('isuniform', 'E', 'matrix_input_err',        1, @() isuniform(F.mat));

%% paddata
nk_probe('paddata', 'A', 'vec_default_and_noop',   1, @() {paddata([1, 2, 3], 6), paddata([1, 2, 3, 4], 2)});
nk_probe('paddata', 'B', 'fillvalue_and_sides',    1, @() {paddata([1, 2, 3], 6, 'FillValue', -1, 'Side', 'leading'), paddata([1, 2, 3], 6, 'FillValue', 9, 'Side', 'both')});
nk_probe('paddata', 'B', 'dim2_and_circular_pat',  1, @() {paddata([1, 2; 3, 4], 4, 'Dimension', 2, 'FillValue', -1), paddata([10, 20, 30], 7, 'Pattern', 'circular')});
nk_probe('paddata', 'D', 'mat_2d_vec_len_and_str', 1, @() {paddata([1, 2; 3, 4], [3, 4], 'FillValue', 0), paddata(["a", "b"], 4)});
nk_probe_err('paddata', 'E', 'neg_length_err',     1, @() paddata([1, 2, 3], -1));

%% trimdata
nk_probe('trimdata', 'A', 'vec_default_and_noop',        1, @() {trimdata([10, 20, 30, 40, 50], 3), trimdata([10, 20], 5)});
nk_probe('trimdata', 'B', 'sides_leading_both_trailing', 1, @() {trimdata(1:6, 3, 'Side', 'leading'), trimdata(1:6, 4, 'Side', 'both'), trimdata(1:6, 3, 'Side', 'trailing')});
nk_probe('trimdata', 'B', 'dim2_matrix',                 1, @() trimdata(F.mat, 2, 'Dimension', 2));
nk_probe('trimdata', 'D', 'mat_2d_vec_len_and_str',      1, @() {trimdata(F.mat, [2, 2]), trimdata(["a", "b", "c", "d"], 2, 'Side', 'leading')});
nk_probe_err('trimdata', 'E', 'neg_length_err',          1, @() trimdata([1, 2, 3], -2));

%% resize
nk_probe('resize', 'A', 'pad_and_trim_vec',      1, @() {resize([1, 2, 3], 5), resize([1, 2, 3, 4, 5], 3)});
nk_probe('resize', 'B', 'fill_side_dim2',        1, @() resize([1, 2; 3, 4], 4, 'Dimension', 2, 'FillValue', -1, 'Side', 'both'));
nk_probe('resize', 'B', 'leading_trim_and_pad',  1, @() {resize(1:5, 3, 'Side', 'leading'), resize(1:3, 5, 'Side', 'leading', 'FillValue', 99)});
nk_probe('resize', 'D', 'mat_2d_mixed_pad_trim', 1, @() resize(F.mat, [2, 5], 'FillValue', -9));
nk_probe_err('resize', 'E', 'neg_length_err',    1, @() resize([1, 2, 3], -1));

%% flipdim
nk_probe('flipdim', 'A', 'dim1_and_dim2',     1, @() {flipdim(F.mat, 1), flipdim(F.mat, 2)});
nk_probe('flipdim', 'A', 'dim_gt_ndims_noop', 1, @() flipdim(F.mat, 4));
nk_probe('flipdim', 'D', 'nd3_dim3_and_char', 1, @() {flipdim(F.nd3, 3), flipdim(F.chr2d, 1)});
nk_probe_err('flipdim', 'E', 'nonpos_dim_err', 1, @() flipdim(F.mat, 0));

%% standardizeMissing
nk_probe('standardizeMissing', 'A', 'numeric_scalar_and_vec_ind', 1, @() {standardizeMissing([1, -99, 3, -99], -99), standardizeMissing([1, -99, 0, 4], [-99, 0])});
nk_probe('standardizeMissing', 'D', 'string_and_cellstr',         1, @() {standardizeMissing(["ok", "NA", "N/A"], ["NA", "N/A"]), standardizeMissing({'a', 'NA', 'b'}, 'NA')});
nk_probe('standardizeMissing', 'D', 'table_cell_indicators',      1, @() unbox_tbl(standardizeMissing(table([1; -99; 0], ["x"; "NA"; "z"], 'VariableNames', {'n', 's'}), {-99, 0, "NA"})));
nk_probe('standardizeMissing', 'B', 'table_datavariables_nv',     1, @() unbox_tbl(standardizeMissing(table([-99; 2], [-99; 4], 'VariableNames', {'a', 'b'}), -99, 'DataVariables', 'a')));
nk_probe_err('standardizeMissing', 'E', 'one_arg_err',            1, @() standardizeMissing([1, 2, 3]));

%% groupcounts
nk_probe('groupcounts', 'A', 'vec_1out_and_mat_cols',        1, @() {groupcounts([10; 20; 10; 30; 10]), groupcounts([1, 10; 1, 20; 1, 10])});
nk_probe('groupcounts', 'C', 'vec_3out_gc_gr_gp',            3, @() groupcounts(["b"; "a"; "b"; "a"; "b"]));
nk_probe('groupcounts', 'A', 'table_groupvar_unboxed',       1, @() unbox_tbl(groupcounts(T_grp, 'grp')));
nk_probe('groupcounts', 'B', 'include_empty_groups_logical', 1, @() {groupcounts([true; true; true], 'IncludeEmptyGroups', true), unbox_tbl(groupcounts(T_log, 'flag', 'IncludeEmptyGroups', true))});
nk_probe_err('groupcounts', 'E', 'bad_groupvar_err',         1, @() groupcounts(T_grp, '__no_such_col__'));

%% groupsummary
nk_probe('groupsummary', 'A', 'vec_mean_and_fn_sum',          1, @() {groupsummary([10; 20; 30; 40], [1; 2; 1; 2], 'mean'), groupsummary([10; 20; 30; 40], [1; 2; 1; 2], @sum)});
nk_probe('groupsummary', 'C', 'vec_3out_val_gr_gc',           3, @() groupsummary([10; 20; 30; 40; 50], ["A"; "B"; "A"; "B"; "A"], 'sum'));
nk_probe('groupsummary', 'A', 'table_multi_methods_unboxed',  1, @() unbox_tbl(groupsummary(T_grp, 'grp', {'mean', 'sum'}, 'v1')));
nk_probe('groupsummary', 'B', 'include_empty_groups_logical', 1, @() unbox_tbl(groupsummary(T_log, 'flag', 'sum', 'x', 'IncludeEmptyGroups', true)));
nk_probe_err('groupsummary', 'E', 'bad_method_err',           1, @() groupsummary(T_grp, 'grp', 'not_a_valid_method'));

%% groupfilter
nk_probe('groupfilter', 'A', 'vec_filter_by_count',      1, @() groupfilter([10; 20; 30; 40; 50], ["A"; "B"; "A"; "B"; "A"], @(x) numel(x) >= 3));
nk_probe('groupfilter', 'C', 'vec_2out_filtered_and_gr', 2, @() groupfilter([10; 20; 30; 40; 50], [1; 2; 1; 2; 1], @(x) sum(x) > 70));
nk_probe('groupfilter', 'A', 'table_group_cond_unboxed', 1, @() unbox_tbl(groupfilter(T_grp, 'grp', @(x) mean(x) > 25, 'v1')));
nk_probe('groupfilter', 'B', 'table_rowwise_mask',       1, @() unbox_tbl(groupfilter(T_grp, 'grp', @(x) x == max(x), 'v1')));
nk_probe_err('groupfilter', 'E', 'non_logical_fn_err',   1, @() groupfilter(T_grp, 'grp', @(x) 42, 'v1'));

%% grouptransform
nk_probe('grouptransform', 'A', 'vec_meancenter_and_rescale', 1, @() {grouptransform([10; 20; 30; 50], [1; 1; 2; 2], 'meancenter'), grouptransform([2; 6; 10; 30], [1; 1; 2; 2], 'rescale')});
nk_probe('grouptransform', 'A', 'vec_custom_fn_handle',       1, @() grouptransform([10; 20; 30; 40; 50], ["A"; "B"; "A"; "B"; "A"], @(x) x ./ sum(x)));
nk_probe('grouptransform', 'A', 'table_zscore_unboxed',       1, @() unbox_tbl(grouptransform(T_grp, 'grp', 'zscore', 'v1')));
nk_probe('grouptransform', 'B', 'table_replacevalues_false',  1, @() unbox_tbl(grouptransform(T_grp, 'grp', 'meancenter', 'v1', 'ReplaceValues', false)));
nk_probe_err('grouptransform', 'E', 'bad_method_err',         1, @() grouptransform(T_grp, 'grp', 'not_a_valid_method'));

%% ========================================================================
%% 2. Strings, Legacy String Aliases & textread
%% ========================================================================

%% strings
nk_probe('strings', 'A', 'zero_arg_1x1_empty',     1, @() strings());
nk_probe('strings', 'A', 'square_and_rect',        1, @() {strings(3), strings(2, 3)});
nk_probe('strings', 'D', 'size_vec_empty_and_3d',  1, @() {strings([2, 0]), strings(2, 1, 2)});
nk_probe_err('strings', 'E', 'too_many_outs_err',  2, @() strings(2));
nk_probe_err('strings', 'E', 'non_int_size_err',   1, @() strings(1.5));

%% isStringScalar
nk_probe('isStringScalar', 'A', 'scalar_str_true',              1, @() [isStringScalar("abc"), isStringScalar(""), isStringScalar(string(NaN))]);
nk_probe('isStringScalar', 'D', 'nonscalar_and_empty_false',    1, @() [isStringScalar(["a", "b"]), isStringScalar(string.empty), isStringScalar(strings(2, 2))]);
nk_probe('isStringScalar', 'D', 'char_cell_num_false',          1, @() [isStringScalar('abc'), isStringScalar({'abc'}), isStringScalar(42)]);
nk_probe_err('isStringScalar', 'E', 'no_args_err',              1, @() isStringScalar());

%% matches
nk_probe('matches', 'A', 'exact_str_and_char',       1, @() {matches(["cat", "Dog", "car"], "cat"), matches('dog', 'dog')});
nk_probe('matches', 'A', 'pattern_list_multi',       1, @() matches(["cat", "Dog", "car", "fox"], ["cat", "car"]));
nk_probe('matches', 'B', 'ignorecase_nv_and_eq',     1, @() {matches(["cat", "Dog", "car"], "dog", 'IgnoreCase', true), matches({'Alpha', 'BETA'}, 'beta', IgnoreCase=true)});
nk_probe('matches', 'D', 'missing_and_empty_str',    1, @() {matches(F.str_miss, ""), matches(["", "a"], "")});
nk_probe_err('matches', 'E', 'one_arg_err',          1, @() matches("abc"));

%% extract
nk_probe('extract', 'A', 'pos_scalar_and_str_arr',   1, @() {extract("abc-123", 5), extract(["abcd", "wxyz"], 2)});
nk_probe('extract', 'A', 'substr_matches_col',       1, @() extract("ab-cd-ab-ef", "ab"));
nk_probe('extract', 'D', 'char_and_cellstr_pos',     1, @() {extract('abcdef', 3), extract({'hello', 'world'}, 1)});
nk_probe_err('extract', 'E', 'pos_zero_err',         1, @() extract("abcdef", 0));
nk_probe_err('extract', 'E', 'pos_oob_err',          1, @() extract("abc", 10));

%% strjust
nk_probe('strjust', 'A', 'default_right_chr2d',      1, @() strjust(['a  '; 'bc '; 'def']));
nk_probe('strjust', 'B', 'left_right_center_chr2d',  1, @() {strjust(['  a'; 'bcd'], 'left'), strjust(['a  '; 'bcd'], 'right'), strjust(['a    '; 'bcdef'], 'center')});
nk_probe('strjust', 'D', 'str_arr_and_cellstr',      1, @() {strjust(["  x", "y  "], 'left'), strjust({'  p', 'qr '}, 'right')});
nk_probe_err('strjust', 'E', 'invalid_side_err',     1, @() strjust([' a'; 'bc'], 'diagonal'));

%% convertContainedStringsToChars
nk_probe('convertContainedStringsToChars', 'A', 'nested_cell_and_struct',    1, @() convertContainedStringsToChars({"a", [1, 2], struct('s', "hi", 'arr', ["x", "y"])}));
nk_probe('convertContainedStringsToChars', 'C', 'multi_arg_3out',            3, @() convertContainedStringsToChars("top", {"nested", 5}, [10, 20]));
nk_probe('convertContainedStringsToChars', 'D', 'passthrough_non_strings',   1, @() convertContainedStringsToChars({42, true, 'already_char'}));
nk_probe_err('convertContainedStringsToChars', 'E', 'too_many_outs_err',     2, @() convertContainedStringsToChars("only_one"));

%% strmatch
nk_probe('strmatch', 'A', 'prefix_cellstr_and_chr2d', 1, @() {strmatch('max', {'max', 'minimax', 'maximum'}), strmatch('al', F.chr2d)});
nk_probe('strmatch', 'B', 'exact_flag',               1, @() {strmatch('max', {'max', 'minimax', 'maximum'}, 'exact'), strmatch('max', ['max '; 'maxi'], 'exact')});
nk_probe('strmatch', 'D', 'no_match_empty',           1, @() strmatch('zzz', {'max', 'min'}));
nk_probe_err('strmatch', 'E', 'err_nout2',            2, @() strmatch('max', {'max', 'maximum'}));

%% strvcat
nk_probe('strvcat', 'A', 'skips_empty_keeps_space',  1, @() strvcat('a', 'bcd', '', ' ', 'ef'));
nk_probe('strvcat', 'D', 'cellstr_single_arg',       1, @() strvcat({'alpha', '', 'beta'}));
nk_probe_err('strvcat', 'E', 'cellstr_and_char_err', 1, @() strvcat({'alpha', '', 'beta'}, 'g'));
nk_probe('strvcat', 'D', 'all_empty_and_2d',         1, @() {strvcat('', ''), strvcat(['ab'; 'cd'], 'efg')});
nk_probe_err('strvcat', 'E', 'struct_input_err',     1, @() strvcat(struct('a', 1)));

%% isstr
nk_probe('isstr', 'A', 'char_vec_and_2d_true',       1, @() [isstr('hi'), isstr(''), isstr(F.chr2d)]);
nk_probe('isstr', 'D', 'num_str_cell_log_false',     1, @() [isstr(12), isstr("hi"), isstr({'hi'}), isstr(true)]);
nk_probe_err('isstr', 'E', 'no_args_err',            1, @() isstr());
nk_probe_err('isstr', 'E', 'two_args_err',           1, @() isstr('a', 'b'));

%% setstr
nk_probe('setstr', 'A', 'ascii_row_and_mat',         1, @() {setstr([65, 66, 67]), setstr([97, 98; 99, 100])});
nk_probe('setstr', 'D', 'char_passthrough_and_empty',1, @() {setstr('ABC'), setstr([])});
nk_probe_err('setstr', 'E', 'no_args_err',           1, @() setstr());
nk_probe_err('setstr', 'E', 'cell_input_err',        1, @() setstr({65}));

%% textread
nk_probe('textread', 'C', 'two_cols_int_float',      2, @() h_textread('basic_2col'));
nk_probe('textread', 'B', 'csv_delim_headerlines',   2, @() h_textread('csv_hdr'));
nk_probe('textread', 'A', 'bounded_count_n',         1, @() h_textread('count_n'));
nk_probe_err('textread', 'E', 'missing_file_err',    1, @() textread('__nk_nonexistent_textread_99999__.txt', '%d'));

%% ========================================================================
%% 3. Dates, Archives, Environment, Workspace & Reflection
%% ========================================================================

%% addtodate
nk_probe('addtodate', 'A', 'add_days_pos_and_neg',   1, @() [addtodate(datenum(2026, 3, 15), 10, 'day'), addtodate(datenum(2026, 3, 15), -5, 'day')]);
nk_probe('addtodate', 'B', 'add_month_and_year',     1, @() [addtodate(datenum(2026, 3, 15), 2, 'month'), addtodate(datenum(2024, 2, 29), 1, 'year')]);
nk_probe('addtodate', 'B', 'add_hour_min_sec',       1, @() [addtodate(datenum(2026, 3, 15), 6, 'hour'), addtodate(datenum(2026, 3, 15), 30, 'minute'), addtodate(datenum(2026, 3, 15), 45, 'second')]);
nk_probe_err('addtodate', 'E', 'bad_field_err',      1, @() addtodate(datenum(2026, 3, 15), 1, 'decade'));
nk_probe_err('addtodate', 'E', 'err_nout2',          2, @() addtodate(datenum(2026, 3, 15), 1, 'day'));

%% juliandate
nk_probe('juliandate', 'A', 'dt_midnight_and_noon',  1, @() [juliandate(datetime(2026, 3, 15)), juliandate(datetime(2026, 3, 15, 12, 0, 0))]);
nk_probe('juliandate', 'B', 'jd_vs_mjd_flags',       1, @() [juliandate(datetime(2026, 3, 15), 'juliandate'), juliandate(datetime(2026, 3, 15), 'modifiedjuliandate')]);
nk_probe('juliandate', 'D', 'dt_array_j2000_leap',   1, @() juliandate(datetime([2000, 1, 1, 12, 0, 0; 2024, 2, 29, 6, 0, 0])));
nk_probe_err('juliandate', 'E', 'bad_kind_flag_err', 1, @() juliandate(datetime(2026, 3, 15), 'not_a_julian_kind'));

%% weeknum
nk_probe('weeknum', 'A', 'datetime_and_datenum',     1, @() [weeknum(datetime(2026, 3, 15)), weeknum(datenum(2026, 3, 15))]);
nk_probe('weeknum', 'B', 'weekstart_sun_and_mon',    1, @() [weeknum(datetime(2026, 3, 15), 1), weeknum(datetime(2026, 3, 15), 2)]);
nk_probe('weeknum', 'B', 'euro_rule_and_dt_vec',     1, @() {weeknum(datetime(2026, 1, 1), 2, 1), weeknum(datetime([2026, 1, 1; 2026, 6, 15; 2026, 12, 31]))});
nk_probe_err('weeknum', 'E', 'no_args_err',          1, @() weeknum());

%% yyyymmdd
nk_probe('yyyymmdd', 'A', 'scalar_datetime',         1, @() yyyymmdd(datetime(2026, 3, 15)));
nk_probe('yyyymmdd', 'D', 'matrix_2x2_and_leap',     1, @() yyyymmdd([datetime(2024, 2, 29), datetime(2025, 12, 31); datetime(1999, 1, 5), datetime(2026, 3, 15)]));
nk_probe('yyyymmdd', 'D', 'time_of_day_and_nat',     1, @() yyyymmdd([datetime(2026, 3, 15, 23, 59, 59), NaT]));
nk_probe_err('yyyymmdd', 'E', 'numeric_input_err',   1, @() yyyymmdd(20260315));

%% tic
nk_probe('tic', 'A', 'returns_uint64_handle',        1, @() h_tic_toc('tic_props'));
nk_probe('tic', 'A', 'monotonic_two_tics',           1, @() h_tic_toc('two_tics'));
nk_probe('tic', 'C', 'zero_out_global_timer',        1, @() h_tic_toc('global_tic_toc'));
nk_probe_err('tic', 'E', 'too_many_inputs_err',      1, @() tic(1));

%% toc
nk_probe('toc', 'A', 'elapsed_from_tic_id',          1, @() h_tic_toc('toc_handle'));
nk_probe('toc', 'A', 'sequential_tocs_ordered',      1, @() h_tic_toc('seq_tocs'));
nk_probe('toc', 'D', 'global_toc_after_tic',         1, @() h_tic_toc('global_tic_toc'));
nk_probe_err('toc', 'E', 'bad_timer_type_err',       1, @() toc('not_a_uint64_timer'));

%% filesep
nk_probe('filesep', 'A', 'char_scalar_valid_sep',    1, @() [ischar(filesep), numel(filesep) == 1, ismember(filesep, {'/', '\'})]);
nk_probe('filesep', 'A', 'idempotent_calls_eq',      1, @() strcmp(filesep(), filesep));
nk_probe('filesep', 'D', 'matches_fullfile_join',    1, @() strcmp(fullfile('a', 'b'), ['a', filesep, 'b']));
nk_probe_err('filesep', 'E', 'too_many_inputs_err',  1, @() filesep('extra'));

%% pathsep
nk_probe('pathsep', 'A', 'char_scalar_valid_psep',   1, @() [ischar(pathsep), numel(pathsep) == 1, ismember(pathsep, {':', ';'})]);
nk_probe('pathsep', 'A', 'idempotent_calls_eq',      1, @() strcmp(pathsep(), pathsep));
nk_probe('pathsep', 'D', 'distinct_from_filesep',    1, @() ~strcmp(pathsep, filesep));
nk_probe_err('pathsep', 'E', 'too_many_inputs_err',  1, @() pathsep('extra'));

%% tempdir
nk_probe('tempdir', 'A', 'existing_folder_char',     1, @() [ischar(tempdir), ~isempty(tempdir), isfolder(tempdir)]);
nk_probe('tempdir', 'A', 'trailing_sep_and_stable',  1, @() [endsWith(tempdir, filesep), strcmp(tempdir(), tempdir)]);
nk_probe('tempdir', 'D', 'writable_probe_roundtrip', 1, @() h_tempdir_probe());
nk_probe_err('tempdir', 'E', 'too_many_inputs_err',  1, @() tempdir('extra'));

%% tempname
nk_probe('tempname', 'A', 'default_under_tempdir',   1, @() h_tempname_props('default'));
nk_probe('tempname', 'A', 'unique_across_two_calls', 1, @() ~strcmp(tempname(), tempname()));
nk_probe('tempname', 'B', 'custom_parent_dir_arg',   1, @() h_tempname_props('custom'));
nk_probe_err('tempname', 'E', 'too_many_inputs_err', 1, @() tempname('a', 'b'));

%% zip
nk_probe('zip', 'A', 'single_file_roundtrip',        1, @() h_zip_unzip('single'));
nk_probe('zip', 'A', 'multi_files_entry_basenames',  1, @() h_zip_unzip('multi_entries'));
nk_probe('zip', 'B', 'auto_append_zip_extension',    1, @() h_zip_unzip('auto_ext'));
nk_probe_err('zip', 'E', 'missing_source_err',       1, @() h_zip_err());

%% unzip
nk_probe('unzip', 'A', 'extract_to_target_dir',      1, @() h_zip_unzip('single'));
nk_probe('unzip', 'C', 'extracted_list_and_texts',   1, @() h_zip_unzip('unzip_list'));
nk_probe('unzip', 'B', 'creates_missing_target_dir', 1, @() h_zip_unzip('unzip_newdir'));
nk_probe_err('unzip', 'E', 'missing_archive_err',    1, @() unzip('__nk_nonexistent_archive_99999__.zip'));

%% gzip
nk_probe('gzip', 'A', 'single_file_gz_roundtrip',    1, @() h_gzip_gunzip('single'));
nk_probe('gzip', 'A', 'multi_files_gz_basenames',    1, @() h_gzip_gunzip('multi'));
nk_probe('gzip', 'B', 'default_same_folder',         1, @() h_gzip_gunzip('inplace'));
nk_probe_err('gzip', 'E', 'missing_source_err',      1, @() gzip('__nk_nonexistent_gzip_src_99999__.txt'));

%% gunzip
nk_probe('gunzip', 'A', 'roundtrip_contents',        1, @() h_gzip_gunzip('single'));
nk_probe('gunzip', 'C', 'multi_files_extracted_list',1, @() h_gzip_gunzip('gunzip_multi'));
nk_probe('gunzip', 'B', 'creates_missing_target_dir',1, @() h_gzip_gunzip('gunzip_newdir'));
nk_probe_err('gunzip', 'E', 'missing_archive_err',   1, @() gunzip('__nk_nonexistent_archive_99999__.gz'));

%% getenv
nk_probe('getenv', 'A', 'read_after_setenv',         1, @() h_env_probe('set_get'));
nk_probe('getenv', 'A', 'unset_var_empty_char',      1, @() getenv('__NK_CONF_DEFINITELY_UNSET_99999__'));
nk_probe('getenv', 'D', 'string_scalar_returns_str', 1, @() h_env_probe('string_in'));
nk_probe_err('getenv', 'E', 'too_many_inputs_err',   1, @() getenv('A', 'B'));

%% setenv
nk_probe('setenv', 'A', 'set_and_overwrite',         1, @() h_env_probe('overwrite'));
nk_probe('setenv', 'A', 'unset_empty_and_1arg',      1, @() h_env_probe('unset'));
nk_probe('setenv', 'D', 'string_scalar_args',        1, @() h_env_probe('string_set'));
nk_probe_err('setenv', 'E', 'no_args_err',           0, @() setenv());

%% clear
nk_probe('clear', 'A', 'single_and_multi_vars',      1, @() h_clear_probe('multi'));
nk_probe('clear', 'B', 'wildcard_prefix',            1, @() h_clear_probe('wildcard'));
nk_probe('clear', 'B', 'regexp_flag',                1, @() h_clear_probe('regexp'));
nk_probe_err('clear', 'E', 'too_many_outs_err',      1, @() clear('__nk_unused_var__'));

%% clearvars
nk_probe('clearvars', 'A', 'named_single_var',       1, @() h_clearvars_probe('named'));
nk_probe('clearvars', 'B', 'except_flag',            1, @() h_clearvars_probe('except'));
nk_probe('clearvars', 'B', 'regexp_flag',            1, @() h_clearvars_probe('regexp'));
nk_probe_err('clearvars', 'E', 'too_many_outs_err',  1, @() clearvars('__nk_unused_var__'));

%% celldisp
nk_probe('celldisp', 'A', 'custom_name_1d',          1, @() h_celldisp_probe('custom_1d'));
nk_probe('celldisp', 'A', 'nested_cell_display',     1, @() h_celldisp_probe('nested'));
nk_probe('celldisp', 'D', 'default_inputname_label', 1, @() h_celldisp_probe('varname'));
nk_probe_err('celldisp', 'E', 'non_cell_err',        0, @() celldisp([1, 2, 3]));

%% warning
nk_probe('warning', 'A', 'id_and_fmt_capture',       1, @() h_warn_probe('id_fmt'));
nk_probe('warning', 'B', 'toggle_off_on_query',      1, @() h_warn_probe('toggle_query'));
nk_probe('warning', 'A', 'plain_msg_while_all_off',  1, @() h_warn_probe('plain'));
nk_probe_err('warning', 'E', 'numeric_input_err',    0, @() warning(123));

%% lastwarn
nk_probe('lastwarn', 'A', 'reset_empty_1out',        1, @() h_lastwarn_probe('reset_1out'));
nk_probe('lastwarn', 'C', 'set_and_read_2out',       2, @() h_lastwarn_probe('set_2out'));
nk_probe('lastwarn', 'C', 'returns_prev_on_set',     2, @() h_lastwarn_probe('prev_on_set'));
nk_probe_err('lastwarn', 'E', 'numeric_input_err',   1, @() lastwarn(123));

%% lasterror
nk_probe('lasterror', 'A', 'catch_thrown_mexception',1, @() h_lasterror_probe('catch_throw'));
nk_probe('lasterror', 'B', 'reset_clears_state',     1, @() h_lasterror_probe('reset'));
nk_probe('lasterror', 'B', 'set_struct_roundtrip',   1, @() h_lasterror_probe('set_struct'));
nk_probe_err('lasterror', 'E', 'invalid_flag_err',   1, @() lasterror('not_reset_flag'));

%% throw
nk_probe('throw', 'A', 'caught_id_and_msg',          1, @() h_throw_probe('id_msg'));
nk_probe('throw', 'D', 'caught_with_nested_cause',   1, @() h_throw_probe('with_cause'));
nk_probe_err('throw', 'E', 'uncaught_mexception',    0, @() throw(MException('NumKit:ThrowProbe', 'thrown 9')));
nk_probe_err('throw', 'E', 'non_mexception_err',     0, @() throw('not_an_MException_object'));

%% inputname
nk_probe('inputname', 'A', 'named_vars_pos_1_2',     1, @() h_inputname_caller('vars'));
nk_probe('inputname', 'D', 'expr_and_literal_empty', 1, @() h_inputname_caller('exprs'));
nk_probe('inputname', 'D', 'indexed_subexpr_empty',  1, @() h_inputname_caller('indexed'));
nk_probe_err('inputname', 'E', 'nonpos_idx_err',     1, @() h_inputname_caller('zero_err'));

%% mfilename
nk_probe('mfilename', 'A', 'local_fn_file_stem',     1, @() h_mfilename_probe('name'));
nk_probe('mfilename', 'B', 'fullpath_stem_exists',   1, @() h_mfilename_probe('fullpath'));
nk_probe('mfilename', 'B', 'class_outside_classdef', 1, @() h_mfilename_probe('class'));
nk_probe_err('mfilename', 'E', 'err_nout2',          2, @() mfilename());

%% nargchk
nk_probe('nargchk', 'A', 'in_range_empty_char',      1, @() nargchk(2, 4, 3));
nk_probe('nargchk', 'A', 'too_few_and_many_nonempty',1, @() [~isempty(nargchk(2, 4, 1)), ~isempty(nargchk(2, 4, 5))]);
nk_probe('nargchk', 'B', 'struct_mode_ok_and_errs',  1, @() h_nargchk_struct());
nk_probe_err('nargchk', 'E', 'bad_mode_flag_err',    1, @() nargchk(1, 3, 2, 'not_string_or_struct'));

%% vectorize
nk_probe('vectorize', 'A', 'mul_div_pow_dots',       1, @() vectorize('x^2 * y / z'));
nk_probe('vectorize', 'A', 'backslash_and_idempotent', 1, @() {vectorize('A \ b'), vectorize('x.^2 + y.*z')});
nk_probe('vectorize', 'D', 'no_matrix_ops_unchanged',1, @() vectorize('sin(x) + cos(y) - 1'));
nk_probe('vectorize', 'D', 'numeric_code_to_char',    1, @() vectorize(120));
nk_probe_err('vectorize', 'E', 'err_0args',          1, @() vectorize());

%% functions
nk_probe('functions', 'A', 'builtin_handle_sin',     1, @() h_functions_probe('builtin'));
nk_probe('functions', 'D', 'anonymous_handle_info',  1, @() h_functions_probe('anon'));
nk_probe('functions', 'D', 'local_subfunction_info', 1, @() h_functions_probe('local'));
nk_probe_err('functions', 'E', 'non_handle_err',     1, @() functions('not_a_function_handle'));

%% run
nk_probe('run', 'A', 'exec_temp_script_fullpath',    1, @() h_run_probe('basic'));
nk_probe('run', 'A', 'exec_temp_script_no_ext',      1, @() h_run_probe('no_ext'));
nk_probe('run', 'D', 'mutates_caller_local_ws',      1, @() h_run_probe('local_ws'));
nk_probe_err('run', 'E', 'missing_script_err',       0, @() run('__nk_nonexistent_script_99999__.m'));

%% what
nk_probe('what', 'A', 'temp_dir_m_and_mat_lists',    1, @() h_what_probe('m_and_mat'));
nk_probe('what', 'D', 'temp_dir_classes_packages',   1, @() h_what_probe('cls_pkg'));
nk_probe('what', 'D', 'empty_temp_dir_flags',        1, @() h_what_probe('empty_dir'));
nk_probe_err('what', 'E', 'too_many_outs_err',       2, @() what(tempdir));

%% import
nk_probe('import', 'A', 'clean_scope_empty_list',    1, @() h_import_empty());
nk_probe('import', 'A', 'wildcard_package_list',     1, @() h_import_wildcard());
nk_probe('import', 'B', 'specific_class_resolution', 1, @() h_import_specific());
nk_probe_err('import', 'E', 'not_found_import_err',  0, @() import('nonexistent_pkg_999.MissingCls'));

%% ========================================================================
%% Local Self-Cleaning Helpers (0BSD)
%% ========================================================================

function out = h_isuniform_pair(v)
    [tf, st] = isuniform(v);
    out = {tf, st};
end

function h_rm_file(p)
    if isfile(p)
        delete(p);
    end
end

function h_rm_dir(d)
    if isfolder(d)
        rmdir(d, 's');
    end
end

function b = h_basename(p)
    [~, nm, ext] = fileparts(char(p));
    b = [nm, ext];
end

function varargout = h_textread(mode)
    tmp = [tempname, '.txt'];
    c = onCleanup(@() h_rm_file(tmp)); %#ok<NASGU>
    switch mode
        case 'basic_2col'
            fid = fopen(tmp, 'wb');
            fwrite(fid, uint8(sprintf('10 2.5\n20 -1.5\n')), 'uint8');
            fclose(fid);
            [a, b] = textread(tmp, '%d %f');
            varargout = {a, b};
        case 'csv_hdr'
            fid = fopen(tmp, 'wb');
            fwrite(fid, uint8(sprintf('label,score\nalpha,3.25\nbeta,-4.5\n')), 'uint8');
            fclose(fid);
            [s, v] = textread(tmp, '%s %f', 'delimiter', ',', 'headerlines', 1);
            varargout = {s, v};
        case 'count_n'
            fid = fopen(tmp, 'wb');
            fwrite(fid, uint8(sprintf('10\n20\n30\n40\n')), 'uint8');
            fclose(fid);
            v = textread(tmp, '%d', 2);
            varargout = {v};
    end
end

function out = h_tic_toc(mode)
    switch mode
        case 'tic_props'
            t0 = tic;
            out = [isa(t0, 'uint64'), isscalar(t0), t0 > uint64(0)];
        case 'two_tics'
            t1 = tic;
            t2 = tic;
            out = [isa(t1, 'uint64'), isa(t2, 'uint64'), t2 >= t1];
        case 'toc_handle'
            t0 = tic;
            dt = toc(t0);
            out = [isa(t0, 'uint64'), isa(dt, 'double'), dt >= 0 && isfinite(dt)];
        case 'seq_tocs'
            t0 = tic;
            d1 = toc(t0);
            d2 = toc(t0);
            out = [d1 >= 0, d2 >= d1, isfinite(d2)];
        case 'global_tic_toc'
            tic;
            dt = toc;
            out = [isa(dt, 'double'), isscalar(dt), dt >= 0 && isfinite(dt)];
    end
end

function out = h_tempdir_probe()
    tmp = fullfile(tempdir, ['nk_td_', h_basename(tempname), '.txt']);
    c = onCleanup(@() h_rm_file(tmp)); %#ok<NASGU>
    writelines("ok_tempdir", tmp);
    txt = fileread(tmp);
    out = [isfile(tmp), contains(txt, 'ok_tempdir')];
end

function out = h_tempname_props(mode)
    if strcmp(mode, 'default')
        p = tempname;
        out = [ischar(p), startsWith(p, tempdir), ~isfile(p), ~isfolder(p)];
    else
        d = tempname;
        mkdir(d);
        c = onCleanup(@() h_rm_dir(d)); %#ok<NASGU>
        p = tempname(d);
        [parent_d, nm] = fileparts(p);
        out = [ischar(p), strcmp(parent_d, d), ~isempty(nm), ~isfile(p)];
    end
end

function out = h_zip_unzip(mode)
    d = tempname;
    mkdir(d);
    c = onCleanup(@() h_rm_dir(d)); %#ok<NASGU>
    src_dir = fullfile(d, 'src');
    out_dir = fullfile(d, 'out');
    mkdir(src_dir);
    mkdir(out_dir);
    switch mode
        case 'single'
            f1 = fullfile(src_dir, 'hello.txt');
            fid = fopen(f1, 'wb');
            fwrite(fid, uint8('Hello Zip 42'), 'uint8');
            fclose(fid);
            zpath = fullfile(d, 'bundle.zip');
            zip(zpath, f1);
            unzip(zpath, out_dir);
            out = {isfile(zpath), fileread(fullfile(out_dir, 'hello.txt'))};
        case 'multi_entries'
            fid = fopen(fullfile(src_dir, 'a.txt'), 'wb');
            fwrite(fid, uint8('AAA'), 'uint8');
            fclose(fid);
            fid = fopen(fullfile(src_dir, 'b.txt'), 'wb');
            fwrite(fid, uint8('BBB'), 'uint8');
            fclose(fid);
            zpath = fullfile(d, 'multi.zip');
            entries = zip(zpath, {'a.txt', 'b.txt'}, src_dir);
            bnames = sort(cellfun(@h_basename, entries(:)', 'UniformOutput', false));
            out = {numel(entries), bnames};
        case 'auto_ext'
            f1 = fullfile(src_dir, 'hello.txt');
            fid = fopen(f1, 'wb');
            fwrite(fid, uint8('AutoExt'), 'uint8');
            fclose(fid);
            stem = fullfile(d, 'no_ext_arch');
            zip(stem, f1);
            out = isfile([stem, '.zip']);
        case 'unzip_list'
            fid = fopen(fullfile(src_dir, 'a.txt'), 'wb');
            fwrite(fid, uint8('Alpha1'), 'uint8');
            fclose(fid);
            fid = fopen(fullfile(src_dir, 'b.txt'), 'wb');
            fwrite(fid, uint8('Beta2'), 'uint8');
            fclose(fid);
            zpath = fullfile(d, 'pair.zip');
            zip(zpath, {'a.txt', 'b.txt'}, src_dir);
            extracted = unzip(zpath, out_dir);
            bnames = sort(cellfun(@h_basename, extracted(:)', 'UniformOutput', false));
            out = {bnames, fileread(fullfile(out_dir, 'a.txt')), fileread(fullfile(out_dir, 'b.txt'))};
        case 'unzip_newdir'
            f1 = fullfile(src_dir, 'hello.txt');
            fid = fopen(f1, 'wb');
            fwrite(fid, uint8('NewDirPayload'), 'uint8');
            fclose(fid);
            zpath = fullfile(d, 'newdir.zip');
            zip(zpath, f1);
            fresh_dir = fullfile(d, 'created_by_unzip');
            unzip(zpath, fresh_dir);
            out = {isfolder(fresh_dir), fileread(fullfile(fresh_dir, 'hello.txt'))};
    end
end

function h_zip_err()
    d = tempname;
    mkdir(d);
    c = onCleanup(@() h_rm_dir(d)); %#ok<NASGU>
    zip(fullfile(d, 'bad.zip'), fullfile(d, '__nk_missing_src__.txt'));
end

function out = h_gzip_gunzip(mode)
    d = tempname;
    mkdir(d);
    c = onCleanup(@() h_rm_dir(d)); %#ok<NASGU>
    src_dir = fullfile(d, 'src');
    gz_dir  = fullfile(d, 'gz');
    out_dir = fullfile(d, 'out');
    mkdir(src_dir);
    mkdir(gz_dir);
    mkdir(out_dir);
    switch mode
        case 'single'
            f1 = fullfile(src_dir, 'hello.txt');
            fid = fopen(f1, 'wb');
            fwrite(fid, uint8('Hello Gzip 99'), 'uint8');
            fclose(fid);
            gz_files = gzip(f1, gz_dir);
            gunzip(gz_files{1}, out_dir);
            out = {numel(gz_files) == 1, h_basename(gz_files{1}), fileread(fullfile(out_dir, 'hello.txt'))};
        case 'multi'
            f1 = fullfile(src_dir, 'f1.txt');
            f2 = fullfile(src_dir, 'f2.txt');
            fid = fopen(f1, 'wb'); fwrite(fid, uint8('One'), 'uint8'); fclose(fid);
            fid = fopen(f2, 'wb'); fwrite(fid, uint8('Two'), 'uint8'); fclose(fid);
            gz_files = gzip({f1, f2}, gz_dir);
            out = sort(cellfun(@h_basename, gz_files(:)', 'UniformOutput', false));
        case 'inplace'
            f1 = fullfile(src_dir, 'inline.txt');
            fid = fopen(f1, 'wb'); fwrite(fid, uint8('InPlace'), 'uint8'); fclose(fid);
            gz_files = gzip(f1);
            out = [numel(gz_files) == 1, isfile([f1, '.gz'])];
        case 'gunzip_multi'
            f1 = fullfile(src_dir, 'f1.txt');
            f2 = fullfile(src_dir, 'f2.txt');
            fid = fopen(f1, 'wb'); fwrite(fid, uint8('First'), 'uint8'); fclose(fid);
            fid = fopen(f2, 'wb'); fwrite(fid, uint8('Second'), 'uint8'); fclose(fid);
            gz_files = gzip({f1, f2}, gz_dir);
            unpacked = gunzip(gz_files, out_dir);
            bnames = sort(cellfun(@h_basename, unpacked(:)', 'UniformOutput', false));
            out = {bnames, fileread(fullfile(out_dir, 'f1.txt')), fileread(fullfile(out_dir, 'f2.txt'))};
        case 'gunzip_newdir'
            f1 = fullfile(src_dir, 'hello.txt');
            fid = fopen(f1, 'wb'); fwrite(fid, uint8('GunzipDir'), 'uint8'); fclose(fid);
            gz_files = gzip(f1, gz_dir);
            fresh_dir = fullfile(d, 'created_by_gunzip');
            gunzip(gz_files{1}, fresh_dir);
            out = {isfolder(fresh_dir), fileread(fullfile(fresh_dir, 'hello.txt'))};
    end
end

function out = h_env_probe(mode)
    key = 'NK_CONF_ENV_PROBE';
    c = onCleanup(@() setenv(key, '')); %#ok<NASGU>
    switch mode
        case 'set_get'
            setenv(key, 'val_42');
            out = getenv(key);
        case 'string_in'
            setenv(key, 'str_7');
            out = getenv(string(key));
        case 'overwrite'
            setenv(key, 'first');
            v1 = getenv(key);
            setenv(key, 'second');
            v2 = getenv(key);
            out = {v1, v2};
        case 'unset'
            setenv(key, 'temp_a');
            setenv(key, '');
            v1 = getenv(key);
            setenv(key, 'temp_b');
            setenv(key);
            v2 = getenv(key);
            out = {v1, v2};
        case 'string_set'
            setenv("NK_CONF_ENV_PROBE", "s_99");
            out = getenv(key);
    end
end

function out = h_clear_probe(mode)
    switch mode
        case 'multi'
            a1 = 1; a2 = 2; b1 = 3; %#ok<NASGU>
            clear a1 a2;
            out = [exist('a1', 'var'), exist('a2', 'var'), exist('b1', 'var')];
        case 'wildcard'
            pfx_1 = 10; pfx_2 = 20; b1 = 30; %#ok<NASGU>
            clear pfx_*;
            out = [exist('pfx_1', 'var'), exist('pfx_2', 'var'), exist('b1', 'var')];
        case 'regexp'
            a1 = 1; a2 = 2; b1 = 3; %#ok<NASGU>
            clear -regexp ^a[0-9]$;
            out = [exist('a1', 'var'), exist('a2', 'var'), exist('b1', 'var')];
    end
end

function out = h_clearvars_probe(mode)
    switch mode
        case 'named'
            a1 = 1; a2 = 2; b1 = 3; %#ok<NASGU>
            clearvars a1;
            out = [exist('a1', 'var'), exist('a2', 'var'), exist('b1', 'var')];
        case 'except'
            a1 = 1; a2 = 2; b1 = 3; %#ok<NASGU>
            clearvars -except b1;
            out = [exist('a1', 'var'), exist('a2', 'var'), exist('b1', 'var')];
        case 'regexp'
            a1 = 1; a2 = 2; b1 = 3; %#ok<NASGU>
            clearvars -regexp ^a;
            out = [exist('a1', 'var'), exist('a2', 'var'), exist('b1', 'var')];
    end
end

function out = h_celldisp_probe(mode)
    switch mode
        case 'custom_1d'
            txt = evalc('celldisp({42, ''ok''}, ''mycell'')');
            out = [contains(txt, 'mycell{1}'), contains(txt, 'mycell{2}'), contains(txt, '42'), contains(txt, 'ok')];
        case 'nested'
            txt = evalc('celldisp({10, {''inner''}}, ''C'')');
            out = [contains(txt, 'C{1}'), contains(txt, 'C{2}{1}'), contains(txt, 'inner')];
        case 'varname'
            loc_cell = {7, 'hi'}; %#ok<NASGU>
            txt = evalc('celldisp(loc_cell)');
            out = [contains(txt, 'loc_cell{1}'), contains(txt, 'loc_cell{2}')];
    end
end

function out = h_warn_probe(mode)
    [prev_m, prev_id] = lastwarn;
    c_lw = onCleanup(@() lastwarn(prev_m, prev_id)); %#ok<NASGU>
    switch mode
        case 'id_fmt'
            orig = warning('off', 'NumKit:TestWarn');
            c_w = onCleanup(@() warning(orig)); %#ok<NASGU>
            lastwarn('');
            warning('NumKit:TestWarn', 'msg %d', 7);
            [msg, id] = lastwarn;
            out = {msg, id};
        case 'toggle_query'
            orig = warning;
            c_w = onCleanup(@() warning(orig)); %#ok<NASGU>
            warning('off', 'NumKit:ToggleWarn');
            q1 = warning('query', 'NumKit:ToggleWarn');
            warning('on', 'NumKit:ToggleWarn');
            q2 = warning('query', 'NumKit:ToggleWarn');
            out = {q1.identifier, q1.state, q2.state};
        case 'plain'
            orig = warning('off', 'all');
            c_w = onCleanup(@() warning(orig)); %#ok<NASGU>
            lastwarn('');
            warning('plain msg %d', 42);
            [msg, id] = lastwarn;
            out = {msg, id};
    end
end

function varargout = h_lastwarn_probe(mode)
    [prev_m, prev_id] = lastwarn;
    c = onCleanup(@() lastwarn(prev_m, prev_id)); %#ok<NASGU>
    switch mode
        case 'reset_1out'
            lastwarn('seed', 'NumKit:Seed');
            lastwarn('');
            varargout = {lastwarn()};
        case 'set_2out'
            lastwarn('custom warn 5', 'NumKit:Custom5');
            [m, id] = lastwarn;
            varargout = {m, id};
        case 'prev_on_set'
            lastwarn('first_msg', 'NumKit:First');
            [old_m, old_id] = lastwarn('second_msg', 'NumKit:Second');
            varargout = {old_m, old_id};
    end
end

function out = h_lasterror_probe(mode)
    orig = lasterror; %#ok<LERR>
    c = onCleanup(@() lasterror(orig)); %#ok<LERR,NASGU>
    switch mode
        case 'catch_throw'
            try
                throw(MException('NumKit:ThrowProbe', 'thrown %d', 9));
            catch
                le = lasterror; %#ok<LERR>
            end
            out = {le.identifier, le.message};
        case 'reset'
            try
                throw(MException('NumKit:TempErr', 'temp'));
            catch
            end
            lasterror('reset'); %#ok<LERR>
            le = lasterror; %#ok<LERR>
            out = {le.identifier, le.message};
        case 'set_struct'
            lasterror(struct('message', 'manual_err', 'identifier', 'NumKit:Manual')); %#ok<LERR>
            le = lasterror; %#ok<LERR>
            out = {le.identifier, le.message};
    end
end

function out = h_throw_probe(mode)
    switch mode
        case 'id_msg'
            try
                throw(MException('NumKit:Throw1', 'val=%d', 17));
            catch ME
                out = {ME.identifier, ME.message};
            end
        case 'with_cause'
            me = addCause(MException('NumKit:Top', 'top_msg'), MException('NumKit:Root', 'root_msg'));
            try
                throw(me);
            catch ME
                out = {ME.identifier, numel(ME.cause), ME.cause{1}.identifier};
            end
    end
end

function out = h_inputname_caller(mode)
    local_arg = 10;
    second_var = 20;
    st = struct('a', 1);
    c = {99};
    switch mode
        case 'vars'
            out = h_inspect_innames(local_arg, second_var);
        case 'exprs'
            out = h_inspect_innames(local_arg + 1, 42);
        case 'indexed'
            out = h_inspect_innames(st.a, c{1});
        case 'zero_err'
            out = h_inspect_inname_zero(local_arg);
    end
end

function out = h_inspect_innames(x, y) %#ok<INUSD>
    out = {inputname(1), inputname(2)};
end

function out = h_inspect_inname_zero(x) %#ok<INUSD>
    out = inputname(0);
end

function out = h_mfilename_probe(mode)
    switch mode
        case 'name'
            out = mfilename();
        case 'fullpath'
            fp = mfilename('fullpath');
            [~, nm, ext] = fileparts(fp);
            out = {nm, ext, isfile([fp, '.m'])};
        case 'class'
            out = mfilename('class');
        case 'bad_opt'
            out = mfilename('not_fullpath_or_class');
    end
end

function out = h_nargchk_struct()
    s_ok = nargchk(2, 4, 3, 'struct'); %#ok<NCHK>
    s_lo = nargchk(2, 4, 1, 'struct'); %#ok<NCHK>
    s_hi = nargchk(2, 4, 6, 'struct'); %#ok<NCHK>
    out = {isempty(s_ok), s_lo.identifier, s_hi.identifier};
end

function out = h_functions_probe(mode)
    switch mode
        case 'builtin'
            info = functions(@sin);
            out = {info.function, info.type};
        case 'anon'
            fh = @(x, y) x + 2 * y;
            info = functions(fh);
            out = {info.type, contains(info.function, 'x')};
        case 'local'
            info = functions(@h_basename);
            out = {info.function, isfield(info, 'type') && ~isempty(info.type), isfield(info, 'file')};
    end
end

function out = h_run_probe(mode)
    d = tempname;
    mkdir(d);
    c = onCleanup(@() h_cleanup_run_dir(d)); %#ok<NASGU>
    switch mode
        case 'basic'
            x_ran = 0; %#ok<NASGU>
            y_ran = 0; %#ok<NASGU>
            sfile = fullfile(d, 'tmp_s.m');
            fid = fopen(sfile, 'wb');
            fwrite(fid, uint8(sprintf('x_ran = 77;\ny_ran = x_ran * 2;\n')), 'uint8');
            fclose(fid);
            run(sfile);
            out = [x_ran, y_ran];
        case 'no_ext'
            z_val = ''; %#ok<NASGU>
            sfile = fullfile(d, 'tmp_noext.m');
            fid = fopen(sfile, 'wb');
            fwrite(fid, uint8(sprintf('z_val = ''ok_run'';\n')), 'uint8');
            fclose(fid);
            run(fullfile(d, 'tmp_noext'));
            out = z_val;
        case 'local_ws'
            seed_v = 15; %#ok<NASGU>
            sfile = fullfile(d, 'tmp_mut.m');
            fid = fopen(sfile, 'wb');
            fwrite(fid, uint8(sprintf('seed_v = seed_v + 10;\n')), 'uint8');
            fclose(fid);
            run(sfile);
            out = seed_v;
    end
end

function h_cleanup_run_dir(d)
    clear('tmp_s', 'tmp_noext', 'tmp_mut');
    if isfolder(d)
        rmdir(d, 's');
    end
end

function out = h_what_probe(mode)
    d = tempname;
    mkdir(d);
    c = onCleanup(@() h_rm_dir(d)); %#ok<NASGU>
    switch mode
        case 'm_and_mat'
            writelines("x = 1;", fullfile(d, 'tmp_s.m'));
            writelines("y = 2;", fullfile(d, 'alpha_fn.m'));
            v_saved = 42; %#ok<NASGU>
            save(fullfile(d, 'data1.mat'), 'v_saved');
            w = what(d);
            out = [ismember('tmp_s.m', w.m), ismember('alpha_fn.m', w.m), ismember('data1.mat', w.mat)];
        case 'cls_pkg'
            mkdir(fullfile(d, '@MyTmpCls'));
            writelines("classdef MyTmpCls; end", fullfile(d, '@MyTmpCls', 'MyTmpCls.m'));
            mkdir(fullfile(d, '+mytmppkg'));
            writelines("function z = f(); z = 1; end", fullfile(d, '+mytmppkg', 'f.m'));
            w = what(d);
            out = [ismember('MyTmpCls', w.classes), ismember('mytmppkg', w.packages)];
        case 'empty_dir'
            w = what(d);
            out = [isempty(w.m), isempty(w.mat), isfield(w, 'path') && ~isempty(w.path)];
    end
end

function out = h_import_empty()
    L = import;
    out = [iscell(L), isempty(L)];
end

function out = h_import_wildcard()
    import matlab.lang.*
    L = import;
    out = L(:)';
end

function out = h_import_specific()
    import matlab.lang.OnOffSwitchState
    L = import;
    st = OnOffSwitchState.on;
    out = {L(:)', logical(st)};
end
