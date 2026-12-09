% SPDX-License-Identifier: 0BSD
% 15_datatypes_cell_struct_dict.m — 5-Axis MATLAB R2025b API conformance probes:
% cell arrays, struct arrays, functional mapping (`cellfun`, `arrayfun`, `structfun`),
% and function-handle reflection/dispatch (`str2func`, `func2str`, `feval`).

F = nk_api_fixtures();

S_base   = struct('b', 20, 'a', 10, 'c', 30);
S_arr    = struct('id', {1, 2; 3, 4}, 'val', {10.5, -2.0; 0.0, 7.25});
S_nested = struct('tag', {'first', 'second'}, 'f', {[10, 20, 30], [40, 50, 60]});
S_deep   = struct('lvl1', struct('vec', {[1, 2], [3, 4, 5]}));
C_tuple3 = {100, 'numkit', [1, 2, 3]};

%% cell
nk_probe_err('cell', 'E', 'zero_args_err', 1, @() cell());
nk_probe('cell', 'A', 'scalar_zero_0x0', 1, @() cell(0));
nk_probe('cell', 'A', 'scalar_n_square', 1, @() cell(3));
nk_probe('cell', 'A', 'rect_2x3', 1, @() cell(2, 3));
nk_probe('cell', 'A', 'size_vec_3d', 1, @() cell([2, 3, 2]));
nk_probe('cell', 'D', 'nontrivial_empties', 1, @() {cell(0, 3), cell(3, 0), cell(2, 0, 3)});
nk_probe_err('cell', 'E', 'non_integer_size', 1, @() cell(2.5));
nk_probe_err('cell', 'E', 'nan_size', 1, @() cell(NaN));

%% cell2mat
nk_probe('cell2mat', 'A', 'numeric_block_tiles', 1, @() cell2mat({[1, 2; 3, 4], [5; 6]; [7, 8], 9}));
nk_probe('cell2mat', 'D', 'with_empty_tiles', 1, @() cell2mat({[1, 2], []; [3, 4], []}));
nk_probe('cell2mat', 'D', 'empty_cell_0x0', 1, @() cell2mat({}));
nk_probe('cell2mat', 'D', 'char_tiles', 1, @() cell2mat({'ab', 'cde'; 'fg', 'hij'}));
nk_probe('cell2mat', 'D', 'logical_and_single', 1, @() {cell2mat({true, [false, true]}), cell2mat({single(1.5), 2.5})});
nk_probe('cell2mat', 'D', 'blocks_3d', 1, @() cell2mat(reshape({1, 2, 3, 4, 5, 6, 7, 8}, 2, 2, 2)));
nk_probe_err('cell2mat', 'E', 'nested_cell_unsupported', 1, @() cell2mat({{1}, {2}}));
nk_probe_err('cell2mat', 'E', 'inconsistent_tile_dims', 1, @() cell2mat({[1, 2], [3; 4]}));

%% num2cell
nk_probe('num2cell', 'A', 'one_arg_2d', 1, @() num2cell(F.mat));
nk_probe('num2cell', 'A', 'dim1_columns', 1, @() num2cell(F.mat, 1));
nk_probe('num2cell', 'A', 'dim2_rows', 1, @() num2cell(F.mat, 2));
nk_probe('num2cell', 'A', 'dim_gt_ndims', 1, @() num2cell(F.mat, 4));
nk_probe('num2cell', 'A', 'vecdim_1_2_on_3d', 1, @() num2cell(F.nd3, [1, 2]));
nk_probe('num2cell', 'A', 'vecdim_1_3_on_3d', 1, @() num2cell(F.nd3, [1, 3]));
nk_probe('num2cell', 'D', 'char_and_empty_0x3', 1, @() {num2cell('abc'), num2cell(F.e03)});
nk_probe_err('num2cell', 'E', 'bad_dim_zero', 1, @() num2cell(F.mat, 0));

%% mat2cell
nk_probe('mat2cell', 'A', 'split_2d_4x4', 1, @() mat2cell(F.sq, [1, 3], [2, 2]));
nk_probe('mat2cell', 'A', 'split_2d_with_zero_blocks', 1, @() mat2cell(F.mat, [0, 2, 1], [1, 3, 0]));
nk_probe('mat2cell', 'A', 'split_col_vec', 1, @() mat2cell(F.col, [2, 3], 1));
nk_probe('mat2cell', 'A', 'split_3d_array', 1, @() mat2cell(F.nd3, [1, 1], [1, 2], [1, 1]));
nk_probe('mat2cell', 'D', 'char_and_logical_2d', 1, @() {mat2cell(F.chr2d, [1, 2], [2, 3]), mat2cell(F.log_mat, [2, 1], [1, 2])});
nk_probe_err('mat2cell', 'E', 'sum_mismatch_err', 1, @() mat2cell(F.mat, [1, 1], [2, 2]));
nk_probe_err('mat2cell', 'E', 'negative_block_err', 1, @() mat2cell(F.mat, [-1, 4], [2, 2]));

%% cell2struct
nk_probe('cell2struct', 'A', 'dim1_columns_as_records', 1, @() cell2struct({'Alice', 'Bob'; 30, 25}, {'name', 'age'}, 1));
nk_probe('cell2struct', 'A', 'dim2_rows_as_records', 1, @() cell2struct({'Alice', 30; 'Bob', 25}, {'name', 'age'}, 2));
nk_probe('cell2struct', 'A', 'dim3_on_3d_cell', 1, @() cell2struct(reshape({1, 2, 3, 4, 10, 20, 30, 40}, 2, 2, 2), {'lo', 'hi'}, 3));
nk_probe('cell2struct', 'B', 'string_fieldnames', 1, @() cell2struct({10; 20; 30}, ["x", "y", "z"], 1));
nk_probe('cell2struct', 'D', 'empty_2x0_cell_dim1', 1, @() cell2struct(cell(2, 0), {'a', 'b'}, 1));
nk_probe_err('cell2struct', 'E', 'field_count_mismatch', 1, @() cell2struct({1, 2, 3}, {'a', 'b'}, 2));
nk_probe_err('cell2struct', 'E', 'invalid_fieldname', 1, @() cell2struct({1}, {'123bad'}, 1));

%% struct2cell
nk_probe('struct2cell', 'A', 'scalar_struct', 1, @() struct2cell(S_base));
nk_probe('struct2cell', 'D', 'row_struct_1x2', 1, @() struct2cell(S_nested));
nk_probe('struct2cell', 'D', 'col_struct_2x1', 1, @() struct2cell(reshape(S_nested, 2, 1)));
nk_probe('struct2cell', 'D', 'mat_struct_2x2', 1, @() struct2cell(S_arr));
nk_probe('struct2cell', 'D', 'zero_fields_and_0x0', 1, @() {struct2cell(struct()), struct2cell(struct([]))});
nk_probe_err('struct2cell', 'E', 'non_struct_err', 1, @() struct2cell(123));
nk_probe_err('struct2cell', 'E', 'too_many_outs', 2, @() struct2cell(S_base));

%% deal
nk_probe('deal', 'A', 'single_to_nout1', 1, @() deal(42));
nk_probe('deal', 'C', 'single_broadcast_nout3', 3, @() deal(7.5));
nk_probe('deal', 'C', 'array_broadcast_nout4', 4, @() deal([1, 2; 3, 4]));
nk_probe('deal', 'C', 'matching_3_to_3', 3, @() deal(10, 'hi', [true, false]));
nk_probe('deal', 'C', 'cell_cslist_expand_nout3', 3, @() deal(C_tuple3{:}));
nk_probe('deal', 'D', 'matching_2_structs_strings', 2, @() deal(S_base, F.str_arr));
nk_probe_err('deal', 'E', 'no_args', 1, @() deal());
nk_probe_err('deal', 'E', 'mismatched_nin_nout', 3, @() deal(1, 2));

%% cellfun
nk_probe('cellfun', 'A', 'handle_numel', 1, @() cellfun(@numel, F.cstr));
nk_probe('cellfun', 'D', 'handle_char_output', 1, @() cellfun(@(s) s(1), F.cstr));
nk_probe('cellfun', 'A', 'multi_cells_plus', 1, @() cellfun(@plus, {1, 2; 3, 4}, {10, 20; 30, 40}));
nk_probe('cellfun', 'B', 'uniform_false_nv', 1, @() cellfun(@(a, b) [a, '_', b], {'x', 'y'}, {'1', '2'}, 'UniformOutput', false));
nk_probe('cellfun', 'B', 'uniform_false_eq', 1, @() cellfun(@(n) 1:n, {1, 3, 2}, UniformOutput=false));
nk_probe('cellfun', 'C', 'nout2_max_val_idx', 2, @() cellfun(@max, {[3, 9, 1], [10, 2], [-5, -1, -3]}));
nk_probe('cellfun', 'B', 'error_handler_uniform', 1, @() cellfun(@(s) s(4), {'abcd', 'xy', 'pqrs'}, 'ErrorHandler', @(S, varargin) '?'));
nk_probe('cellfun', 'B', 'error_handler_index_nonunif', 1, @() cellfun(@(v) v(3), {[10, 20, 30], [5]}, 'UniformOutput', false, 'ErrorHandler', @(S, varargin) -S.index));
nk_probe('cellfun', 'B', 'legacy_isempty', 1, @() cellfun('isempty', {[], 1, '', zeros(0, 3), "a"}));
nk_probe('cellfun', 'B', 'legacy_islogical', 1, @() cellfun('islogical', {true, 1, [false, true], '0'}));
nk_probe('cellfun', 'B', 'legacy_isreal', 1, @() cellfun('isreal', {1.5, 1 + 2i, int32(-3), 'abc'}));
nk_probe('cellfun', 'B', 'legacy_length', 1, @() cellfun('length', {[], [1, 2, 3], zeros(4, 2), zeros(0, 5)}));
nk_probe('cellfun', 'B', 'legacy_ndims', 1, @() cellfun('ndims', {1, zeros(2, 3), zeros(2, 3, 4)}));
nk_probe('cellfun', 'B', 'legacy_prodofsize', 1, @() cellfun('prodofsize', {[], [1, 2, 3], zeros(2, 4)}));
nk_probe('cellfun', 'B', 'legacy_size_k', 1, @() {cellfun('size', {zeros(2, 5), zeros(3, 1), []}, 1), cellfun('size', {zeros(2, 5), zeros(3, 1), []}, 2)});
nk_probe('cellfun', 'B', 'legacy_isclass', 1, @() {cellfun('isclass', {1.0, 'abc', int32(5), {1}}, 'double'), cellfun('isclass', {1.0, 'abc', int32(5)}, 'char')});
nk_probe('cellfun', 'D', 'empty_cell_0x3_preserve', 1, @() cellfun(@numel, cell(0, 3)));
nk_probe_err('cellfun', 'E', 'non_scalar_uniform_err', 1, @() cellfun(@(x) [x, x], {1, 2}));
nk_probe_err('cellfun', 'E', 'mismatched_cell_dims', 1, @() cellfun(@plus, {1, 2}, {1, 2, 3}));
nk_probe_err('cellfun', 'E', 'unknown_legacy_str', 1, @() cellfun('not_a_legacy_fn', {1, 2}));

%% arrayfun
nk_probe('arrayfun', 'A', 'unary_2d_poly', 1, @() arrayfun(@(x) x^2 - 1, F.mat));
nk_probe('arrayfun', 'A', 'binary_hypot', 1, @() arrayfun(@hypot, [3, 5; 8, 7], [4, 12; 15, 24]));
nk_probe('arrayfun', 'A', 'ternary_fma', 1, @() arrayfun(@(a, b, c) a * b + c, [1, 2, 3], [10, 20, 30], [5, -5, 0]));
nk_probe('arrayfun', 'B', 'uniform_false_nv', 1, @() arrayfun(@(n) 1:n, [1, 3, 2], 'UniformOutput', false));
nk_probe('arrayfun', 'B', 'uniform_false_eq', 1, @() arrayfun(@(x) [x, -x], [4, 7], UniformOutput=false));
nk_probe('arrayfun', 'C', 'nout2_quot_rem', 2, @() arrayfun(@(a, b) deal(floor(a / b), mod(a, b)), [10, 17, 25], [3, 5, 4]));
nk_probe('arrayfun', 'B', 'error_handler_oob', 1, @() arrayfun(@(k) F.row(k), [1, 3, 99], 'ErrorHandler', @(S, varargin) -S.index));
nk_probe('arrayfun', 'D', 'struct_array_2x2', 1, @() arrayfun(@(s) s.id * 10 + s.val, S_arr));
nk_probe('arrayfun', 'D', 'int_and_empty_0x3', 1, @() {arrayfun(@(x) x > 0, F.i32), arrayfun(@(x) x + 1, F.e03)});
nk_probe_err('arrayfun', 'E', 'non_scalar_uniform_err', 1, @() arrayfun(@(n) 1:n, [2, 3]));
nk_probe_err('arrayfun', 'E', 'size_mismatch_err', 1, @() arrayfun(@plus, [1, 2], [1, 2, 3]));

%% struct
nk_probe('struct', 'A', 'zero_args_scalar', 1, @() struct());
nk_probe('struct', 'A', 'empty_brackets_0x0', 1, @() struct([]));
nk_probe('struct', 'A', 'scalar_multi_fields', 1, @() struct('a', 10, 'b', [1, 2, 3], 'c', 'hi'));
nk_probe('struct', 'A', 'cell_and_scalar_broadcast_2x2', 1, @() struct('id', {1, 2; 3, 4}, 'kind', 'node'));
nk_probe('struct', 'A', 'double_brace_cell_field', 1, @() struct('items', {{'x', 'y', 'z'}}, 'count', 3));
nk_probe('struct', 'D', 'empty_cell_0x0_and_0x3', 1, @() {struct('a', {}, 'b', 1), struct('a', cell(0, 3), 'b', 'x')});
nk_probe('struct', 'D', 'copy_struct_arg', 1, @() struct(S_base));
nk_probe_err('struct', 'E', 'odd_nv_args', 1, @() struct('a', 1, 'b'));
nk_probe_err('struct', 'E', 'mismatched_cell_dims', 1, @() struct('a', {1, 2}, 'b', {1, 2, 3}));
nk_probe_err('struct', 'E', 'invalid_fieldname', 1, @() struct('1bad_name', 10));

%% fieldnames
nk_probe('fieldnames', 'A', 'insertion_order', 1, @() fieldnames(S_base));
nk_probe('fieldnames', 'D', 'struct_array_2x2', 1, @() fieldnames(S_arr));
nk_probe('fieldnames', 'D', 'zero_fields_and_0x0_typed', 1, @() {fieldnames(struct()), fieldnames(struct('u', {}, 'v', {}))});
nk_probe_err('fieldnames', 'E', 'numeric_err', 1, @() fieldnames(123));
nk_probe_err('fieldnames', 'E', 'too_many_outs', 2, @() fieldnames(S_base));

%% isfield
nk_probe('isfield', 'A', 'char_hit_and_miss', 1, @() [isfield(S_base, 'a'), isfield(S_base, 'z')]);
nk_probe('isfield', 'B', 'string_scalar', 1, @() [isfield(S_base, "b"), isfield(S_base, "nope")]);
nk_probe('isfield', 'D', 'cellstr_array', 1, @() isfield(S_base, {'a', 'missing', 'c', 'b'}));
nk_probe('isfield', 'D', 'string_2d_array', 1, @() isfield(S_base, ["a", "x"; "y", "c"]));
nk_probe('isfield', 'D', 'empty_0x0_typed_and_nonstruct', 1, @() [isfield(struct('k', {}), 'k'), isfield(123, 'a')]);
nk_probe_err('isfield', 'E', 'one_arg', 1, @() isfield(S_base));
nk_probe_err('isfield', 'E', 'too_many_outs', 2, @() isfield(S_base, 'a'));

%% getfield
nk_probe('getfield', 'A', 'scalar_char', 1, @() getfield(S_base, 'c'));
nk_probe('getfield', 'B', 'scalar_string', 1, @() getfield(S_base, "a"));
nk_probe('getfield', 'A', 'struct_arr_elem', 1, @() getfield(S_nested, {2}, 'tag'));
nk_probe('getfield', 'A', 'nested_struct_and_vec_idx', 1, @() getfield(S_nested, {2}, 'f', {3}));
nk_probe('getfield', 'A', 'deep_multi_level_idx', 1, @() getfield(S_deep, 'lvl1', {2}, 'vec', {3}));
nk_probe('getfield', 'D', 'sub2d_struct_idx', 1, @() getfield(S_arr, {2, 1}, 'id'));
nk_probe_err('getfield', 'E', 'nonexistent_field', 1, @() getfield(S_base, 'no_such_field'));
nk_probe_err('getfield', 'E', 'oob_struct_index', 1, @() getfield(S_nested, {9}, 'tag'));

%% setfield
nk_probe('setfield', 'A', 'update_existing', 1, @() setfield(S_base, 'a', 999));
nk_probe('setfield', 'A', 'create_new_field', 1, @() setfield(S_base, 'd', [7, 8]));
nk_probe('setfield', 'A', 'struct_arr_elem', 1, @() setfield(S_nested, {1}, 'tag', 'updated'));
nk_probe('setfield', 'A', 'nested_struct_and_vec_idx', 1, @() setfield(S_nested, {2}, 'f', {3}, 777));
nk_probe('setfield', 'A', 'deep_autovivify', 1, @() setfield(struct(), 'outer', 'inner', 42));
nk_probe('setfield', 'D', 'sub2d_struct_idx', 1, @() setfield(S_arr, {1, 2}, 'val', 123.5));
nk_probe_err('setfield', 'E', 'two_args', 1, @() setfield(S_base, 'a'));
nk_probe_err('setfield', 'E', 'invalid_fieldname', 1, @() setfield(S_base, 'bad-field', 1));

%% rmfield
nk_probe('rmfield', 'A', 'single_char', 1, @() rmfield(S_base, 'a'));
nk_probe('rmfield', 'B', 'single_string', 1, @() rmfield(S_base, "b"));
nk_probe('rmfield', 'A', 'cellstr_list', 1, @() rmfield(S_base, {'b', 'c'}));
nk_probe('rmfield', 'D', 'string_vec_list', 1, @() rmfield(S_base, ["a", "c"]));
nk_probe('rmfield', 'D', 'struct_array_2x2', 1, @() rmfield(S_arr, 'val'));
nk_probe('rmfield', 'D', 'empty_cell_noop', 1, @() rmfield(S_base, {}));
nk_probe_err('rmfield', 'E', 'nonexistent_field', 1, @() rmfield(S_base, 'missing_f'));
nk_probe_err('rmfield', 'E', 'non_struct_err', 1, @() rmfield(123, 'a'));

%% orderfields
nk_probe('orderfields', 'A', 'ascii_alpha_1out', 1, @() orderfields(struct('z', 1, 'a', 2, 'B', 3, 'm', 4)));
nk_probe('orderfields', 'C', 'ascii_alpha_nout2_perm', 2, @() orderfields(struct('z', 1, 'a', 2, 'B', 3, 'm', 4)));
nk_probe('orderfields', 'A', 'template_struct_1out', 1, @() orderfields(S_base, struct('c', 0, 'b', 0, 'a', 0)));
nk_probe('orderfields', 'C', 'template_struct_nout2', 2, @() orderfields(S_base, struct('a', 0, 'c', 0, 'b', 0)));
nk_probe('orderfields', 'B', 'cellstr_names_nout2', 2, @() orderfields(S_base, {'c', 'a', 'b'}));
nk_probe('orderfields', 'B', 'string_names_1out', 1, @() orderfields(S_base, ["a", "b", "c"]));
nk_probe('orderfields', 'C', 'perm_vector_nout2', 2, @() orderfields(S_base, [3, 1, 2]));
nk_probe('orderfields', 'D', 'struct_array_2x2', 1, @() orderfields(S_arr, {'val', 'id'}));
nk_probe_err('orderfields', 'E', 'mismatched_template_fields', 1, @() orderfields(S_base, struct('a', 0, 'b', 0, 'x', 0)));
nk_probe_err('orderfields', 'E', 'invalid_perm_vector', 1, @() orderfields(S_base, [1, 1, 2]));

%% structfun
nk_probe('structfun', 'A', 'uniform_default_col', 1, @() structfun(@sum, struct('x', [1, 2, 3], 'y', [10, 20], 'z', -5)));
nk_probe('structfun', 'D', 'uniform_logical_col', 1, @() structfun(@isempty, struct('a', [], 'b', [1, 2], 'c', '')));
nk_probe('structfun', 'B', 'uniform_false_nv_struct_out', 1, @() structfun(@(v) v * 2, struct('u', [1, 2], 'v', [3, 4, 5]), 'UniformOutput', false));
nk_probe('structfun', 'B', 'uniform_false_eq_struct_out', 1, @() structfun(@(v) fliplr(v), struct('p', 'abc', 'q', [10, 20]), UniformOutput=false));
nk_probe('structfun', 'C', 'nout2_max_val_idx', 2, @() structfun(@max, struct('p', [2, 9, 4], 'q', [-5, -1, -8])));
nk_probe('structfun', 'B', 'error_handler_nv', 1, @() structfun(@(v) v(3), struct('ok', [10, 20, 30], 'short', 5), 'ErrorHandler', @(S, varargin) -1));
nk_probe('structfun', 'D', 'zero_field_struct', 1, @() {structfun(@sum, struct()), structfun(@sum, struct(), 'UniformOutput', false)});
nk_probe_err('structfun', 'E', 'non_scalar_struct_err', 1, @() structfun(@numel, S_nested));
nk_probe_err('structfun', 'E', 'non_scalar_out_uniform_err', 1, @() structfun(@(v) [v, v], S_base));

%% str2func
nk_probe('str2func', 'A', 'builtin_handle_obj', 1, @() str2func('hypot'));
nk_probe('str2func', 'A', 'builtin_eval_roundtrip', 1, @() {func2str(str2func('hypot')), feval(str2func('hypot'), 3, 4)});
nk_probe('str2func', 'B', 'anonymous_expr_eval', 1, @() feval(str2func('@(x, y) 2*x + y'), 10, 5));
nk_probe('str2func', 'D', 'string_scalar_input', 1, @() feval(str2func("max"), [3, 9, 2]));
nk_probe_err('str2func', 'E', 'numeric_input_err', 1, @() str2func(123));
nk_probe_err('str2func', 'E', 'empty_char_err', 1, @() str2func(''));

%% func2str
nk_probe('func2str', 'A', 'named_builtin_handle', 1, @() func2str(@plus));
nk_probe('func2str', 'D', 'anonymous_handle', 1, @() func2str(@(x) x.^2 + 1));
nk_probe('func2str', 'A', 'roundtrip_with_str2func', 1, @() func2str(str2func('atan2')));
nk_probe_err('func2str', 'E', 'char_not_handle_err', 1, @() func2str('sin'));
nk_probe_err('func2str', 'E', 'no_args', 1, @() func2str());

%% feval
nk_probe('feval', 'A', 'handle_hypot', 1, @() feval(@hypot, 6, 8));
nk_probe('feval', 'B', 'char_name_sum_dim', 1, @() feval('sum', F.mat, 2));
nk_probe('feval', 'B', 'string_name_min', 1, @() feval("min", F.row));
nk_probe('feval', 'A', 'anon_handle_3args', 1, @() feval(@(a, b, c) a * b - c, 4, 5, 3));
nk_probe('feval', 'C', 'nout2_max_val_idx', 2, @() feval(@max, [4, 9, 2, 7]));
nk_probe('feval', 'C', 'nout3_find_ijv', 3, @() feval('find', [0, 7; -3, 0]));
nk_probe('feval', 'A', 'zero_extra_args_eye', 1, @() feval('eye', 2));
nk_probe_err('feval', 'E', 'nonexistent_fn_name', 1, @() feval('nk_nonexistent_fn_xyz_999', 1));
nk_probe_err('feval', 'E', 'numeric_first_arg', 1, @() feval(123, 1));
