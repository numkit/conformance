% SPDX-License-Identifier: 0BSD
% Clean-room 5-Axis MATLAB R2025b API conformance probes:
% Core 02 — Shape Queries, Reshaping, Permutations, Replication, Concatenation, Flips & Indexing.

F = nk_api_fixtures();

%% ========================================================================
%% size, length, numel, ndims
%% ========================================================================
nk_probe('size', 'A', 'mat_1arg',            1, @() size(F.mat));
nk_probe('size', 'A', 'nd3_1arg',            1, @() size(F.nd3));
nk_probe('size', 'A', 'dim1',                1, @() size(F.mat, 1));
nk_probe('size', 'A', 'dim2',                1, @() size(F.mat, 2));
nk_probe('size', 'A', 'dim_gt_ndims',        1, @() size(F.mat, 5));
nk_probe('size', 'A', 'vecdim_13',           1, @() size(F.nd3, [1, 3]));
nk_probe('size', 'A', 'multidim_args',       1, @() size(F.nd3, 1, 3));
nk_probe('size', 'C', 'out2_mat',            2, @() size(F.mat));
nk_probe('size', 'C', 'out2_nd3_fold',       2, @() size(F.nd3));
nk_probe('size', 'C', 'out3_nd3',            3, @() size(F.nd3));
nk_probe('size', 'C', 'out4_mat_pad',        4, @() size(F.mat));
nk_probe('size', 'D', 'scalar',              1, @() size(F.scal));
nk_probe('size', 'D', 'empty_00',            1, @() size(F.e00));
nk_probe('size', 'D', 'empty_203',           1, @() size(F.e203));
nk_probe('size', 'D', 'sparse_mat',          1, @() size(F.sp));
nk_probe('size', 'D', 'str_arr',             1, @() size(F.str_arr));
nk_probe_err('size', 'E', 'arg0_err',        1, @() size());
nk_probe_err('size', 'E', 'dim0_err',        1, @() size(F.mat, 0));
nk_probe_err('size', 'E', 'dim_neg_err',     1, @() size(F.mat, -1));
nk_probe_err('size', 'E', 'dim_out2_err',    2, @() size(F.mat, 1));

nk_probe('length', 'A', 'row_vec',           1, @() length(F.row));
nk_probe('length', 'A', 'col_vec',           1, @() length(F.col));
nk_probe('length', 'A', 'mat_maxdim',        1, @() length(F.mat));
nk_probe('length', 'A', 'nd3_maxdim',        1, @() length(F.nd3));
nk_probe('length', 'D', 'scalar_1',          1, @() length(F.scal));
nk_probe('length', 'D', 'empty_00',          1, @() length(F.e00));
nk_probe('length', 'D', 'empty_03_zero',     1, @() length(F.e03));
nk_probe('length', 'D', 'empty_203_zero',    1, @() length(F.e203));
nk_probe('length', 'D', 'sparse_mat',        1, @() length(F.sp));
nk_probe('length', 'D', 'char_vec',          1, @() length(F.chr));
nk_probe_err('length', 'E', 'arg0_err',      1, @() length());
nk_probe_err('length', 'E', 'arg2_err',      1, @() length(F.mat, 1));
nk_probe_err('length', 'E', 'too_many_out',  2, @() length(F.row));

nk_probe('numel', 'A', 'mat_12',             1, @() numel(F.mat));
nk_probe('numel', 'A', 'nd3_12',             1, @() numel(F.nd3));
nk_probe('numel', 'D', 'scalar_1',           1, @() numel(F.scal));
nk_probe('numel', 'D', 'empty_03',           1, @() numel(F.e03));
nk_probe('numel', 'D', 'sparse_16',          1, @() numel(F.sp));
nk_probe('numel', 'D', 'str_arr',            1, @() numel(F.str_arr));
nk_probe('numel', 'D', 'cell_arr',           1, @() numel(F.cstr));
nk_probe_err('numel', 'E', 'arg0_err',       1, @() numel());
nk_probe_err('numel', 'E', 'too_many_out',   2, @() numel(F.mat));

nk_probe('ndims', 'A', 'mat_2',              1, @() ndims(F.mat));
nk_probe('ndims', 'A', 'nd3_3',              1, @() ndims(F.nd3));
nk_probe('ndims', 'D', 'scalar_2',           1, @() ndims(F.scal));
nk_probe('ndims', 'D', 'trailing_sng_strip', 1, @() ndims(zeros(2, 1, 3, 1)));
nk_probe('ndims', 'D', 'empty_203',          1, @() ndims(F.e203));
nk_probe('ndims', 'D', 'sparse_2',           1, @() ndims(F.sp));
nk_probe_err('ndims', 'E', 'arg0_err',       1, @() ndims());
nk_probe_err('ndims', 'E', 'arg2_err',       1, @() ndims(F.mat, 1));
nk_probe_err('ndims', 'E', 'too_many_out',   2, @() ndims(F.mat));

%% ========================================================================
%% Shape Predicates (isempty, isscalar, isvector, isrow, iscolumn, ismatrix)
%% ========================================================================
nk_probe('isempty', 'A', 'mat_false',        1, @() isempty(F.mat));
nk_probe('isempty', 'D', 'e00_true',         1, @() isempty(F.e00));
nk_probe('isempty', 'D', 'e03_true',         1, @() isempty(F.e03));
nk_probe('isempty', 'D', 'e203_true',        1, @() isempty(F.e203));
nk_probe('isempty', 'D', 'sparse_empty',     1, @() isempty(sparse([], [], [], 0, 3)));
nk_probe('isempty', 'D', 'str_empty_quote',  1, @() isempty(""));
nk_probe_err('isempty', 'E', 'arg0_err',     1, @() isempty());
nk_probe_err('isempty', 'E', 'too_many_out', 2, @() isempty(F.e00));

nk_probe('isscalar', 'A', 'scal_true',       1, @() isscalar(F.scal));
nk_probe('isscalar', 'A', 'row_false',       1, @() isscalar(F.row));
nk_probe('isscalar', 'D', 'e00_false',       1, @() isscalar(F.e00));
nk_probe('isscalar', 'D', 'str_scalar_true', 1, @() isscalar("hello"));
nk_probe('isscalar', 'D', 'chr_vec_false',   1, @() isscalar('hello'));
nk_probe_err('isscalar', 'E', 'arg0_err',    1, @() isscalar());
nk_probe_err('isscalar', 'E', 'too_many_out', 2, @() isscalar(1));

nk_probe('isvector', 'A', 'row_true',        1, @() isvector(F.row));
nk_probe('isvector', 'A', 'col_true',        1, @() isvector(F.col));
nk_probe('isvector', 'A', 'mat_false',       1, @() isvector(F.mat));
nk_probe('isvector', 'D', 'scal_true',       1, @() isvector(F.scal));
nk_probe('isvector', 'D', 'e10_true',        1, @() isvector(zeros(1, 0)));
nk_probe('isvector', 'D', 'e01_true',        1, @() isvector(zeros(0, 1)));
nk_probe('isvector', 'D', 'e00_false',       1, @() isvector(F.e00));
nk_probe('isvector', 'D', 'nd_115_false',    1, @() isvector(ones(1, 1, 5)));
nk_probe_err('isvector', 'E', 'arg0_err',    1, @() isvector());
nk_probe_err('isvector', 'E', 'too_many_out', 2, @() isvector(F.row));

nk_probe('isrow', 'A', 'row_true',           1, @() isrow(F.row));
nk_probe('isrow', 'A', 'col_false',          1, @() isrow(F.col));
nk_probe('isrow', 'D', 'scal_true',          1, @() isrow(F.scal));
nk_probe('isrow', 'D', 'e10_true',           1, @() isrow(zeros(1, 0)));
nk_probe('isrow', 'D', 'e00_false',          1, @() isrow(F.e00));
nk_probe_err('isrow', 'E', 'arg0_err',       1, @() isrow());
nk_probe_err('isrow', 'E', 'too_many_out',   2, @() isrow(F.row));

nk_probe('iscolumn', 'A', 'col_true',        1, @() iscolumn(F.col));
nk_probe('iscolumn', 'A', 'row_false',       1, @() iscolumn(F.row));
nk_probe('iscolumn', 'D', 'scal_true',       1, @() iscolumn(F.scal));
nk_probe('iscolumn', 'D', 'e01_true',        1, @() iscolumn(zeros(0, 1)));
nk_probe('iscolumn', 'D', 'e00_false',       1, @() iscolumn(F.e00));
nk_probe_err('iscolumn', 'E', 'arg0_err',    1, @() iscolumn());
nk_probe_err('iscolumn', 'E', 'too_many_out', 2, @() iscolumn(F.col));

nk_probe('ismatrix', 'A', 'mat_true',        1, @() ismatrix(F.mat));
nk_probe('ismatrix', 'A', 'nd3_false',       1, @() ismatrix(F.nd3));
nk_probe('ismatrix', 'D', 'row_true',        1, @() ismatrix(F.row));
nk_probe('ismatrix', 'D', 'e00_true',        1, @() ismatrix(F.e00));
nk_probe('ismatrix', 'D', 'e203_false',      1, @() ismatrix(F.e203));
nk_probe_err('ismatrix', 'E', 'arg0_err',    1, @() ismatrix());
nk_probe_err('ismatrix', 'E', 'too_many_out', 2, @() ismatrix(F.mat));

%% ========================================================================
%% reshape, squeeze, shiftdim, permute, ipermute
%% ========================================================================
nk_probe('reshape', 'A', 'args_m_n',         1, @() reshape(F.mat, 4, 3));
nk_probe('reshape', 'A', 'szvec_2d',         1, @() reshape(F.mat, [2, 6]));
nk_probe('reshape', 'A', 'args_3d',          1, @() reshape(F.mat, 2, 2, 3));
nk_probe('reshape', 'A', 'auto_leading',     1, @() reshape(F.mat, [], 3));
nk_probe('reshape', 'A', 'auto_trailing',    1, @() reshape(F.mat, 2, []));
nk_probe('reshape', 'A', 'auto_middle_3d',   1, @() reshape(F.nd3, 2, [], 2));
nk_probe('reshape', 'D', 'empty_03_to_05',   1, @() reshape(F.e03, 0, 5));
nk_probe('reshape', 'D', 'single_mat',       1, @() reshape(F.sng, 4, 3));
nk_probe('reshape', 'D', 'cplx_mat',         1, @() reshape(F.cplx, 1, 9));
nk_probe('reshape', 'D', 'sparse_2d',        1, @() reshape(F.sp, 2, 8));
nk_probe('reshape', 'D', 'int32_mat',        1, @() reshape(F.i32, 4, 2));
nk_probe_err('reshape', 'E', 'numel_err',    1, @() reshape(F.mat, 5, 5));
nk_probe_err('reshape', 'E', 'two_empty_err', 1, @() reshape(F.mat, [], [], 2));
nk_probe_err('reshape', 'E', 'neg_dim_err',  1, @() reshape(F.mat, -2, 6));
nk_probe_err('reshape', 'E', 'too_many_out', 2, @() reshape(F.mat, 4, 3));

nk_probe('squeeze', 'A', 'nd_115_to_col',    1, @() squeeze(reshape(1:5, 1, 1, 5)));
nk_probe('squeeze', 'A', 'nd_213_to_23',     1, @() squeeze(reshape(1:6, 2, 1, 3)));
nk_probe('squeeze', 'D', 'row_stays_row',    1, @() squeeze(F.row));
nk_probe('squeeze', 'D', 'col_stays_col',    1, @() squeeze(F.col));
nk_probe('squeeze', 'D', 'empty_103',        1, @() squeeze(zeros(1, 0, 3)));
nk_probe('squeeze', 'D', 'cplx_131',         1, @() squeeze(reshape(F.cplx(1, :), 1, 3, 1)));
nk_probe_err('squeeze', 'E', 'arg0_err',     1, @() squeeze());
nk_probe_err('squeeze', 'E', 'arg2_err',     1, @() squeeze(F.nd3, 1));
nk_probe_err('squeeze', 'E', 'too_many_out', 2, @() squeeze(F.nd3));

nk_probe('shiftdim', 'A', 'arg1_114',        1, @() shiftdim(reshape(1:4, 1, 1, 4)));
nk_probe('shiftdim', 'A', 'arg1_row_to_col', 1, @() shiftdim(F.row));
nk_probe('shiftdim', 'A', 'arg2_pos1',       1, @() shiftdim(F.nd3, 1));
nk_probe('shiftdim', 'A', 'arg2_neg2_pad',   1, @() shiftdim(F.mat, -2));
nk_probe('shiftdim', 'C', 'out2_lead2',      2, @() shiftdim(reshape(1:4, 1, 1, 4)));
nk_probe('shiftdim', 'C', 'out2_mat0',       2, @() shiftdim(F.mat));
nk_probe('shiftdim', 'C', 'out2_neg1',       2, @() shiftdim(F.nd3, -1));
nk_probe_err('shiftdim', 'E', 'arg0_err',    1, @() shiftdim());
nk_probe_err('shiftdim', 'E', 'too_many_out', 3, @() shiftdim(F.mat));

nk_probe('permute', 'A', 'mat_21',           1, @() permute(F.mat, [2, 1]));
nk_probe('permute', 'A', 'nd3_312',          1, @() permute(F.nd3, [3, 1, 2]));
nk_probe('permute', 'A', 'mat_321_ext',      1, @() permute(F.mat, [3, 2, 1]));
nk_probe('permute', 'D', 'single_21',        1, @() permute(F.sng, [2, 1]));
nk_probe('permute', 'D', 'cplx_21',          1, @() permute(F.cplx, [2, 1]));
nk_probe('permute', 'D', 'empty_203',        1, @() permute(F.e203, [3, 2, 1]));
nk_probe_err('permute', 'E', 'short_order',  1, @() permute(F.nd3, [1, 2]));
nk_probe_err('permute', 'E', 'dup_dim_err',  1, @() permute(F.mat, [1, 1]));
nk_probe_err('permute', 'E', 'too_many_out', 2, @() permute(F.mat, [2, 1]));

nk_probe('ipermute', 'A', 'nd3_roundtrip',   1, @() ipermute(permute(F.nd3, [3, 1, 2]), [3, 1, 2]));
nk_probe('ipermute', 'A', 'nd3_231',         1, @() ipermute(F.nd3, [2, 3, 1]));
nk_probe('ipermute', 'D', 'cplx_21',         1, @() ipermute(F.cplx, [2, 1]));
nk_probe_err('ipermute', 'E', 'short_order', 1, @() ipermute(F.nd3, [1, 2]));
nk_probe_err('ipermute', 'E', 'dup_dim_err', 1, @() ipermute(F.mat, [2, 2]));
nk_probe_err('ipermute', 'E', 'too_many_out', 2, @() ipermute(F.mat, [2, 1]));

%% ========================================================================
%% transpose, ctranspose, pagetranspose, pagectranspose
%% ========================================================================
nk_probe('transpose', 'A', 'mat_2d',         1, @() transpose(F.mat));
nk_probe('transpose', 'D', 'row_to_col',     1, @() transpose(F.row));
nk_probe('transpose', 'D', 'cplx_noconj',    1, @() transpose(F.cplx));
nk_probe('transpose', 'D', 'sparse_mat',     1, @() transpose(F.sp));
nk_probe('transpose', 'D', 'str_arr',        1, @() transpose(F.str_arr));
nk_probe_err('transpose', 'E', 'nd3_err',    1, @() transpose(F.nd3));
nk_probe_err('transpose', 'E', 'too_many_out', 2, @() transpose(F.mat));

nk_probe('ctranspose', 'A', 'mat_2d',        1, @() ctranspose(F.mat));
nk_probe('ctranspose', 'D', 'cplx_conj',     1, @() ctranspose(F.cplx));
nk_probe('ctranspose', 'D', 'cplx_row_conj', 1, @() ctranspose(F.cplx_row));
nk_probe('ctranspose', 'D', 'sparse_mat',    1, @() ctranspose(F.sp));
nk_probe('ctranspose', 'D', 'logical_mat',   1, @() ctranspose(F.log_mat));
nk_probe_err('ctranspose', 'E', 'nd3_err',   1, @() ctranspose(F.nd3));
nk_probe_err('ctranspose', 'E', 'too_many_out', 2, @() ctranspose(F.mat));

nk_probe('pagetranspose', 'A', 'nd3',        1, @() pagetranspose(F.nd3));
nk_probe('pagetranspose', 'A', 'mat_2d',     1, @() pagetranspose(F.mat));
nk_probe('pagetranspose', 'D', 'cplx_3d_noconj', 1, @() pagetranspose(reshape(F.cplx(:, 1:2), 3, 1, 2)));
nk_probe('pagetranspose', 'D', 'single_2d',  1, @() pagetranspose(F.sng));
nk_probe_err('pagetranspose', 'E', 'arg0_err', 1, @() pagetranspose());
nk_probe_err('pagetranspose', 'E', 'too_many_out', 2, @() pagetranspose(F.nd3));

nk_probe('pagectranspose', 'A', 'nd3',       1, @() pagectranspose(F.nd3));
nk_probe('pagectranspose', 'D', 'cplx_3d_conj', 1, @() pagectranspose(reshape(F.cplx(:, 1:2), 3, 1, 2)));
nk_probe('pagectranspose', 'D', 'single_2d', 1, @() pagectranspose(F.sng));
nk_probe_err('pagectranspose', 'E', 'arg0_err', 1, @() pagectranspose());
nk_probe_err('pagectranspose', 'E', 'too_many_out', 2, @() pagectranspose(F.nd3));

%% ========================================================================
%% repmat & repelem
%% ========================================================================
nk_probe('repmat', 'A', 'arg2_sq',           1, @() repmat([1, 2; 3, 4], 2));
nk_probe('repmat', 'A', 'arg3_m_n',          1, @() repmat([1, 2], 3, 2));
nk_probe('repmat', 'A', 'szvec_3d',          1, @() repmat(int16(7), [2, 2, 2]));
nk_probe('repmat', 'D', 'zero_rep_empty',    1, @() repmat([1, 2], 0, 2));
nk_probe('repmat', 'D', 'single_mat',        1, @() repmat(F.sng(1:2, 1:2), 1, 2));
nk_probe('repmat', 'D', 'cplx_row',          1, @() repmat(F.cplx_row(1:2), 2, 2));
nk_probe('repmat', 'D', 'sparse_2d',         1, @() repmat(sparse([1, 0; 0, 2]), 2, 2));
nk_probe('repmat', 'D', 'str_arr',           1, @() repmat(["a", "b"], 2, 1));
nk_probe_err('repmat', 'E', 'arg1_err',      1, @() repmat([1, 2]));
nk_probe_err('repmat', 'E', 'nan_rep_err',   1, @() repmat(1, NaN, 2));
nk_probe_err('repmat', 'E', 'too_many_out',  2, @() repmat(1, 2, 2));

nk_probe('repelem', 'A', 'row_uniform',      1, @() repelem([10, 20, 30], 2));
nk_probe('repelem', 'A', 'col_uniform',      1, @() repelem([10; 20; 30], 2));
nk_probe('repelem', 'A', 'vec_var_runs',     1, @() repelem([10, 20, 30], [1, 0, 2]));
nk_probe('repelem', 'A', 'mat_rc_uniform',   1, @() repelem([1, 2; 3, 4], 2, 2));
nk_probe('repelem', 'A', 'mat_rc_var',       1, @() repelem([1, 2; 3, 4], [1, 2], [2, 1]));
nk_probe('repelem', 'D', 'single_vec',       1, @() repelem(single([1, 2]), 2));
nk_probe('repelem', 'D', 'cplx_vec',         1, @() repelem([1 + 1i, 2 - 1i], [2, 1]));
nk_probe('repelem', 'D', 'sparse_2d',        1, @() repelem(sparse([1, 0; 0, 2]), 2, 2));
nk_probe_err('repelem', 'E', 'mat_1rep_err', 1, @() repelem([1, 2; 3, 4], 2));
nk_probe_err('repelem', 'E', 'len_mismatch', 1, @() repelem([1, 2, 3], [1, 2]));
nk_probe_err('repelem', 'E', 'too_many_out', 2, @() repelem([1, 2], 2));

%% ========================================================================
%% cat, horzcat, vertcat
%% ========================================================================
nk_probe('cat', 'A', 'dim1_2d',              1, @() cat(1, [1, 2], [3, 4]));
nk_probe('cat', 'A', 'dim2_2d',              1, @() cat(2, [1; 2], [3; 4], [5; 6]));
nk_probe('cat', 'A', 'dim3_pages',           1, @() cat(3, [1, 2; 3, 4], [5, 6; 7, 8]));
nk_probe('cat', 'D', 'with_empty_03',        1, @() cat(1, F.e03, [1, 2, 3]));
nk_probe('cat', 'D', 'single_double',        1, @() cat(2, single([1; 2]), [3; 4]));
nk_probe('cat', 'D', 'sparse_dim2',          1, @() cat(2, F.sp(:, 1:2), F.sp(:, 3:4)));
nk_probe_err('cat', 'E', 'dim0_err',         1, @() cat(0, [1], [2]));
nk_probe_err('cat', 'E', 'dim_mismatch',     1, @() cat(1, [1, 2], [1, 2, 3]));
nk_probe_err('cat', 'E', 'too_many_out',     2, @() cat(1, 1, 2));

nk_probe('horzcat', 'A', 'arg0_empty',       1, @() horzcat());
nk_probe('horzcat', 'A', 'arg3_mats',        1, @() horzcat([1; 2], [3, 4; 5, 6], [7; 8]));
nk_probe('horzcat', 'D', 'empty_30_id',      1, @() horzcat(F.e30, [1; 2; 3]));
nk_probe('horzcat', 'D', 'chars',            1, @() horzcat('Num', 'Kit'));
nk_probe('horzcat', 'D', 'strings',          1, @() horzcat(["a", "b"], "c"));
nk_probe_err('horzcat', 'E', 'row_mismatch', 1, @() horzcat([1; 2], [1; 2; 3]));
nk_probe_err('horzcat', 'E', 'too_many_out', 2, @() horzcat(1, 2));

nk_probe('vertcat', 'A', 'arg0_empty',       1, @() vertcat());
nk_probe('vertcat', 'A', 'arg2_mats',        1, @() vertcat([1, 2], [3, 4; 5, 6]));
nk_probe('vertcat', 'D', 'empty_03_id',      1, @() vertcat(F.e03, [1, 2, 3]));
nk_probe('vertcat', 'D', 'int16_rows',       1, @() vertcat(F.i16(1, :), F.i16(2, :)));
nk_probe_err('vertcat', 'E', 'col_mismatch', 1, @() vertcat([1, 2], [1, 2, 3]));
nk_probe_err('vertcat', 'E', 'too_many_out', 2, @() vertcat(1, 2));

%% ========================================================================
%% flip, fliplr, flipud, rot90, circshift
%% ========================================================================
nk_probe('flip', 'A', 'row_default_dim',     1, @() flip(F.row));
nk_probe('flip', 'A', 'col_default_dim',     1, @() flip(F.col));
nk_probe('flip', 'A', 'mat_default_dim1',    1, @() flip(F.mat));
nk_probe('flip', 'A', 'mat_dim2',            1, @() flip(F.mat, 2));
nk_probe('flip', 'A', 'nd3_dim3',            1, @() flip(F.nd3, 3));
nk_probe('flip', 'A', 'dim_gt_ndims_noop',   1, @() flip(F.mat, 5));
nk_probe('flip', 'D', 'cplx_mat',            1, @() flip(F.cplx, 2));
nk_probe('flip', 'D', 'char_vec',            1, @() flip('abcde'));
nk_probe_err('flip', 'E', 'dim0_err',        1, @() flip(F.mat, 0));
nk_probe_err('flip', 'E', 'too_many_out',    2, @() flip(F.mat));

nk_probe('fliplr', 'A', 'row_vec',           1, @() fliplr(F.row));
nk_probe('fliplr', 'A', 'mat_2d',            1, @() fliplr(F.mat));
nk_probe('fliplr', 'D', 'col_noop',          1, @() fliplr(F.col));
nk_probe('fliplr', 'D', 'sparse_mat',        1, @() fliplr(F.sp));
nk_probe('fliplr', 'D', 'cplx_mat',          1, @() fliplr(F.cplx));
nk_probe_err('fliplr', 'E', 'arg2_err',      1, @() fliplr(F.mat, 2));
nk_probe_err('fliplr', 'E', 'too_many_out',  2, @() fliplr(F.mat));

nk_probe('flipud', 'A', 'col_vec',           1, @() flipud(F.col));
nk_probe('flipud', 'A', 'mat_2d',            1, @() flipud(F.mat));
nk_probe('flipud', 'D', 'row_noop',          1, @() flipud(F.row));
nk_probe('flipud', 'D', 'sparse_mat',        1, @() flipud(F.sp));
nk_probe('flipud', 'D', 'cplx_mat',          1, @() flipud(F.cplx));
nk_probe_err('flipud', 'E', 'arg2_err',      1, @() flipud(F.mat, 1));
nk_probe_err('flipud', 'E', 'too_many_out',  2, @() flipud(F.mat));

nk_probe('rot90', 'A', 'k1_default',         1, @() rot90(F.mat));
nk_probe('rot90', 'A', 'k2_180',             1, @() rot90(F.mat, 2));
nk_probe('rot90', 'A', 'k3_270',             1, @() rot90(F.mat, 3));
nk_probe('rot90', 'A', 'k_neg1_cw',          1, @() rot90(F.mat, -1));
nk_probe('rot90', 'A', 'nd3_pages',          1, @() rot90(F.nd3, 1));
nk_probe('rot90', 'D', 'cplx_noconj',        1, @() rot90(F.cplx, 1));
nk_probe('rot90', 'D', 'single_mat',         1, @() rot90(F.sng, 2));
nk_probe_err('rot90', 'E', 'nonint_k_err',   1, @() rot90(F.mat, 1.5));
nk_probe_err('rot90', 'E', 'vec_k_err',      1, @() rot90(F.mat, [1, 2]));
nk_probe_err('rot90', 'E', 'too_many_out',   2, @() rot90(F.mat));

nk_probe('circshift', 'A', 'row_scalar_k',   1, @() circshift(F.row, 2));
nk_probe('circshift', 'A', 'col_neg_k',      1, @() circshift(F.col, -1));
nk_probe('circshift', 'A', 'mat_vec_rc',     1, @() circshift(F.mat, [1, -1]));
nk_probe('circshift', 'A', 'mat_k_dim2',     1, @() circshift(F.mat, -1, 2));
nk_probe('circshift', 'A', 'nd3_vec',        1, @() circshift(F.nd3, [1, 0, 1]));
nk_probe('circshift', 'D', 'cplx_mat',       1, @() circshift(F.cplx, [1, 1]));
nk_probe('circshift', 'D', 'empty_03',       1, @() circshift(F.e03, 2));
nk_probe_err('circshift', 'E', 'arg1_err',   1, @() circshift(F.mat));
nk_probe_err('circshift', 'E', 'dim0_err',   1, @() circshift(F.mat, 1, 0));
nk_probe_err('circshift', 'E', 'vec_k_with_dim_err', 1, @() circshift(F.mat, [1, 2], 1));
nk_probe_err('circshift', 'E', 'too_many_out', 2, @() circshift(F.mat, 1));

%% ========================================================================
%% sub2ind & ind2sub
%% ========================================================================
nk_probe('sub2ind', 'A', '2d_scalar',        1, @() sub2ind([3, 4], 2, 3));
nk_probe('sub2ind', 'A', '2d_vec',           1, @() sub2ind([3, 4], [1, 3, 2], [1, 2, 4]));
nk_probe('sub2ind', 'A', '3d_scalar',        1, @() sub2ind([2, 3, 2], 2, 3, 2));
nk_probe('sub2ind', 'A', '3d_vec',           1, @() sub2ind([2, 3, 2], [1, 2], [2, 3], [1, 2]));
nk_probe_err('sub2ind', 'E', 'oob_high_err', 1, @() sub2ind([3, 4], 4, 1));
nk_probe_err('sub2ind', 'E', 'oob_zero_err', 1, @() sub2ind([3, 4], 0, 1));
nk_probe_err('sub2ind', 'E', 'sz_mismatch',  1, @() sub2ind([3, 4], [1, 2], [1, 2, 3]));
nk_probe_err('sub2ind', 'E', 'too_many_out', 2, @() sub2ind([3, 4], 1, 1));

nk_probe('ind2sub', 'A', 'out1_linear',      1, @() ind2sub([3, 4], 8));
nk_probe('ind2sub', 'C', '2d_out2_scalar',   2, @() ind2sub([3, 4], 8));
nk_probe('ind2sub', 'C', '2d_out2_vec',      2, @() ind2sub([3, 4], [1, 6, 12]));
nk_probe('ind2sub', 'C', '3d_out3_vec',      3, @() ind2sub([2, 3, 2], [1, 6, 7, 12]));
nk_probe('ind2sub', 'C', '3d_out2_fold',     2, @() ind2sub([2, 3, 2], 9));
nk_probe('ind2sub', 'C', '2d_out4_pad',      4, @() ind2sub([3, 4], 8));
nk_probe_err('ind2sub', 'E', 'arg0_err',     1, @() ind2sub());
nk_probe_err('ind2sub', 'E', 'arg1_err',     1, @() ind2sub([3, 4]));
nk_probe_err('ind2sub', 'E', 'arg3_err',     2, @() ind2sub([3, 4], 1, 2));
