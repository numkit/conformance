% SPDX-License-Identifier: 0BSD
% Clean-room 5-Axis MATLAB R2025b API conformance probes:
% Core 01 — Elementary Matrix Constructors, Grids, Diagonals, Test Matrices & Seeded RNG.

F = nk_api_fixtures();
pick2  = @(a, b) b;
csz    = @(x) {class(x), size(x)};
csz_in = @(x, lo, hi) {class(x), size(x), all(x(:) >= lo & x(:) <= hi)};
csz_fn = @(x) {class(x), size(x), all(isfinite(x(:)))};

%% ========================================================================
%% zeros
%% ========================================================================
nk_probe('zeros', 'A', 'arg0_scalar',   1, @() zeros());
nk_probe('zeros', 'A', 'arg1_sq3',      1, @() zeros(3));
nk_probe('zeros', 'A', 'arg2_rect',     1, @() zeros(2, 4));
nk_probe('zeros', 'A', 'szvec_2d',      1, @() zeros([3, 2]));
nk_probe('zeros', 'A', 'nd3',           1, @() zeros(2, 3, 2));
nk_probe('zeros', 'A', 'neg_clamped',   1, @() zeros(-2, 3));
nk_probe('zeros', 'B', 'cls_single',    1, @() zeros(2, 3, 'single'));
nk_probe('zeros', 'B', 'str_int32',     1, @() zeros(2, 3, "int32"));
nk_probe('zeros', 'B', 'cls_uint8',     1, @() zeros(2, 2, 'uint8'));
nk_probe('zeros', 'B', 'cls_logical',   1, @() zeros(2, 3, 'logical'));
nk_probe('zeros', 'B', 'like_sng',      1, @() zeros(2, 3, 'like', F.sng));
nk_probe('zeros', 'B', 'like_cplx',     1, @() zeros(2, 2, 'like', F.cplx));
nk_probe('zeros', 'B', 'like_sp',       1, @() zeros(3, 3, 'like', F.sp));
nk_probe('zeros', 'B', 'like_str_i16',  1, @() zeros(2, 2, "like", F.i16));
nk_probe('zeros', 'D', 'empty_203',     1, @() zeros([2, 0, 3]));
nk_probe_err('zeros', 'E', 'nan_sz',    1, @() zeros(NaN));
nk_probe_err('zeros', 'E', 'bad_cls',   1, @() zeros(2, '__bad__'));
nk_probe_err('zeros', 'E', 'too_many_out', 2, @() zeros(2));

%% ========================================================================
%% ones
%% ========================================================================
nk_probe('ones', 'A', 'arg0_scalar',    1, @() ones());
nk_probe('ones', 'A', 'arg1_sq3',       1, @() ones(3));
nk_probe('ones', 'A', 'arg2_rect',      1, @() ones(2, 3));
nk_probe('ones', 'A', 'szvec_2d',       1, @() ones([2, 4]));
nk_probe('ones', 'A', 'nd3',            1, @() ones(2, 2, 3));
nk_probe('ones', 'A', 'neg_clamped',    1, @() ones(-1, 3));
nk_probe('ones', 'B', 'cls_single',     1, @() ones(2, 3, 'single'));
nk_probe('ones', 'B', 'str_int16',      1, @() ones(2, 2, "int16"));
nk_probe('ones', 'B', 'cls_logical',    1, @() ones(2, 2, 'logical'));
nk_probe('ones', 'B', 'like_sng',       1, @() ones(2, 3, 'like', F.sng));
nk_probe('ones', 'B', 'like_cplx',      1, @() ones(2, 2, 'like', F.cplx));
nk_probe('ones', 'B', 'like_i32',       1, @() ones(2, 2, 'like', F.i32));
nk_probe('ones', 'D', 'empty_03',       1, @() ones(0, 3));
nk_probe_err('ones', 'E', 'inf_sz',     1, @() ones(Inf));
nk_probe_err('ones', 'E', 'bad_cls',    1, @() ones(2, 2, '__bad__'));
nk_probe_err('ones', 'E', 'too_many_out', 2, @() ones(2));

%% ========================================================================
%% true & false
%% ========================================================================
nk_probe('true', 'A', 'arg0_scalar',    1, @() true());
nk_probe('true', 'A', 'arg1_sq3',       1, @() true(3));
nk_probe('true', 'A', 'arg2_rect',      1, @() true(2, 3));
nk_probe('true', 'A', 'szvec_3d',       1, @() true([2, 2, 2]));
nk_probe('true', 'B', 'like_log',       1, @() true(2, 3, 'like', F.log_mat));
nk_probe('true', 'B', 'like_sp_log',    1, @() true(2, 2, 'like', sparse(F.log_mat)));
nk_probe('true', 'D', 'empty_03',       1, @() true(0, 3));
nk_probe_err('true', 'E', 'nan_sz',     1, @() true(NaN));
nk_probe_err('true', 'E', 'like_nonlog', 1, @() true(2, 2, 'like', F.sng));
nk_probe_err('true', 'E', 'too_many_out', 2, @() true(2));

nk_probe('false', 'A', 'arg0_scalar',   1, @() false());
nk_probe('false', 'A', 'arg1_sq3',      1, @() false(3));
nk_probe('false', 'A', 'arg2_rect',     1, @() false(2, 3));
nk_probe('false', 'A', 'szvec_3d',      1, @() false([2, 3, 2]));
nk_probe('false', 'B', 'like_log',      1, @() false(2, 3, 'like', F.log_mat));
nk_probe('false', 'B', 'like_sp_log',   1, @() false(3, 3, 'like', sparse(F.log_mat)));
nk_probe('false', 'D', 'neg_clamped',   1, @() false(-2, 3));
nk_probe_err('false', 'E', 'nan_sz',    1, @() false(NaN));
nk_probe_err('false', 'E', 'like_nonlog', 1, @() false(2, 2, 'like', F.i32));
nk_probe_err('false', 'E', 'too_many_out', 2, @() false(2));

%% ========================================================================
%% eye
%% ========================================================================
nk_probe('eye', 'A', 'arg0_scalar',     1, @() eye());
nk_probe('eye', 'A', 'arg1_sq4',        1, @() eye(4));
nk_probe('eye', 'A', 'arg2_wide',       1, @() eye(2, 4));
nk_probe('eye', 'A', 'arg2_tall',       1, @() eye(4, 2));
nk_probe('eye', 'A', 'szvec_2d',        1, @() eye([3, 4]));
nk_probe('eye', 'B', 'cls_single',      1, @() eye(3, 'single'));
nk_probe('eye', 'B', 'str_int32',       1, @() eye(2, 3, "int32"));
nk_probe('eye', 'B', 'cls_uint8',       1, @() eye(3, 'uint8'));
nk_probe('eye', 'B', 'cls_logical',     1, @() eye(3, 'logical'));
nk_probe('eye', 'B', 'like_sng',        1, @() eye(3, 'like', F.sng));
nk_probe('eye', 'B', 'like_cplx',       1, @() eye(2, 3, 'like', F.cplx));
nk_probe('eye', 'B', 'like_sp',         1, @() eye(3, 4, 'like', F.sp));
nk_probe('eye', 'D', 'empty_03',        1, @() eye(0, 3));
nk_probe('eye', 'D', 'neg_clamped',     1, @() eye(-2, 3));
nk_probe_err('eye', 'E', 'nd3_illegal', 1, @() eye(2, 2, 2));
nk_probe_err('eye', 'E', 'bad_cls',     1, @() eye(3, '__bad__'));
nk_probe_err('eye', 'E', 'too_many_out', 2, @() eye(3));

%% ========================================================================
%% nan / NaN & inf / Inf
%% ========================================================================
nk_probe('nan', 'A', 'arg0_scalar',     1, @() nan());
nk_probe('nan', 'A', 'arg1_sq2',        1, @() nan(2));
nk_probe('nan', 'A', 'arg2_rect',       1, @() nan(2, 3));
nk_probe('nan', 'A', 'szvec_3d',        1, @() nan([2, 2, 2]));
nk_probe('nan', 'B', 'cls_single',      1, @() nan(2, 3, 'single'));
nk_probe('nan', 'B', 'str_double',      1, @() nan(2, 2, "double"));
nk_probe('nan', 'B', 'like_sng',        1, @() nan(2, 2, 'like', F.sng));
nk_probe('nan', 'B', 'like_cplx',       1, @() nan(2, 2, 'like', F.cplx));
nk_probe('nan', 'D', 'empty_03',        1, @() nan(0, 3));
nk_probe_err('nan', 'E', 'int_cls_err', 1, @() nan(2, 'int32'));
nk_probe_err('nan', 'E', 'nan_sz',      1, @() nan(NaN));
nk_probe_err('nan', 'E', 'too_many_out', 2, @() nan(2));

nk_probe('NaN', 'A', 'arg2_rect',       1, @() NaN(2, 3));
nk_probe('NaN', 'B', 'cls_single',      1, @() NaN(2, 2, 'single'));

nk_probe('inf', 'A', 'arg0_scalar',     1, @() inf());
nk_probe('inf', 'A', 'arg1_sq2',        1, @() inf(2));
nk_probe('inf', 'A', 'arg2_rect',       1, @() inf(2, 3));
nk_probe('inf', 'A', 'szvec_3d',        1, @() inf([2, 2, 2]));
nk_probe('inf', 'B', 'cls_single',      1, @() inf(2, 3, 'single'));
nk_probe('inf', 'B', 'str_double',      1, @() inf(2, 2, "double"));
nk_probe('inf', 'B', 'like_sng',        1, @() inf(2, 2, 'like', F.sng));
nk_probe('inf', 'B', 'like_cplx',       1, @() inf(2, 2, 'like', F.cplx));
nk_probe('inf', 'D', 'neg_inf_expr',    1, @() -inf(2, 2));
nk_probe_err('inf', 'E', 'int_cls_err', 1, @() inf(2, 'int32'));
nk_probe_err('inf', 'E', 'nan_sz',      1, @() inf(NaN));
nk_probe_err('inf', 'E', 'too_many_out', 2, @() inf(2));

nk_probe('Inf', 'A', 'arg2_rect',       1, @() Inf(2, 3));
nk_probe('Inf', 'B', 'cls_single',      1, @() Inf(2, 2, 'single'));

%% ========================================================================
%% linspace & logspace
%% ========================================================================
nk_probe('linspace', 'A', 'arg2_default100', 1, @() linspace(0, 99));
nk_probe('linspace', 'A', 'arg3_5pts',       1, @() linspace(-2, 6, 5));
nk_probe('linspace', 'A', 'n_eq_1_endpt',    1, @() linspace(2, 10, 1));
nk_probe('linspace', 'A', 'n_eq_0_empty',    1, @() linspace(2, 10, 0));
nk_probe('linspace', 'A', 'n_neg_empty',     1, @() linspace(2, 10, -3));
nk_probe('linspace', 'D', 'cplx_endpts',     1, @() linspace(1 + 2i, 5 - 2i, 5));
nk_probe('linspace', 'D', 'single_endpts',   1, @() linspace(single(1), single(3), 5));
nk_probe('linspace', 'D', 'desc_endpts',     1, @() linspace(5, -3, 5));
nk_probe_err('linspace', 'E', 'arg1_err',    1, @() linspace(1));
nk_probe_err('linspace', 'E', 'arg4_err',    1, @() linspace(1, 2, 3, 4));
nk_probe_err('linspace', 'E', 'too_many_out', 2, @() linspace(0, 1, 5));

nk_probe('logspace', 'A', 'arg2_default50',  1, @() logspace(0, 2));
nk_probe('logspace', 'A', 'arg3_4pts',       1, @() logspace(0, 3, 4));
nk_probe('logspace', 'A', 'pi_endpt_trap',   1, @() logspace(1, pi, 4));
nk_probe('logspace', 'A', 'n_eq_1_endpt',    1, @() logspace(1, 3, 1));
nk_probe('logspace', 'A', 'n_eq_0_empty',    1, @() logspace(1, 3, 0));
nk_probe('logspace', 'D', 'cplx_endpt',      1, @() logspace(0, 1i, 4));
nk_probe('logspace', 'D', 'single_endpts',   1, @() logspace(single(0), single(2), 3));
nk_probe('logspace', 'D', 'single_pi_trap',  1, @() logspace(single(0), single(pi), 4), 1e-6);
nk_probe_err('logspace', 'E', 'arg1_err',    1, @() logspace(1));
nk_probe_err('logspace', 'E', 'arg4_err',    1, @() logspace(0, 2, 4, 5));
nk_probe_err('logspace', 'E', 'too_many_out', 2, @() logspace(0, 2, 3));

%% ========================================================================
%% meshgrid & ndgrid
%% ========================================================================
nk_probe('meshgrid', 'A', 'in1_out1',        1, @() meshgrid([1, 2, 3]));
nk_probe('meshgrid', 'A', 'in2_out1',        1, @() meshgrid([1, 2, 3], [10, 20]));
nk_probe('meshgrid', 'C', 'in1_out2',        2, @() meshgrid([1, 2, 3]));
nk_probe('meshgrid', 'C', 'in2_out2',        2, @() meshgrid([1, 2, 3], [10, 20]));
nk_probe('meshgrid', 'C', 'in1_out3',        3, @() meshgrid([1, 2]));
nk_probe('meshgrid', 'C', 'in3_out3',        3, @() meshgrid([1, 2], [3, 4, 5], [10, 20]));
nk_probe('meshgrid', 'D', 'empty_in2',       2, @() meshgrid([], [1, 2]));
nk_probe('meshgrid', 'D', 'single_in2',      2, @() meshgrid(single([1, 2]), single([3, 4, 5])));
nk_probe('meshgrid', 'D', 'int32_in2',       2, @() meshgrid(int32([1, 2]), int32([10, 20])));
nk_probe('meshgrid', 'D', 'cplx_in2',        2, @() meshgrid([1 + 1i, 2 - 1i], [3, 4]));
nk_probe_err('meshgrid', 'E', 'arg0_err',    1, @() meshgrid());
nk_probe_err('meshgrid', 'E', 'in2_out3_err', 3, @() meshgrid([1, 2], [3, 4]));
nk_probe_err('meshgrid', 'E', 'too_many_out', 4, @() meshgrid([1, 2]));

nk_probe('ndgrid', 'A', 'in1_out1',          1, @() ndgrid([10, 20, 30]));
nk_probe('ndgrid', 'A', 'in2_out1',          1, @() ndgrid([1, 2], [10, 20, 30]));
nk_probe('ndgrid', 'C', 'in1_out2',          2, @() ndgrid([10, 20, 30]));
nk_probe('ndgrid', 'C', 'in2_out2',          2, @() ndgrid([1, 2], [10, 20, 30]));
nk_probe('ndgrid', 'C', 'in1_out3',          3, @() ndgrid([1, 2]));
nk_probe('ndgrid', 'C', 'in3_out3',          3, @() ndgrid([1, 2], [3, 4, 5], [10, 20]));
nk_probe('ndgrid', 'D', 'empty_in2',         2, @() ndgrid([], [1, 2]));
nk_probe('ndgrid', 'D', 'single_in2',        2, @() ndgrid(single([1, 2]), single([3, 4])));
nk_probe('ndgrid', 'D', 'logical_in2',       2, @() ndgrid(logical([1, 0]), logical([0, 1, 1])));
nk_probe_err('ndgrid', 'E', 'arg0_err',      1, @() ndgrid());
nk_probe_err('ndgrid', 'E', 'in2_out3_err',  3, @() ndgrid([1, 2], [3, 4]));

%% ========================================================================
%% diag & blkdiag
%% ========================================================================
nk_probe('diag', 'A', 'row_to_mat',          1, @() diag([10, 20, 30]));
nk_probe('diag', 'A', 'col_to_mat',          1, @() diag([10; 20; 30]));
nk_probe('diag', 'A', 'vec_k_pos',           1, @() diag([1, 2], 1));
nk_probe('diag', 'A', 'vec_k_neg',           1, @() diag([1, 2], -2));
nk_probe('diag', 'A', 'mat_main',            1, @() diag(F.mat));
nk_probe('diag', 'A', 'mat_k_pos',           1, @() diag(F.mat, 1));
nk_probe('diag', 'A', 'mat_k_neg',           1, @() diag(F.mat, -1));
nk_probe('diag', 'A', 'mat_k_oob',           1, @() diag(F.mat, 5));
nk_probe('diag', 'D', 'scalar_1x1',          1, @() diag(F.scal));
nk_probe('diag', 'D', 'empty_00',            1, @() diag(F.e00));
nk_probe('diag', 'D', 'single_mat',          1, @() diag(F.sng));
nk_probe('diag', 'D', 'cplx_mat',            1, @() diag(F.cplx, 1));
nk_probe('diag', 'D', 'sparse_mat_to_vec',   1, @() diag(F.sp));
nk_probe('diag', 'D', 'sparse_vec_to_mat',   1, @() diag(sparse([1, 0, 3]), 1));
nk_probe('diag', 'D', 'int32_mat',           1, @() diag(F.i32));
nk_probe('diag', 'D', 'logical_mat',         1, @() diag(F.log_mat));
nk_probe_err('diag', 'E', 'arg0_err',        1, @() diag());
nk_probe_err('diag', 'E', 'nd3_err',         1, @() diag(F.nd3));
nk_probe_err('diag', 'E', 'too_many_out',    2, @() diag(F.mat));

nk_probe('blkdiag', 'A', 'arg0_empty',       1, @() blkdiag());
nk_probe('blkdiag', 'A', 'arg1_mat',         1, @() blkdiag([1, 2; 3, 4]));
nk_probe('blkdiag', 'A', 'arg3_mixed_sz',    1, @() blkdiag(1, [2, 3; 4, 5], [6, 7]));
nk_probe('blkdiag', 'D', 'with_empty',       1, @() blkdiag(F.e00, [1, 2], F.e03));
nk_probe('blkdiag', 'D', 'single_double',    1, @() blkdiag(single([1, 2]), [3; 4]));
nk_probe('blkdiag', 'D', 'cplx_real',        1, @() blkdiag([1 + 2i, 3], [4; 5]));
nk_probe('blkdiag', 'D', 'sparse_both',      1, @() blkdiag(F.sp(1:2, 1:2), sparse([9, 8])));
nk_probe('blkdiag', 'D', 'sparse_and_dense', 1, @() blkdiag(F.sp(1:2, 1:2), [5, 6; 7, 8]));
nk_probe('blkdiag', 'D', 'int32_blocks',     1, @() blkdiag(int32([1, 2]), int32([3; 4])));
nk_probe_err('blkdiag', 'E', 'nd3_err',      1, @() blkdiag(F.nd3, 1));
nk_probe_err('blkdiag', 'E', 'too_many_out', 2, @() blkdiag(1, 2));

%% ========================================================================
%% tril & triu
%% ========================================================================
nk_probe('tril', 'A', 'arg1_default',        1, @() tril(F.mat));
nk_probe('tril', 'A', 'k_pos1',              1, @() tril(F.mat, 1));
nk_probe('tril', 'A', 'k_neg1',              1, @() tril(F.mat, -1));
nk_probe('tril', 'A', 'k_large_pos',         1, @() tril(F.mat, 6));
nk_probe('tril', 'A', 'k_large_neg',         1, @() tril(F.mat, -6));
nk_probe('tril', 'D', 'row_vec',             1, @() tril(F.row));
nk_probe('tril', 'D', 'empty_03',            1, @() tril(F.e03));
nk_probe('tril', 'D', 'single_mat',          1, @() tril(F.sng));
nk_probe('tril', 'D', 'cplx_mat',            1, @() tril(F.cplx, -1));
nk_probe('tril', 'D', 'sparse_mat',          1, @() tril(F.sp));
nk_probe('tril', 'D', 'int32_mat',           1, @() tril(F.i32, 1));
nk_probe('tril', 'D', 'logical_mat',         1, @() tril(F.log_mat));
nk_probe_err('tril', 'E', 'arg0_err',        1, @() tril());
nk_probe_err('tril', 'E', 'nd3_err',         1, @() tril(F.nd3));
nk_probe_err('tril', 'E', 'too_many_out',    2, @() tril(F.mat));

nk_probe('triu', 'A', 'arg1_default',        1, @() triu(F.mat));
nk_probe('triu', 'A', 'k_pos1',              1, @() triu(F.mat, 1));
nk_probe('triu', 'A', 'k_neg1',              1, @() triu(F.mat, -1));
nk_probe('triu', 'A', 'k_large_pos',         1, @() triu(F.mat, 6));
nk_probe('triu', 'A', 'k_large_neg',         1, @() triu(F.mat, -6));
nk_probe('triu', 'D', 'col_vec',             1, @() triu(F.col));
nk_probe('triu', 'D', 'empty_30',            1, @() triu(F.e30));
nk_probe('triu', 'D', 'single_mat',          1, @() triu(F.sng, 1));
nk_probe('triu', 'D', 'cplx_mat',            1, @() triu(F.cplx));
nk_probe('triu', 'D', 'sparse_mat',          1, @() triu(F.sp, 1));
nk_probe('triu', 'D', 'int32_mat',           1, @() triu(F.i32));
nk_probe('triu', 'D', 'logical_mat',         1, @() triu(F.log_mat));
nk_probe_err('triu', 'E', 'arg0_err',        1, @() triu());
nk_probe_err('triu', 'E', 'nd3_err',         1, @() triu(F.nd3));
nk_probe_err('triu', 'E', 'too_many_out',    2, @() triu(F.mat));

%% ========================================================================
%% Structured & Test Matrices (compan, hankel, toeplitz, vander, hilb, invhilb, magic, pascal, rosser, wilkinson)
%% ========================================================================
nk_probe('compan', 'A', 'cubic_row',         1, @() compan([1, -6, 11, -6]));
nk_probe('compan', 'A', 'quad_col',          1, @() compan([2; -4; 6]));
nk_probe('compan', 'D', 'scalar_empty',      1, @() compan(5));
nk_probe('compan', 'D', 'single_poly',       1, @() compan(single([1, -3, 2])));
nk_probe('compan', 'D', 'cplx_poly',         1, @() compan([1, 1 + 2i, -3i]));
nk_probe_err('compan', 'E', 'arg0_err',      1, @() compan());
nk_probe_err('compan', 'E', 'mat_err',       1, @() compan(F.mat));
nk_probe_err('compan', 'E', 'too_many_out',  2, @() compan([1, 2, 3]));

nk_probe('hankel', 'A', 'arg1_vec',          1, @() hankel([1, 2, 3, 4]));
nk_probe('hankel', 'A', 'arg2_rect',         1, @() hankel([1, 2, 3], [3, 4, 5, 6]));
nk_probe('hankel', 'D', 'single_vec',        1, @() hankel(single([1, 2, 3])));
nk_probe('hankel', 'D', 'cplx_vec',          1, @() hankel([1 + 1i, 2 - 1i, 3]));
nk_probe('hankel', 'D', 'int32_vec',         1, @() hankel(int32([1, 2, 3]), int32([3, 4])));
nk_probe_err('hankel', 'E', 'arg0_err',      1, @() hankel());
nk_probe_err('hankel', 'E', 'arg3_err',      1, @() hankel(1, 2, 3));
nk_probe_err('hankel', 'E', 'too_many_out',  2, @() hankel([1, 2]));

nk_probe('toeplitz', 'A', 'arg1_sym',        1, @() toeplitz([1, 2, 3, 4]));
nk_probe('toeplitz', 'A', 'arg2_rect',       1, @() toeplitz([1, 2, 3], [1, 4, 5, 6]));
nk_probe('toeplitz', 'D', 'arg1_herm_cplx',  1, @() toeplitz([1 + 2i, 3 - 1i, 4i]));
nk_probe('toeplitz', 'D', 'single_vec',      1, @() toeplitz(single([1, 2, 3])));
nk_probe('toeplitz', 'D', 'int16_vec',       1, @() toeplitz(int16([1, 2, 3]), int16([1, 4])));
nk_probe_err('toeplitz', 'E', 'arg0_err',    1, @() toeplitz());
nk_probe_err('toeplitz', 'E', 'arg3_err',    1, @() toeplitz(1, 2, 3));
nk_probe_err('toeplitz', 'E', 'too_many_out', 2, @() toeplitz([1, 2]));

nk_probe('vander', 'A', 'row_4',             1, @() vander([1, 2, 3, 4]));
nk_probe('vander', 'A', 'col_3',             1, @() vander([1; 3; 5]));
nk_probe('vander', 'D', 'scalar_1',          1, @() vander(7));
nk_probe('vander', 'D', 'empty_vec',         1, @() vander([]));
nk_probe('vander', 'D', 'single_vec',        1, @() vander(single([1, 2, 3])));
nk_probe('vander', 'D', 'cplx_vec',          1, @() vander([1 + 1i, 2, -1i]));
nk_probe_err('vander', 'E', 'arg0_err',      1, @() vander());
nk_probe_err('vander', 'E', 'arg2_err',      1, @() vander([1, 2, 3], 2));
nk_probe('vander', 'D', 'mat_linearized', 1, @() vander([1, 2; 3, 4]));
nk_probe_err('vander', 'E', 'too_many_out',  2, @() vander([1, 2, 3]));

nk_probe('hilb', 'A', 'n4',                  1, @() hilb(4));
nk_probe('hilb', 'A', 'n0_empty',            1, @() hilb(0));
nk_probe('hilb', 'B', 'cls_single',          1, @() hilb(3, 'single'), 1e-6);
nk_probe('hilb', 'B', 'str_double',          1, @() hilb(3, "double"));
nk_probe_err('hilb', 'E', 'arg0_err',        1, @() hilb());
nk_probe_err('hilb', 'E', 'bad_cls',         1, @() hilb(3, '__bad__'));
nk_probe_err('hilb', 'E', 'too_many_out',    2, @() hilb(3));

nk_probe('invhilb', 'A', 'n4',               1, @() invhilb(4));
nk_probe('invhilb', 'A', 'n0_empty',         1, @() invhilb(0));
nk_probe('invhilb', 'B', 'cls_single',       1, @() invhilb(3, 'single'));
nk_probe('invhilb', 'B', 'str_double',       1, @() invhilb(3, "double"));
nk_probe_err('invhilb', 'E', 'arg0_err',     1, @() invhilb());
nk_probe_err('invhilb', 'E', 'bad_cls',      1, @() invhilb(3, '__bad__'));
nk_probe_err('invhilb', 'E', 'too_many_out', 2, @() invhilb(3));

nk_probe('magic', 'A', 'n0_empty',           1, @() magic(0));
nk_probe('magic', 'A', 'n1',                 1, @() magic(1));
nk_probe('magic', 'A', 'n3_odd',             1, @() magic(3));
nk_probe('magic', 'A', 'n4_doubly_even',     1, @() magic(4));
nk_probe('magic', 'A', 'n5_odd',             1, @() magic(5));
nk_probe_err('magic', 'E', 'arg0_err',       1, @() magic());
nk_probe_err('magic', 'E', 'arg2_err',       1, @() magic(3, 4));
nk_probe_err('magic', 'E', 'too_many_out',   2, @() magic(3));

nk_probe('pascal', 'A', 'n4_spd',            1, @() pascal(4));
nk_probe('pascal', 'A', 'n4_k1_chol',        1, @() pascal(4, 1));
nk_probe('pascal', 'A', 'n4_k2_cube',        1, @() pascal(4, 2));
nk_probe('pascal', 'B', 'cls_single_2arg',   1, @() pascal(3, 'single'));
nk_probe('pascal', 'B', 'cls_single_3arg',   1, @() pascal(3, 1, 'single'));
nk_probe_err('pascal', 'E', 'arg0_err',      1, @() pascal());
nk_probe_err('pascal', 'E', 'bad_k_err',     1, @() pascal(3, 5));
nk_probe_err('pascal', 'E', 'too_many_out',  2, @() pascal(3));

nk_probe('rosser', 'A', 'arg0_8x8',          1, @() rosser());
nk_probe('rosser', 'B', 'cls_single',        1, @() rosser('single'));
nk_probe('rosser', 'B', 'str_double',        1, @() rosser("double"));
nk_probe_err('rosser', 'E', 'bad_cls',       1, @() rosser('__bad__'));
nk_probe_err('rosser', 'E', 'arg2_err',      1, @() rosser('double', 'single'));
nk_probe_err('rosser', 'E', 'too_many_out',  2, @() rosser());

nk_probe('wilkinson', 'A', 'n5_odd',         1, @() wilkinson(5));
nk_probe('wilkinson', 'A', 'n4_even',        1, @() wilkinson(4));
nk_probe('wilkinson', 'A', 'n1',             1, @() wilkinson(1));
nk_probe('wilkinson', 'A', 'n0_empty',       1, @() wilkinson(0));
nk_probe('wilkinson', 'B', 'cls_single',     1, @() wilkinson(5, 'single'));
nk_probe_err('wilkinson', 'E', 'arg0_err',   1, @() wilkinson());
nk_probe_err('wilkinson', 'E', 'bad_cls',    1, @() wilkinson(3, '__bad__'));
nk_probe_err('wilkinson', 'E', 'too_many_out', 2, @() wilkinson(3));

%% ========================================================================
%% Seeded RNG & Random Constructors (rng, rand, randi, randn)
%% ========================================================================
nk_probe('rng', 'A', 'seed_repro',           1, @() isequal(pick2(rng(42), rand(2, 3)), pick2(rng(42), rand(2, 3))));
nk_probe('rng', 'B', 'twister_repro',        1, @() isequal(pick2(rng(7, 'twister'), rand(1, 4)), pick2(rng(7, 'twister'), rand(1, 4))));
nk_probe('rng', 'B', 'default_repro',        1, @() isequal(pick2(rng('default'), rand(1, 3)), pick2(rng('default'), rand(1, 3))));
nk_probe_err('rng', 'E', 'neg_seed_err',     1, @() rng(-1));
nk_probe_err('rng', 'E', 'too_many_out',     2, @() rng(42));

nk_probe('rand', 'A', 'arg0_scalar',         1, @() pick2(rng(42), csz_in(rand(), 0, 1)));
nk_probe('rand', 'A', 'arg1_sq3',            1, @() pick2(rng(42), csz_in(rand(3), 0, 1)));
nk_probe('rand', 'A', 'arg2_rect',           1, @() pick2(rng(42), csz_in(rand(2, 3), 0, 1)));
nk_probe('rand', 'A', 'szvec_3d',            1, @() pick2(rng(42), csz_in(rand([2, 2, 2]), 0, 1)));
nk_probe('rand', 'B', 'cls_single',          1, @() pick2(rng(42), csz_in(rand(2, 3, 'single'), 0, 1)));
nk_probe('rand', 'B', 'like_sng',            1, @() pick2(rng(42), csz_in(rand(2, 2, 'like', F.sng), 0, 1)));
nk_probe('rand', 'D', 'empty_03',            1, @() pick2(rng(42), csz(rand(0, 3))));
nk_probe_err('rand', 'E', 'bad_cls',         1, @() rand(2, '__bad__'));
nk_probe_err('rand', 'E', 'too_many_out',    2, @() rand(2));

nk_probe('randi', 'A', 'imax_scalar',        1, @() pick2(rng(42), csz_in(randi(10), 1, 10)));
nk_probe('randi', 'A', 'imax_rect',          1, @() pick2(rng(42), csz_in(randi(10, 2, 3), 1, 10)));
nk_probe('randi', 'A', 'range_szvec',        1, @() pick2(rng(42), csz_in(randi([-5, 5], [2, 3]), -5, 5)));
nk_probe('randi', 'B', 'cls_int32',          1, @() pick2(rng(42), csz_in(randi([1, 10], 2, 3, 'int32'), 1, 10)));
nk_probe('randi', 'B', 'cls_uint8',          1, @() pick2(rng(42), csz_in(randi(20, 2, 2, 'uint8'), 1, 20)));
nk_probe('randi', 'B', 'like_i32',           1, @() pick2(rng(42), csz_in(randi([1, 8], 2, 2, 'like', F.i32), 1, 8)));
nk_probe('randi', 'D', 'empty_03',           1, @() pick2(rng(42), csz(randi(10, 0, 3))));
nk_probe_err('randi', 'E', 'arg0_err',       1, @() randi());
nk_probe_err('randi', 'E', 'bad_range_err',  1, @() randi([10, 5], 2, 2));
nk_probe_err('randi', 'E', 'zero_imax_err',  1, @() randi(0, 2, 2));
nk_probe_err('randi', 'E', 'too_many_out',   2, @() randi(10));

nk_probe('randn', 'A', 'arg0_scalar',        1, @() pick2(rng(42), csz_fn(randn())));
nk_probe('randn', 'A', 'arg1_sq3',           1, @() pick2(rng(42), csz_fn(randn(3))));
nk_probe('randn', 'A', 'arg2_rect',          1, @() pick2(rng(42), csz_fn(randn(2, 3))));
nk_probe('randn', 'B', 'cls_single',         1, @() pick2(rng(42), csz_fn(randn(2, 3, 'single'))));
nk_probe('randn', 'B', 'like_sng',           1, @() pick2(rng(42), csz_fn(randn(2, 2, 'like', F.sng))));
nk_probe('randn', 'D', 'empty_03',           1, @() pick2(rng(42), csz(randn(0, 3))));
nk_probe_err('randn', 'E', 'int_cls_err',    1, @() randn(2, 'int32'));
nk_probe_err('randn', 'E', 'too_many_out',   2, @() randn(2));
