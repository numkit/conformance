% SPDX-License-Identifier: 0BSD
% 16_datatypes_table_cat_time.m — 5-Axis MATLAB R2025b API conformance probes:
% `table`, `categorical`, `datetime`, and `duration` constructors, transforms,
% relational joins, and component extractors.
%
% Unboxing helpers (defined as function handles because MATLAB scripts with
% digit-prefixed filenames cannot contain `function ... end` blocks) convert
% opaque object outputs into primitive cell tuples so `nk_conf_dump_var`
% snapshots 100% of values, names, categories, flags, and timestamps.

F = nk_api_fixtures();

unbox_tbl = @(T) {class(T), size(T), string(T.Properties.VariableNames), ...
                  reshape(string(T.Properties.RowNames), 1, []), table2cell(T)};
unbox_cat = @(C) {class(C), size(C), reshape(string(categories(C)), 1, []), ...
                  double(C), isundefined(C), isordinal(C), isprotected(C)};
unbox_dt  = @(dt) {class(dt), size(dt), year(dt), month(dt), day(dt), ...
                   hour(dt), minute(dt), second(dt)};
unbox_dur = @(d) {class(d), size(d), seconds(d)};

T_mix  = table([10; 20; 30], ["alpha"; "beta"; "gamma"], [true; false; true], ...
               'VariableNames', {'id', 'label', 'active'});
T_num  = table([1.0; 2.0; 4.0], [10.0; 20.0; 30.0], 'VariableNames', {'x', 'y'});
T_grp  = table(["G1"; "G2"; "G1"; "G2"], [2.0; 5.0; 6.0; 9.0], [10; 20; 30; 40], ...
               'VariableNames', {'grp', 'v1', 'v2'});
T_10   = table((1:10)', (101:110)', 'VariableNames', {'k', 'val'});
T_matv = table([1; 2; 3], [10, 100; 20, 200; 30, 300], 'VariableNames', {'id', 'pair'});
T_left = table([1; 2; 3], ["A"; "B"; "C"], 'VariableNames', {'key', 'lval'});
T_rght = table([2; 3; 4], [200; 300; 400], 'VariableNames', {'key', 'rval'});

C_base = categorical({'b', 'a', 'b', 'c', 'a'});
C_ord  = categorical([2, 1, 3, 2], [1, 2, 3], {'low', 'med', 'high'}, 'Ordinal', true);
C_prot = categorical({'x', 'y', 'x'}, 'Protected', true);
C_mat  = categorical({'a', 'b', 'a'; 'c', 'a', 'b'});

dt_sc  = datetime(2025, 3, 14, 9, 26, 53.25);
dt_vec = datetime([2024, 2, 29, 23, 59, 59; 2025, 1, 1, 0, 0, 0; 2025, 7, 4, 15, 30, 12.5]);
dur_sc = duration(2, 30, 45.5);

%% table
nk_probe('table', 'A', 'empty_0x0', 1, @() unbox_tbl(table()));
nk_probe('table', 'A', 'auto_varnames', 1, @() unbox_tbl(table([1; 2], ["x"; "y"])));
nk_probe('table', 'B', 'varnames_and_rownames_nv', 1, @() unbox_tbl(table([10; 20], [true; false], 'VariableNames', {'score', 'ok'}, 'RowNames', {'r1', 'r2'})));
nk_probe('table', 'B', 'varnames_eq_syntax', 1, @() unbox_tbl(table([1; 2; 3], VariableNames=["col1"])));
nk_probe('table', 'B', 'size_and_vartypes_prealloc', 1, @() unbox_tbl(table('Size', [2, 3], 'VariableTypes', {'double', 'string', 'logical'}, 'VariableNames', {'d', 's', 'b'})));
nk_probe_err('table', 'E', 'mismatched_col_heights', 1, @() table([1; 2], [1; 2; 3]));
nk_probe_err('table', 'E', 'duplicate_varnames', 1, @() table([1; 2], [3; 4], 'VariableNames', {'a', 'a'}));

%% array2table
nk_probe('array2table', 'A', 'numeric_2d_default', 1, @() unbox_tbl(array2table(F.mat)));
nk_probe('array2table', 'B', 'varnames_and_rownames', 1, @() unbox_tbl(array2table([1, 2; 3, 4], 'VariableNames', {'u', 'v'}, 'RowNames', {'rowA', 'rowB'})));
nk_probe('array2table', 'D', 'empty_0x3_and_logical', 1, @() {unbox_tbl(array2table(F.e03, 'VariableNames', {'a', 'b', 'c'})), unbox_tbl(array2table(F.log_mat))});
nk_probe_err('array2table', 'E', 'wrong_varname_count', 1, @() array2table(F.mat, 'VariableNames', {'only_one'}));

%% table2array
nk_probe('table2array', 'A', 'numeric_cols', 1, @() table2array(T_num));
nk_probe('table2array', 'D', 'multicolumn_var_flatten', 1, @() table2array(T_matv));
nk_probe('table2array', 'D', 'string_table', 1, @() table2array(table(["a"; "b"], ["c"; "d"])));
nk_probe_err('table2array', 'E', 'heterogeneous_incompatible', 1, @() table2array(table([1; 2], struct('a', {1; 2}))));

%% cell2table
nk_probe('cell2table', 'A', 'mixed_types_2d', 1, @() unbox_tbl(cell2table({'Alice', 30, true; 'Bob', 25, false}, 'VariableNames', {'Name', 'Age', 'Active'})));
nk_probe('cell2table', 'B', 'with_rownames_eq', 1, @() unbox_tbl(cell2table({10, "x"; 20, "y"}, VariableNames=["n", "tag"], RowNames=["r1", "r2"])));
nk_probe('cell2table', 'D', 'empty_0x2_cell', 1, @() unbox_tbl(cell2table(cell(0, 2), 'VariableNames', {'a', 'b'})));
nk_probe_err('cell2table', 'E', 'non_cell_err', 1, @() cell2table([1, 2; 3, 4]));

%% table2cell
nk_probe('table2cell', 'A', 'mixed_table', 1, @() table2cell(T_mix));
nk_probe('table2cell', 'D', 'drops_rownames', 1, @() table2cell(table([1; 2], 'VariableNames', {'v'}, 'RowNames', {'r1', 'r2'})));
nk_probe_err('table2cell', 'E', 'non_table_err', 1, @() table2cell([1, 2]));

%% struct2table
nk_probe('struct2table', 'A', 'struct_array_records', 1, @() unbox_tbl(struct2table(struct('id', {1; 2; 3}, 'val', {10.5; 20.0; -5.5}))));
nk_probe('struct2table', 'A', 'scalar_struct_columns', 1, @() unbox_tbl(struct2table(struct('id', [1; 2], 'name', ["a"; "b"]))));
nk_probe('struct2table', 'B', 'scalar_as_array_nv', 1, @() unbox_tbl(struct2table(struct('a', [1, 2, 3], 'b', 'hello'), 'AsArray', true)));
nk_probe('struct2table', 'B', 'scalar_as_array_eq', 1, @() unbox_tbl(struct2table(struct('x', 42, 'y', true), AsArray=true)));
nk_probe_err('struct2table', 'E', 'unequal_field_heights', 1, @() struct2table(struct('a', [1; 2], 'b', [1; 2; 3])));

%% table2struct
nk_probe('table2struct', 'A', 'default_row_struct_arr', 1, @() table2struct(T_mix));
nk_probe('table2struct', 'B', 'to_scalar_true_nv', 1, @() table2struct(T_mix, 'ToScalar', true));
nk_probe('table2struct', 'B', 'to_scalar_true_eq', 1, @() table2struct(T_num, ToScalar=true));
nk_probe_err('table2struct', 'E', 'non_table_err', 1, @() table2struct([1, 2]));

%% height
nk_probe('height', 'A', 'table_and_empty_table', 1, @() [height(T_mix), height(table())]);
nk_probe('height', 'D', 'matrix_and_3d_and_0x3', 1, @() [height(F.mat), height(F.nd3), height(F.e03)]);
nk_probe_err('height', 'E', 'no_args', 1, @() height());

%% width
nk_probe('width', 'A', 'table_and_matvar_table', 1, @() [width(T_mix), width(T_matv), width(table())]);
nk_probe('width', 'D', 'matrix_and_3d_and_3x0', 1, @() [width(F.mat), width(F.nd3), width(F.e30)]);
nk_probe_err('width', 'E', 'no_args', 1, @() width());

%% head
nk_probe('head', 'A', 'default_8_rows_table', 1, @() unbox_tbl(head(T_10)));
nk_probe('head', 'A', 'custom_k3_and_k0', 1, @() {unbox_tbl(head(T_10, 3)), unbox_tbl(head(T_10, 0))});
nk_probe('head', 'D', 'numeric_matrix_and_k_gt_n', 1, @() {head((1:10)', 4), unbox_tbl(head(T_mix, 50))});
nk_probe_err('head', 'E', 'negative_k_err', 1, @() head(T_10, -1));

%% tail
nk_probe('tail', 'A', 'default_8_rows_table', 1, @() unbox_tbl(tail(T_10)));
nk_probe('tail', 'A', 'custom_k3_and_k0', 1, @() {unbox_tbl(tail(T_10, 3)), unbox_tbl(tail(T_10, 0))});
nk_probe('tail', 'D', 'numeric_matrix_and_k_gt_n', 1, @() {tail((1:10)', 4), unbox_tbl(tail(T_mix, 50))});
nk_probe_err('tail', 'E', 'negative_k_err', 1, @() tail(T_10, -1));

%% renamevars
nk_probe('renamevars', 'A', 'by_cellstr_names', 1, @() unbox_tbl(renamevars(T_mix, {'id', 'active'}, {'key', 'enabled'})));
nk_probe('renamevars', 'B', 'by_index_and_string', 1, @() unbox_tbl(renamevars(T_mix, 2, "title")));
nk_probe_err('renamevars', 'E', 'nonexistent_var', 1, @() renamevars(T_mix, 'no_such_col', 'x'));

%% removevars
nk_probe('removevars', 'A', 'by_name_char', 1, @() unbox_tbl(removevars(T_mix, 'label')));
nk_probe('removevars', 'D', 'by_indices_and_logical', 1, @() {unbox_tbl(removevars(T_mix, [1, 3])), unbox_tbl(removevars(T_mix, [false, true, false]))});
nk_probe_err('removevars', 'E', 'nonexistent_var', 1, @() removevars(T_mix, 'no_such_col'));

%% addvars
nk_probe('addvars', 'A', 'append_end_auto', 1, @() unbox_tbl(addvars(T_num, [100; 200; 300], 'NewVariableNames', {'z'})));
nk_probe('addvars', 'B', 'before_by_name_nv', 1, @() unbox_tbl(addvars(T_mix, [1.5; 2.5; 3.5], 'Before', 'label', 'NewVariableNames', {'wt'})));
nk_probe('addvars', 'B', 'after_by_index_eq', 1, @() unbox_tbl(addvars(T_mix, ["p"; "q"; "r"], After=1, NewVariableNames=["code"])));
nk_probe_err('addvars', 'E', 'wrong_row_height', 1, @() addvars(T_mix, [1; 2]));

%% movevars
nk_probe('movevars', 'B', 'before_first_nv', 1, @() unbox_tbl(movevars(T_mix, 'active', 'Before', 1)));
nk_probe('movevars', 'B', 'after_name_eq', 1, @() unbox_tbl(movevars(T_mix, "id", After="label")));
nk_probe('movevars', 'A', 'multi_vars_to_front', 1, @() unbox_tbl(movevars(T_mix, {'label', 'active'}, 'Before', 'id')));
nk_probe_err('movevars', 'E', 'nonexistent_var', 1, @() movevars(T_mix, 'nope', 'Before', 1));

%% splitvars
nk_probe('splitvars', 'A', 'auto_split_all_multivar', 1, @() unbox_tbl(splitvars(T_matv)));
nk_probe('splitvars', 'B', 'named_split_nv', 1, @() unbox_tbl(splitvars(T_matv, 'pair', 'NewVariableNames', {'p_lo', 'p_hi'})));
nk_probe_err('splitvars', 'E', 'wrong_new_names_count', 1, @() splitvars(T_matv, 'pair', 'NewVariableNames', {'only_one'}));

%% mergevars
nk_probe('mergevars', 'A', 'merge_by_names_nv', 1, @() unbox_tbl(mergevars(T_num, {'x', 'y'}, 'NewVariableName', 'xy')));
nk_probe('mergevars', 'B', 'merge_by_indices_eq', 1, @() unbox_tbl(mergevars(T_grp, [2, 3], NewVariableName="vals")));
nk_probe_err('mergevars', 'E', 'nonexistent_var', 1, @() mergevars(T_num, {'x', 'missing_col'}));

%% innerjoin
nk_probe('innerjoin', 'A', 'shared_key_unboxed', 1, @() unbox_tbl(innerjoin(T_left, T_rght)));
nk_probe('innerjoin', 'B', 'explicit_left_right_keys', 1, @() unbox_tbl(innerjoin(renamevars(T_left, 'key', 'k1'), renamevars(T_rght, 'key', 'k2'), 'LeftKeys', 'k1', 'RightKeys', 'k2')));
nk_probe('innerjoin', 'C', 'nout3_with_row_indices', 3, @() innerjoin(T_left, T_rght));
nk_probe_err('innerjoin', 'E', 'no_shared_key_err', 1, @() innerjoin(table([1; 2], 'VariableNames', {'a'}), table([1; 2], 'VariableNames', {'b'})));

%% outerjoin
nk_probe('outerjoin', 'A', 'full_default_unboxed', 1, @() unbox_tbl(outerjoin(T_left, T_rght)));
nk_probe('outerjoin', 'B', 'merge_keys_true_nv', 1, @() unbox_tbl(outerjoin(T_left, T_rght, 'MergeKeys', true)));
nk_probe('outerjoin', 'B', 'type_left_and_right_eq', 1, @() {unbox_tbl(outerjoin(T_left, T_rght, Type="left", MergeKeys=true)), unbox_tbl(outerjoin(T_left, T_rght, Type="right", MergeKeys=true))});
nk_probe('outerjoin', 'C', 'nout3_with_row_indices', 3, @() outerjoin(T_left, T_rght, 'MergeKeys', true));
nk_probe_err('outerjoin', 'E', 'no_shared_key_err', 1, @() outerjoin(table([1; 2], 'VariableNames', {'a'}), table([1; 2], 'VariableNames', {'b'})));

%% varfun
nk_probe('varfun', 'A', 'default_table_out', 1, @() unbox_tbl(varfun(@sum, T_num)));
nk_probe('varfun', 'B', 'output_uniform_nv', 1, @() varfun(@mean, T_num, 'OutputFormat', 'uniform'));
nk_probe('varfun', 'B', 'output_cell_eq', 1, @() varfun(@(v) [min(v), max(v)], T_num, OutputFormat="cell"));
nk_probe('varfun', 'B', 'grouped_input_vars', 1, @() unbox_tbl(varfun(@sum, T_grp, 'GroupingVariables', 'grp', 'InputVariables', {'v1', 'v2'})));
nk_probe_err('varfun', 'E', 'non_scalar_uniform_err', 1, @() varfun(@(v) v(1:2), T_num, 'OutputFormat', 'uniform'));

%% rowfun
nk_probe('rowfun', 'A', 'default_table_out', 1, @() unbox_tbl(rowfun(@(a, b) a + 2 * b, T_num, 'OutputVariableNames', {'lin'})));
nk_probe('rowfun', 'B', 'output_uniform_nv', 1, @() rowfun(@hypot, table([3; 5], [4; 12], 'VariableNames', {'dx', 'dy'}), 'OutputFormat', 'uniform'));
nk_probe('rowfun', 'B', 'output_cell_inputvars_eq', 1, @() rowfun(@(a, b) [a, b], T_grp, InputVariables=["v1", "v2"], OutputFormat="cell"));
nk_probe_err('rowfun', 'E', 'non_function_first_arg', 1, @() rowfun(123, T_num));

%% categorical
nk_probe('categorical', 'A', 'from_cellstr', 1, @() unbox_cat(categorical({'b', 'a', 'b', 'c'})));
nk_probe('categorical', 'D', 'from_str_with_missing', 1, @() unbox_cat(categorical(["red", string(NaN), "blue", "red"])));
nk_probe('categorical', 'A', 'valueset_with_unused_and_undef', 1, @() unbox_cat(categorical({'b', 'a', 'd'}, {'a', 'b', 'c'})));
nk_probe('categorical', 'A', 'valueset_and_catnames_num', 1, @() unbox_cat(categorical([1, 3, 2, 99], [1, 2, 3], {'sm', 'md', 'lg'})));
nk_probe('categorical', 'B', 'ordinal_and_protected_nv', 1, @() {unbox_cat(C_ord), C_ord(1) < C_ord(3), unbox_cat(C_prot)});
nk_probe('categorical', 'B', 'ordinal_eq_syntax', 1, @() unbox_cat(categorical(["lo", "hi", "lo"], ["lo", "hi"], Ordinal=true, Protected=true)));
nk_probe_err('categorical', 'E', 'mismatched_valueset_names', 1, @() categorical([1, 2], [1, 2, 3], {'only_one'}));

%% categories
nk_probe('categories', 'A', 'default_cellstr_col', 1, @() categories(C_ord));
nk_probe('categories', 'B', 'output_type_string_nv', 1, @() categories(C_ord, 'OutputType', 'string'));
nk_probe('categories', 'D', 'empty_categorical', 1, @() categories(categorical({})));
nk_probe_err('categories', 'E', 'non_categorical_err', 1, @() categories(123));

%% countcats
nk_probe('countcats', 'A', 'row_and_col_vectors', 1, @() {countcats(C_base), countcats(reshape(C_base, [], 1))});
nk_probe('countcats', 'A', 'matrix_dim1_and_dim2', 1, @() {countcats(C_mat), countcats(C_mat, 2)});
nk_probe('countcats', 'D', 'includes_zero_unused_cat', 1, @() countcats(categorical({'a', 'a'}, {'a', 'b', 'c'})));
nk_probe_err('countcats', 'E', 'bad_dim_zero', 1, @() countcats(C_mat, 0));

%% iscategory
nk_probe('iscategory', 'A', 'single_and_cellstr', 1, @() {iscategory(C_base, 'a'), iscategory(C_base, {'a', 'z', 'c'})});
nk_probe('iscategory', 'D', 'string_array_query', 1, @() iscategory(C_ord, ["low", "none"; "high", "med"]));
nk_probe_err('iscategory', 'E', 'one_arg', 1, @() iscategory(C_base));

%% isordinal
nk_probe('isordinal', 'A', 'false_and_true', 1, @() [isordinal(C_base), isordinal(C_ord)]);
nk_probe_err('isordinal', 'E', 'too_many_outs', 2, @() isordinal(C_ord));

%% isprotected
nk_probe('isprotected', 'A', 'false_unprot_ordprot_true', 1, @() [isprotected(C_base), isprotected(C_ord), isprotected(C_prot)]);
nk_probe_err('isprotected', 'E', 'too_many_outs', 2, @() isprotected(C_prot));

%% isundefined
nk_probe('isundefined', 'A', 'with_missing_and_empty_char', 1, @() isundefined(categorical({'a', '', 'b'})));
nk_probe('isundefined', 'D', 'matrix_2d', 1, @() isundefined(categorical(["x", string(NaN); "y", "z"])));
nk_probe_err('isundefined', 'E', 'too_many_outs', 2, @() isundefined(C_base));

%% addcats
nk_probe('addcats', 'A', 'append_end_unordered', 1, @() unbox_cat(addcats(C_base, {'d', 'e'})));
nk_probe('addcats', 'B', 'ordinal_before_and_after', 1, @() {unbox_cat(addcats(C_ord, 'tiny', 'Before', 'low')), unbox_cat(addcats(C_ord, 'mid_hi', 'After', 'med'))});
nk_probe_err('addcats', 'E', 'ordinal_missing_pos_err', 1, @() addcats(C_ord, 'extra'));

%% removecats
nk_probe('removecats', 'A', 'one_arg_unused_only', 1, @() unbox_cat(removecats(categorical({'a', 'c'}, {'a', 'b', 'c', 'd'}))));
nk_probe('removecats', 'A', 'explicit_active_becomes_undef', 1, @() unbox_cat(removecats(C_base, 'b')));
nk_probe_err('removecats', 'E', 'too_many_outs', 2, @() removecats(C_base));

%% renamecats
nk_probe('renamecats', 'A', 'rename_all_2arg', 1, @() unbox_cat(renamecats(C_base, {'A', 'B', 'C'})));
nk_probe('renamecats', 'A', 'rename_subset_3arg', 1, @() unbox_cat(renamecats(C_base, {'a', 'c'}, {'alpha', 'gamma'})));
nk_probe_err('renamecats', 'E', 'wrong_count_2arg', 1, @() renamecats(C_base, {'only_one'}));

%% reordercats
nk_probe('reordercats', 'A', 'alpha_default_1arg', 1, @() unbox_cat(reordercats(categorical({'z', 'a', 'm'}, {'z', 'm', 'a'}))));
nk_probe('reordercats', 'A', 'explicit_perm_2arg', 1, @() unbox_cat(reordercats(C_base, {'c', 'a', 'b'})));
nk_probe_err('reordercats', 'E', 'incomplete_cat_list', 1, @() reordercats(C_base, {'a', 'b'}));

%% mergecats
nk_probe('mergecats', 'A', 'merge_into_first_2arg', 1, @() unbox_cat(mergecats(C_base, {'a', 'c'})));
nk_probe('mergecats', 'A', 'merge_into_new_3arg', 1, @() unbox_cat(mergecats(C_base, {'a', 'b'}, 'ab')));
nk_probe_err('mergecats', 'E', 'ordinal_nonconsecutive_err', 1, @() mergecats(C_ord, {'low', 'high'}));

%% datetime
nk_probe('datetime', 'A', 'ymd_3args_and_broadcast', 1, @() {unbox_dt(datetime(2025, 3, 14)), unbox_dt(datetime(2025, [1, 6, 12], 15))});
nk_probe('datetime', 'A', 'ymdhms_6args_and_overflow', 1, @() {unbox_dt(dt_sc), unbox_dt(datetime(2025, 1, 32, 25, 0, 0))});
nk_probe('datetime', 'D', 'datevec_nx3_and_nx6_matrix', 1, @() {unbox_dt(datetime([2024, 2, 29; 2025, 12, 31])), unbox_dt(dt_vec)});
nk_probe('datetime', 'B', 'convertfrom_posixtime_nv', 1, @() unbox_dt(datetime([0, 86400, 1735689600], 'ConvertFrom', 'posixtime')));
nk_probe('datetime', 'B', 'inputformat_str_nv_and_eq', 1, @() {unbox_dt(datetime(["2025-03-14", "2024-02-29"], 'InputFormat', 'yyyy-MM-dd')), unbox_dt(datetime('2025-07-04 18:30:15', InputFormat='yyyy-MM-dd HH:mm:ss'))});
nk_probe_err('datetime', 'E', 'bad_2col_matrix_err', 1, @() datetime([2025, 3]));
nk_probe_err('datetime', 'E', 'unparseable_inputformat', 1, @() datetime("not-a-date", 'InputFormat', 'yyyy-MM-dd'));

%% year
nk_probe('year', 'A', 'scalar_and_vec', 1, @() {year(dt_sc), year(dt_vec)});
nk_probe_err('year', 'E', 'too_many_outs', 2, @() year(dt_sc));

%% month
nk_probe('month', 'A', 'numeric_default', 1, @() month(dt_vec));
nk_probe('month', 'B', 'name_and_shortname', 1, @() {month(dt_sc, 'name'), month(dt_vec, 'shortname')});
nk_probe_err('month', 'E', 'invalid_kind_flag', 1, @() month(dt_sc, 'bad_month_kind'));

%% day
nk_probe('day', 'A', 'dayofmonth_default', 1, @() day(dt_vec));
nk_probe('day', 'B', 'dayofyear_leap_vs_nonleap', 1, @() day(datetime([2024, 2025], 3, 1), 'dayofyear'));
nk_probe('day', 'B', 'dayofweek_and_iso_and_name', 1, @() {day(dt_sc, 'dayofweek'), day(dt_sc, 'iso-dayofweek'), day(dt_sc, 'shortname')});
nk_probe_err('day', 'E', 'invalid_kind_flag', 1, @() day(dt_sc, 'bad_day_kind'));

%% hour
nk_probe('hour', 'A', 'scalar_and_vec', 1, @() {hour(dt_sc), hour(dt_vec)});
nk_probe_err('hour', 'E', 'too_many_outs', 2, @() hour(dt_sc));

%% minute
nk_probe('minute', 'A', 'scalar_and_vec', 1, @() {minute(dt_sc), minute(dt_vec)});
nk_probe_err('minute', 'E', 'too_many_outs', 2, @() minute(dt_sc));

%% second
nk_probe('second', 'A', 'secondofminute_frac', 1, @() {second(dt_sc), second(dt_vec)});
nk_probe('second', 'B', 'secondofday_flag', 1, @() second(datetime(2025, 1, 1, 1, 2, 3.5), 'secondofday'));
nk_probe_err('second', 'E', 'invalid_kind_flag', 1, @() second(dt_sc, 'bad_sec_kind'));

%% ymd
nk_probe('ymd', 'C', 'nout3_scalar', 3, @() ymd(dt_sc));
nk_probe('ymd', 'C', 'nout3_vector', 3, @() ymd(dt_vec));
nk_probe_err('ymd', 'E', 'too_many_outs', 4, @() ymd(dt_sc));

%% hms
nk_probe('hms', 'C', 'nout3_datetime', 3, @() hms(dt_sc));
nk_probe('hms', 'C', 'nout3_duration_norm', 3, @() hms(duration(27, 90, 45.25)));
nk_probe_err('hms', 'E', 'too_many_outs', 4, @() hms(dt_sc));

%% eomday
nk_probe('eomday', 'A', 'leap_and_century_feb', 1, @() [eomday(2024, 2), eomday(2025, 2), eomday(1900, 2), eomday(2000, 2)]);
nk_probe('eomday', 'D', 'all_12_months_broadcast', 1, @() eomday(2025, 1:12));
nk_probe_err('eomday', 'E', 'invalid_month_13', 1, @() eomday(2025, 13));

%% days
nk_probe('days', 'A', 'numeric_to_duration', 1, @() unbox_dur(days([1, 2.5, -0.5])));
nk_probe('days', 'D', 'duration_to_double', 1, @() days(duration(36, 0, 0)));
nk_probe_err('days', 'E', 'char_input_err', 1, @() days('abc'));

%% hours
nk_probe('hours', 'A', 'numeric_to_duration', 1, @() unbox_dur(hours([1.5, -2, 0])));
nk_probe('hours', 'D', 'duration_to_double', 1, @() hours(dur_sc));
nk_probe_err('hours', 'E', 'char_input_err', 1, @() hours('abc'));

%% minutes
nk_probe('minutes', 'A', 'numeric_to_duration', 1, @() unbox_dur(minutes([30, -15, 90])));
nk_probe('minutes', 'D', 'duration_to_double', 1, @() minutes(duration(1, 15, 30)));
nk_probe_err('minutes', 'E', 'char_input_err', 1, @() minutes('abc'));

%% seconds
nk_probe('seconds', 'A', 'matrix_to_duration', 1, @() unbox_dur(seconds(F.mat)));
nk_probe('seconds', 'D', 'duration_to_double', 1, @() seconds(dur_sc));
nk_probe_err('seconds', 'E', 'char_input_err', 1, @() seconds('abc'));

%% milliseconds
nk_probe('milliseconds', 'A', 'numeric_to_duration', 1, @() unbox_dur(milliseconds([500, 1250, -250])));
nk_probe('milliseconds', 'D', 'duration_to_double', 1, @() milliseconds(duration(0, 0, 1.25)));
nk_probe_err('milliseconds', 'E', 'char_input_err', 1, @() milliseconds('abc'));

%% duration
nk_probe('duration', 'A', 'hms_3args_and_broadcast', 1, @() {unbox_dur(dur_sc), unbox_dur(duration([1, 2], 15, [0, 30]))});
nk_probe('duration', 'A', 'hmsms_4args', 1, @() unbox_dur(duration(0, 1, 2, 500)));
nk_probe('duration', 'D', 'nx3_hms_matrix', 1, @() unbox_dur(duration([1, 0, 0; 0, 30, 15; -1, -15, 0])));
nk_probe('duration', 'B', 'inputformat_str_nv', 1, @() unbox_dur(duration(["01:30:00", "02:15:45"], 'InputFormat', 'hh:mm:ss')));
nk_probe_err('duration', 'E', 'bad_2col_matrix_err', 1, @() duration([1, 30]));
