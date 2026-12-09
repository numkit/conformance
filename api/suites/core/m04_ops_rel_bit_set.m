% SPDX-License-Identifier: 0BSD
% Clean-room 5-Axis MATLAB R2025b API conformance probes:
% Core 04 — Arithmetic/Relational/Logical Operators, Colon, Integer Division, Bitwise & Set Ops.

F = nk_api_fixtures();

%% ========================================================================
%% Arithmetic Operators (plus, minus, uminus, uplus, times, mtimes, rdivide, ldivide, mrdivide, mldivide, power, mpower)
%% ========================================================================
nk_probe('plus', 'A', 'mat_mat',             1, @() plus(F.mat, F.mat2));
nk_probe('plus', 'A', 'bcast_2d',            1, @() plus([1, 2, 3], [10; 20]));
nk_probe('plus', 'D', 'sng_dbl',             1, @() plus(F.sng_row, F.row));
nk_probe('plus', 'D', 'cplx_add',            1, @() plus(F.cplx, 1 - 2i));
nk_probe('plus', 'D', 'int8_sat',            1, @() plus(int8([100, -100]), int8([50, -50])));
nk_probe('plus', 'D', 'sparse_add',          1, @() plus(F.sp, F.sp));
nk_probe('plus', 'D', 'str_concat',          1, @() plus("Num", "Kit"));
nk_probe_err('plus', 'E', 'sz_mismatch',     1, @() plus([1, 2], [1, 2, 3]));
nk_probe_err('plus', 'E', 'int_sng_err',     1, @() plus(int32(5), single(2)));
nk_probe_err('plus', 'E', 'mixed_int_err',   1, @() plus(int32(5), int16(2)));
nk_probe_err('plus', 'E', 'too_many_out',    2, @() plus(1, 2));

nk_probe('minus', 'A', 'mat_mat',            1, @() minus(F.mat, F.mat2));
nk_probe('minus', 'A', 'bcast_2d',           1, @() minus([10; 20], [1, 2, 3]));
nk_probe('minus', 'D', 'u8_sat_zero',        1, @() minus(uint8([10, 50]), uint8([25, 20])));
nk_probe('minus', 'D', 'char_diff',          1, @() minus('d', 'a'));
nk_probe_err('minus', 'E', 'sz_mismatch',    1, @() minus([1, 2], [1, 2, 3]));
nk_probe_err('minus', 'E', 'too_many_out',   2, @() minus(3, 1));

nk_probe('uminus', 'A', 'mat',               1, @() uminus(F.mat));
nk_probe('uminus', 'D', 'cplx',              1, @() uminus(F.cplx));
nk_probe('uminus', 'D', 'i8_min_sat',        1, @() uminus(int8(-128)));
nk_probe('uminus', 'D', 'logical_to_dbl',    1, @() uminus(F.log_row));
nk_probe('uminus', 'D', 'sparse_mat',        1, @() uminus(F.sp));
nk_probe('uminus', 'D', 'uint8_saturates_zero', 1, @() uminus(uint8(5)));
nk_probe_err('uminus', 'E', 'too_many_out',  2, @() uminus(1));

nk_probe('uplus', 'A', 'mat',                1, @() uplus(F.mat));
nk_probe('uplus', 'D', 'logical_to_dbl',     1, @() uplus(F.log_row));
nk_probe('uplus', 'D', 'char_to_dbl',        1, @() uplus('AB'));
nk_probe_err('uplus', 'E', 'str_err',        1, @() uplus("abc"));
nk_probe_err('uplus', 'E', 'too_many_out',   2, @() uplus(1));

nk_probe('times', 'A', 'mat_mat',            1, @() times(F.mat, F.mat2));
nk_probe('times', 'A', 'bcast_2d',           1, @() times([1, 2, 3], [10; 20]));
nk_probe('times', 'D', 'sng_dbl',            1, @() times(F.sng, F.mat));
nk_probe('times', 'D', 'cplx_mul',           1, @() times(F.cplx_row, 2i));
nk_probe('times', 'D', 'u8_sat',             1, @() times(uint8([20, 200]), uint8(2)));
nk_probe('times', 'D', 'sparse_mul',         1, @() times(F.sp, F.sp));
nk_probe_err('times', 'E', 'sz_mismatch',    1, @() times([1, 2], [1, 2, 3]));
nk_probe_err('times', 'E', 'int_sng_err',    1, @() times(uint8(2), single(3)));
nk_probe_err('times', 'E', 'too_many_out',   2, @() times(2, 3));

nk_probe('mtimes', 'A', 'mat_sq',            1, @() mtimes(F.mat, F.sq));
nk_probe('mtimes', 'A', 'scalar_mat',        1, @() mtimes(2.5, F.mat));
nk_probe('mtimes', 'D', 'sng_matmul',        1, @() mtimes(F.sng, F.sng_sq), 1e-5);
nk_probe('mtimes', 'D', 'cplx_matmul',       1, @() mtimes(F.cplx, F.cplx));
nk_probe('mtimes', 'D', 'sparse_vec',        1, @() mtimes(F.sp, F.rhs4));
nk_probe_err('mtimes', 'E', 'inner_dim_err', 1, @() mtimes(F.mat, F.mat));
nk_probe_err('mtimes', 'E', 'nd3_err',       1, @() mtimes(F.nd3, F.nd3));
nk_probe_err('mtimes', 'E', 'int_mat_err',   1, @() mtimes(int32([1, 2]), int32([3; 4])));
nk_probe_err('mtimes', 'E', 'too_many_out',  2, @() mtimes(2, 3));

nk_probe('rdivide', 'A', 'vec_div_ieee',     1, @() rdivide([10, -5, 1, 0], [2, 2, 0, 0]));
nk_probe('rdivide', 'A', 'bcast_2d',         1, @() rdivide([10; 20], [2, 4, 5]));
nk_probe('rdivide', 'D', 'cplx_div',         1, @() rdivide(F.cplx_row, 1 + 1i));
nk_probe('rdivide', 'D', 'i32_round_div0',   1, @() rdivide(int32([7, -7, 5, -5, 0]), int32([2, 2, 0, 0, 0])));
nk_probe_err('rdivide', 'E', 'sz_mismatch',  1, @() rdivide([1, 2], [1, 2, 3]));
nk_probe_err('rdivide', 'E', 'too_many_out', 2, @() rdivide(4, 2));

nk_probe('ldivide', 'A', 'vec_ldiv',         1, @() ldivide([2, 4, 5], [10, -6, 15]));
nk_probe('ldivide', 'D', 'i32_round',        1, @() ldivide(int32(2), int32([7, -7, 3])));
nk_probe_err('ldivide', 'E', 'sz_mismatch',  1, @() ldivide([1, 2], [1, 2, 3]));
nk_probe_err('ldivide', 'E', 'too_many_out', 2, @() ldivide(2, 4));

nk_probe('mrdivide', 'A', 'row_slash_spd',   1, @() mrdivide(F.rhs4', F.spd));
nk_probe('mrdivide', 'A', 'mat_slash_scal',  1, @() mrdivide(F.mat, 2.0));
nk_probe('mrdivide', 'D', 'cplx_slash',      1, @() mrdivide([1 + 1i, 2 - 1i, 3], F.cplx));
nk_probe_err('mrdivide', 'E', 'col_mismatch', 1, @() mrdivide([1, 2], F.spd));
nk_probe_err('mrdivide', 'E', 'too_many_out', 2, @() mrdivide(4, 2));

nk_probe('mldivide', 'A', 'spd_backslash',   1, @() mldivide(F.spd, F.rhs4));
nk_probe('mldivide', 'A', 'overdet_lsq',     1, @() mldivide([1, 1; 1, 2; 1, 3], [2; 3; 5]));
nk_probe('mldivide', 'D', 'sparse_spd',      1, @() mldivide(F.sp_spd, F.rhs4));
nk_probe('mldivide', 'D', 'cplx_solve',      1, @() mldivide(F.cplx, [1; 2i; -1]));
nk_probe_err('mldivide', 'E', 'row_mismatch', 1, @() mldivide(F.spd, [1; 2]));
nk_probe_err('mldivide', 'E', 'too_many_out', 2, @() mldivide(2, 4));

nk_probe('power', 'A', 'vec_vec',            1, @() power([2, 3, 4], [3, 2, 0.5]));
nk_probe('power', 'A', 'bcast_2d',           1, @() power([2; 3], [1, 2, 3]));
nk_probe('power', 'D', 'neg_base_cplx',      1, @() power(-4.0, 0.5));
nk_probe('power', 'D', 'i32_pos_sat',        1, @() power(int32([2, -3, 2000]), int32(3)));
nk_probe_err('power', 'E', 'i32_neg_exp_err', 1, @() power(int32(2), int32(-1)));
nk_probe_err('power', 'E', 'sz_mismatch',    1, @() power([1, 2], [1, 2, 3]));
nk_probe_err('power', 'E', 'too_many_out',   2, @() power(2, 3));

nk_probe('mpower', 'A', 'mat_sq_int',        1, @() mpower([1, 2; 3, 4], 2));
nk_probe('mpower', 'A', 'mat_zero_exp',      1, @() mpower([1, 2; 3, 4], 0));
nk_probe('mpower', 'A', 'mat_neg1_inv',      1, @() mpower([2, 1; 1, 2], -1));
nk_probe('mpower', 'D', 'scal_base_mat_exp', 1, @() mpower(2.0, [1, 0; 0, 3]));
nk_probe('mpower', 'D', 'mat_frac_sqrt',     1, @() mpower([4, 0; 0, 9], 0.5));
nk_probe_err('mpower', 'E', 'nonsq_err',     1, @() mpower(F.mat, 2));
nk_probe_err('mpower', 'E', 'mat_mat_err',   1, @() mpower([1, 2; 3, 4], [1, 0; 0, 1]));
nk_probe_err('mpower', 'E', 'too_many_out',  2, @() mpower(2, 3));

%% ========================================================================
%% Relational, Logical & Equality (eq..ge, and, or, not, xor, isequal, isequaln)
%% ========================================================================
nk_probe('eq', 'A', 'vec_bcast',             1, @() eq([1, 2, 3], [1; 3]));
nk_probe('eq', 'D', 'nan_false',             1, @() [eq(NaN, NaN), eq(Inf, Inf), eq(1 + 2i, 1 + 2i)]);
nk_probe('eq', 'D', 'str_and_char',          1, @() {eq('abc', 'axc'), eq(["a", "b"], "a")});
nk_probe('eq', 'D', 'sparse_zero_full',      1, @() eq(F.sp(1:2, 1:2), 0));
nk_probe_err('eq', 'E', 'sz_mismatch',       1, @() eq([1, 2], [1, 2, 3]));
nk_probe_err('eq', 'E', 'too_many_out',      2, @() eq(1, 1));

nk_probe('ne', 'A', 'vec_vec',               1, @() ne([1, 2, 3], [1, 5, 3]));
nk_probe('ne', 'D', 'nan_true_and_sp',       1, @() {ne(NaN, NaN), ne(F.sp(1:2, 1:2), 0)});
nk_probe_err('ne', 'E', 'sz_mismatch',       1, @() ne([1, 2], [1, 2, 3]));

nk_probe('lt', 'A', 'vec_scal',              1, @() lt(F.inf_vec, 0));
nk_probe('lt', 'D', 'cplx_realpart_only',    1, @() lt(1 + 5i, 2 + 1i));
nk_probe_err('lt', 'E', 'sz_mismatch',       1, @() lt([1, 2], [1, 2, 3]));

nk_probe('gt', 'A', 'vec_scal',              1, @() gt(F.inf_vec, 0));
nk_probe('gt', 'D', 'char_codes',            1, @() gt('ace', 'abc'));
nk_probe_err('gt', 'E', 'sz_mismatch',       1, @() gt([1, 2], [1, 2, 3]));

nk_probe('le', 'A', 'vec_vec',               1, @() le([1, 2, 3, NaN], [2, 2, 1, 5]));
nk_probe_err('le', 'E', 'sz_mismatch',       1, @() le([1, 2], [1, 2, 3]));

nk_probe('ge', 'A', 'vec_vec',               1, @() ge([1, 2, 3, NaN], [2, 2, 1, -5]));
nk_probe_err('ge', 'E', 'sz_mismatch',       1, @() ge([1, 2], [1, 2, 3]));

nk_probe('and', 'A', 'num_coercion',         1, @() and([2, 0, -1, 3], [1, 5, 0, -2]));
nk_probe('and', 'D', 'bcast_2d',             1, @() and(logical([1, 0, 1]), logical([1; 0])));
nk_probe_err('and', 'E', 'nan_err',          1, @() and(NaN, true));
nk_probe_err('and', 'E', 'cplx_err',         1, @() and(1 + 1i, true));
nk_probe_err('and', 'E', 'too_many_out',     2, @() and(true, false));

nk_probe('or', 'A', 'num_coercion',          1, @() or([2, 0, -1, 0], [0, 0, 1, 5]));
nk_probe('or', 'D', 'sparse_log',            1, @() or(sparse(logical([1, 0])), sparse(logical([0, 0]))));
nk_probe_err('or', 'E', 'nan_err',           1, @() or(NaN, false));
nk_probe_err('or', 'E', 'too_many_out',      2, @() or(true, false));

nk_probe('not', 'A', 'num_coercion',         1, @() not([0, 1, -3.5, Inf]));
nk_probe('not', 'D', 'log_mat',              1, @() not(F.log_mat));
nk_probe_err('not', 'E', 'nan_err',          1, @() not(NaN));
nk_probe_err('not', 'E', 'too_many_out',     2, @() not(true));

nk_probe('xor', 'A', 'num_coercion',         1, @() xor([1, 0, 2, 0], [1, 0, 0, -3]));
nk_probe_err('xor', 'E', 'nan_err',          1, @() xor(NaN, 0));
nk_probe_err('xor', 'E', 'too_many_out',     2, @() xor(true, false));

nk_probe('isequal', 'A', 'arg2_cross_num',   1, @() isequal([1, 2], int32([1, 2])));
nk_probe('isequal', 'A', 'arg3_multi',       1, @() isequal([1, 2], single([1, 2]), uint8([1, 2])));
nk_probe('isequal', 'D', 'shape_and_nan',    1, @() [isequal([1, 2], [1; 2]), isequal([1, NaN], [1, NaN])]);
nk_probe('isequal', 'D', 'nested_struct',    1, @() isequal(struct('a', {1, [2, 3]}), struct('a', {1, [2, 3]})));
nk_probe_err('isequal', 'E', 'arg1_err',     1, @() isequal(1));
nk_probe_err('isequal', 'E', 'too_many_out', 2, @() isequal(1, 1));

nk_probe('isequaln', 'A', 'arg2_nan_true',   1, @() isequaln([1, NaN], [1, NaN]));
nk_probe('isequaln', 'A', 'arg3_nan_multi',  1, @() isequaln([1, NaN], single([1, NaN]), [1, NaN]));
nk_probe('isequaln', 'D', 'missing_str_cell', 1, @() isequaln({1, F.str_miss}, {1, F.str_miss}));
nk_probe_err('isequaln', 'E', 'arg1_err',    1, @() isequaln(NaN));
nk_probe_err('isequaln', 'E', 'too_many_out', 2, @() isequaln(NaN, NaN));

%% ========================================================================
%% colon & idivide
%% ========================================================================
nk_probe('colon', 'A', 'arg2_unit',          1, @() colon(1, 5));
nk_probe('colon', 'A', 'arg2_empty_1x0',     1, @() colon(5, 1));
nk_probe('colon', 'A', 'arg3_pos_step',      1, @() colon(1, 2, 7));
nk_probe('colon', 'A', 'arg3_neg_step',      1, @() colon(5, -1.5, 0));
nk_probe('colon', 'A', 'arg3_zero_step',     1, @() colon(1, 0, 5));
nk_probe('colon', 'D', 'char_step',          1, @() colon('a', 2, 'g'));
nk_probe('colon', 'D', 'int16_range',        1, @() colon(int16(-2), int16(2)));
nk_probe('colon', 'D', 'single_range',       1, @() colon(single(0), single(0.5), single(1.5)));
nk_probe_err('colon', 'E', 'arg1_err',       1, @() colon(1));
nk_probe_err('colon', 'E', 'arg4_err',       1, @() colon(1, 2, 3, 4));
nk_probe_err('colon', 'E', 'too_many_out',   2, @() colon(1, 3));

nk_probe('idivide', 'A', 'arg2_default_fix', 1, @() idivide(int32([-8, -7, -5, 5, 7, 8]), int32(3)));
nk_probe('idivide', 'B', 'opt_fix',          1, @() idivide(int32([-8, -7, 7, 8]), int32(3), 'fix'));
nk_probe('idivide', 'B', 'opt_floor',        1, @() idivide(int32([-8, -7, 7, 8]), int32(3), 'floor'));
nk_probe('idivide', 'B', 'opt_ceil',         1, @() idivide(int32([-8, -7, 7, 8]), int32(3), 'ceil'));
nk_probe('idivide', 'B', 'opt_round',        1, @() idivide(int32([-8, -7, 7, 8]), int32(3), 'round'));
nk_probe('idivide', 'B', 'str_upper_ROUND',  1, @() idivide(int32([-8, -7, 7, 8]), int32(3), "ROUND"));
nk_probe('idivide', 'D', 'int16_scal_dbl',   1, @() idivide(int16([10, -10]), 3, 'floor'));
nk_probe_err('idivide', 'E', 'both_dbl_err', 1, @() idivide(5.0, 3.0));
nk_probe_err('idivide', 'E', 'bad_opt_err',  1, @() idivide(int32(5), int32(3), '__bad__'));
nk_probe_err('idivide', 'E', 'too_many_out', 2, @() idivide(int32(5), int32(2)));

%% ========================================================================
%% Bitwise Operations (bitand, bitor, bitxor, bitcmp, bitshift, bitget, bitset)
%% ========================================================================
nk_probe('bitand', 'A', 'u16_pair',          1, @() bitand(uint16(240), uint16(170)));
nk_probe('bitand', 'A', 'dbl_nonneg',        1, @() bitand([12, 15], [10, 6]));
nk_probe('bitand', 'B', 'assumed_int8',      1, @() bitand(-5, 12, 'int8'));
nk_probe('bitand', 'D', 'signed_i8',         1, @() bitand(int8(-5), int8(12)));
nk_probe_err('bitand', 'E', 'neg_dbl_err',   1, @() bitand(-1, 3));
nk_probe_err('bitand', 'E', 'mixed_int_err', 1, @() bitand(uint8(5), uint16(3)));
nk_probe_err('bitand', 'E', 'too_many_out',  2, @() bitand(uint8(1), uint8(1)));

nk_probe('bitor', 'A', 'u16_pair',           1, @() bitor(uint16(240), uint16(170)));
nk_probe('bitor', 'B', 'assumed_str_i8',     1, @() bitor(-5, 2, "int8"));
nk_probe('bitor', 'D', 'signed_i16',         1, @() bitor(int16(-16), int16(5)));
nk_probe_err('bitor', 'E', 'nonint_dbl_err', 1, @() bitor(1.5, 3));
nk_probe_err('bitor', 'E', 'too_many_out',   2, @() bitor(1, 2));

nk_probe('bitxor', 'A', 'u16_pair',          1, @() bitxor(uint16(240), uint16(170)));
nk_probe('bitxor', 'B', 'assumed_u8',        1, @() bitxor(240, 170, 'uint8'));
nk_probe('bitxor', 'D', 'signed_i8',         1, @() bitxor(int8(-1), int8(15)));
nk_probe_err('bitxor', 'E', 'mixed_int_err', 1, @() bitxor(int8(1), uint8(1)));
nk_probe_err('bitxor', 'E', 'too_many_out',  2, @() bitxor(1, 2));

nk_probe('bitcmp', 'A', 'u8_vec',            1, @() bitcmp(uint8([0, 15, 240, 255])));
nk_probe('bitcmp', 'B', 'assumed_u8',        1, @() bitcmp(15, 'uint8'));
nk_probe('bitcmp', 'B', 'assumed_str_i8',    1, @() bitcmp(-1, "int8"));
nk_probe('bitcmp', 'D', 'signed_i8',         1, @() bitcmp(int8([0, -1, 127])));
nk_probe('bitcmp', 'D', 'dbl_flint_default',   1, @() bitcmp(15));
nk_probe_err('bitcmp', 'E', 'too_many_out',  2, @() bitcmp(uint8(1)));

nk_probe('bitshift', 'A', 'u16_vec_k',       1, @() bitshift(uint16(16), [-2, -1, 0, 1, 2]));
nk_probe('bitshift', 'A', 'dbl_pos_neg',     1, @() [bitshift(12, 2), bitshift(15, -2)]);
nk_probe('bitshift', 'B', 'assumed_u8_ovf',  1, @() bitshift(200, 1, 'uint8'));
nk_probe('bitshift', 'B', 'assumed_str_i8',  1, @() bitshift(-4, 1, "int8"));
nk_probe('bitshift', 'D', 'signed_i8',       1, @() [bitshift(int8(-4), 1), bitshift(int8(-16), -2)]);
nk_probe_err('bitshift', 'E', 'nonint_k_err', 1, @() bitshift(uint8(4), 1.5));
nk_probe_err('bitshift', 'E', 'bad_type_err', 1, @() bitshift(4, 1, '__bad__'));
nk_probe_err('bitshift', 'E', 'too_many_out', 2, @() bitshift(uint8(4), 1));

nk_probe('bitget', 'A', 'u8_bits_1to8',      1, @() bitget(uint8(13), 1:8));
nk_probe('bitget', 'B', 'assumed_i8_neg1',   1, @() bitget(-1, 1:8, 'int8'));
nk_probe('bitget', 'B', 'assumed_str_u8',    1, @() bitget(240, [5, 6, 7, 8], "uint8"));
nk_probe_err('bitget', 'E', 'bit0_err',      1, @() bitget(uint8(5), 0));
nk_probe_err('bitget', 'E', 'bit9_u8_err',   1, @() bitget(uint8(5), 9));
nk_probe_err('bitget', 'E', 'too_many_out',  2, @() bitget(uint8(5), 1));

nk_probe('bitset', 'A', 'arg2_set1',         1, @() bitset(uint8(8), 1));
nk_probe('bitset', 'A', 'arg3_clear0',       1, @() bitset(uint8(15), 2, 0));
nk_probe('bitset', 'A', 'vec_bits_vals',     1, @() bitset(uint8(10), 1:4, [1, 0, 1, 0]));
nk_probe('bitset', 'B', 'arg3_assumed_u8',   1, @() bitset(8, 1, 'uint8'));
nk_probe('bitset', 'B', 'arg4_v_assumed_i8', 1, @() bitset(-1, 1, 0, 'int8'));
nk_probe_err('bitset', 'E', 'bit0_err',      1, @() bitset(uint8(5), 0));
nk_probe_err('bitset', 'E', 'bit9_u8_err',   1, @() bitset(uint8(5), 9));
nk_probe_err('bitset', 'E', 'neg_dbl_err',   1, @() bitset(-5, 1));
nk_probe_err('bitset', 'E', 'too_many_out',  2, @() bitset(uint8(5), 1));

%% ========================================================================
%% Set Operations (unique, ismember, ismembertol, uniquetol, union, intersect, setdiff, setxor)
%% ========================================================================
nk_probe('unique', 'A', 'row_out1',          1, @() unique([30, 10, 20, 10, 30]));
nk_probe('unique', 'B', 'flag_stable',       1, @() unique([30, 10, 20, 10, 30], 'stable'));
nk_probe('unique', 'B', 'str_upper_STABLE',  1, @() unique([30, 10, 20, 10, 30], "STABLE"));
nk_probe('unique', 'B', 'flag_sorted',       1, @() unique([30, 10, 20, 10], 'sorted'));
nk_probe('unique', 'B', 'flag_rows',         1, @() unique([2, 1; 1, 3; 2, 1; 1, 2], 'rows'));
nk_probe('unique', 'B', 'rows_stable',       3, @() unique([2, 1; 1, 3; 2, 1], 'rows', 'stable'));
nk_probe('unique', 'B', 'flag_first',        2, @() unique([10, 20, 10, 20], 'first'));
nk_probe('unique', 'B', 'flag_last',         2, @() unique([10, 20, 10, 20], 'last'));
nk_probe('unique', 'C', 'col_out2',          2, @() unique([30; 10; 20; 10]));
nk_probe('unique', 'C', 'row_out3',          3, @() unique([30, 10, 20, 10, 30]));
nk_probe('unique', 'D', 'mat_to_col',        1, @() unique([3, 1; 2, 1]));
nk_probe('unique', 'D', 'nan_distinct',      1, @() unique([2, NaN, 1, 2, NaN]));
nk_probe('unique', 'D', 'str_and_cstr',      1, @() {unique(F.str_arr), unique(F.cstr)});
nk_probe_err('unique', 'E', 'arg0_err',      1, @() unique());
nk_probe_err('unique', 'E', 'bad_flag_err',  1, @() unique([1, 2], '__bad__'));
nk_probe_err('unique', 'E', 'nd3_rows_err',  1, @() unique(F.nd3, 'rows'));
nk_probe_err('unique', 'E', 'too_many_out',  4, @() unique([1, 2]));

nk_probe('ismember', 'A', 'vec_out1',        1, @() ismember([5, 2, 8, 2, 1], [2, 4, 2, 5]));
nk_probe('ismember', 'B', 'rows_out2',       2, @() ismember([1, 2; 9, 9; 3, 4], [3, 4; 1, 2; 1, 2], 'rows'));
nk_probe('ismember', 'B', 'str_upper_ROWS',  1, @() ismember([1, 2; 9, 9], [1, 2; 3, 4], "ROWS"));
nk_probe('ismember', 'C', 'vec_out2_first',  2, @() ismember([5, 2, 8, 2], [2, 4, 2, 5]));
nk_probe('ismember', 'D', 'nan_never_match', 2, @() ismember([1, NaN, 2], [NaN, 2, 1]));
nk_probe('ismember', 'D', 'str_and_cstr',    1, @() {ismember(["Beta", "none"], F.str_arr), ismember({'apple', 'fig'}, F.cstr)});
nk_probe_err('ismember', 'E', 'arg1_err',    1, @() ismember([1, 2]));
nk_probe_err('ismember', 'E', 'rows_cols_err', 1, @() ismember([1, 2], [1, 2, 3], 'rows'));
nk_probe_err('ismember', 'E', 'too_many_out', 3, @() ismember([1, 2], [2, 3]));

nk_probe('ismembertol', 'A', 'arg2_default', 1, @() ismembertol([1.0, 2.0], [1.0 + 1e-14, 2.1]));
nk_probe('ismembertol', 'A', 'arg3_tol',     1, @() ismembertol([1.0, 2.0, 3.0], [1.005, 5.0], 0.01));
nk_probe('ismembertol', 'B', 'nv_byrows_pair', 2, @() ismembertol([1.0, 2.0; 3.0, 4.0], [3.01, 3.99; 9.0, 9.0], 0.02, 'ByRows', true));
nk_probe('ismembertol', 'B', 'nv_byrows_eq', 1, @() ismembertol([1.0, 2.0; 3.0, 4.0], [3.01, 3.99; 9.0, 9.0], 0.02, ByRows=true));
nk_probe('ismembertol', 'B', 'nv_datascale', 1, @() ismembertol([100.0, 200.0], [101.5, 250.0], 2.0, 'DataScale', 1));
nk_probe('ismembertol', 'B', 'nv_all_idx',   2, @() ismembertol([1.0, 5.0], [0.99, 1.01, 9.0], 0.05, 'OutputAllIndices', true));
nk_probe('ismembertol', 'C', 'out2_locb',    2, @() ismembertol([1.0, 2.0, 3.0], [3.005, 1.004], 0.01));
nk_probe('ismembertol', 'D', 'single_in',    1, @() ismembertol(single([1.0, 2.0]), single([1.001, 5.0]), single(0.01)));
nk_probe_err('ismembertol', 'E', 'cplx_err', 1, @() ismembertol([1 + 1i, 2], [1 + 1i, 2]));
nk_probe_err('ismembertol', 'E', 'bad_nv_err', 1, @() ismembertol([1.0, 2.0], [1.0, 2.0], 0.01, 'BadOpt', true));
nk_probe_err('ismembertol', 'E', 'too_many_out', 3, @() ismembertol([1.0, 2.0], [1.0, 2.0]));

nk_probe('uniquetol', 'A', 'arg1_default',   1, @() uniquetol([1.0, 1.0 + 1e-14, 2.0]));
nk_probe('uniquetol', 'A', 'arg2_tol',       1, @() uniquetol([1.0, 1.004, 2.0, 2.003, 3.0], 0.01));
nk_probe('uniquetol', 'B', 'nv_byrows_pair', 3, @() uniquetol([1.0, 2.0; 1.005, 1.997; 3.0, 4.0], 0.02, 'ByRows', true));
nk_probe('uniquetol', 'B', 'nv_byrows_eq',   1, @() uniquetol([1.0, 2.0; 1.005, 1.997; 3.0, 4.0], 0.02, ByRows=true));
nk_probe('uniquetol', 'B', 'nv_datascale',   1, @() uniquetol([100.0, 101.5, 200.0], 2.0, 'DataScale', 1));
nk_probe('uniquetol', 'B', 'nv_all_idx',     2, @() uniquetol([1.0, 1.01, 2.0], 0.05, 'OutputAllIndices', true));
nk_probe('uniquetol', 'C', 'out2_ia',        2, @() uniquetol([3.0, 1.0, 1.003, 2.998], 0.01));
nk_probe('uniquetol', 'C', 'out3_ia_ic',     3, @() uniquetol([3.0, 1.0, 1.003, 2.998], 0.01));
nk_probe('uniquetol', 'D', 'single_in',      1, @() uniquetol(single([1.0, 1.002, 2.0]), single(0.01)));
nk_probe_err('uniquetol', 'E', 'arg0_err',   1, @() uniquetol());
nk_probe_err('uniquetol', 'E', 'cplx_err',   1, @() uniquetol([1 + 1i, 2]));
nk_probe_err('uniquetol', 'E', 'too_many_out', 4, @() uniquetol([1.0, 2.0]));

nk_probe('union', 'A', 'row_row_out1',       1, @() union([4, 1, 3, 1], [3, 5, 2]));
nk_probe('union', 'B', 'flag_stable',        1, @() union([4, 1, 3, 1], [3, 5, 2], 'stable'));
nk_probe('union', 'B', 'str_upper_STABLE',   1, @() union([4, 1, 3], [3, 5], "STABLE"));
nk_probe('union', 'B', 'rows_out3',          3, @() union([2, 1; 1, 3], [1, 3; 4, 5], 'rows'));
nk_probe('union', 'C', 'out2_ia',            2, @() union([4, 1, 3], [3, 5]));
nk_probe('union', 'C', 'out3_ia_ib',         3, @() union([4, 1, 3, 1], [3, 5, 4]));
nk_probe('union', 'D', 'row_col_mixed',      1, @() union([4, 1], [3; 4; 2]));
nk_probe('union', 'D', 'strings',            1, @() union(["b", "a"], ["c", "a"]));
nk_probe_err('union', 'E', 'bad_flag_err',   1, @() union([1, 2], [2, 3], '__bad__'));
nk_probe_err('union', 'E', 'too_many_out',   4, @() union([1, 2], [2, 3]));

nk_probe('intersect', 'A', 'row_row_out1',   1, @() intersect([4, 1, 3, 1, 7], [3, 5, 4, 2, 3]));
nk_probe('intersect', 'B', 'flag_stable',    1, @() intersect([4, 1, 3, 1, 7], [3, 5, 4, 2], 'stable'));
nk_probe('intersect', 'B', 'rows_out3',      3, @() intersect([2, 1; 9, 9; 1, 3], [1, 3; 2, 1], 'rows'));
nk_probe('intersect', 'C', 'out2_ia',        2, @() intersect([4, 1, 3], [3, 4]));
nk_probe('intersect', 'C', 'out3_ia_ib',     3, @() intersect([4, 1, 3, 1, 7], [3, 5, 4, 2, 3]));
nk_probe('intersect', 'D', 'disjoint_empty', 1, @() intersect([1, 2], [3, 4]));
nk_probe('intersect', 'D', 'strings',        1, @() intersect(["a", "b", "c"], ["c", "a"]));
nk_probe_err('intersect', 'E', 'bad_flag_err', 1, @() intersect([1, 2], [2, 3], '__bad__'));
nk_probe_err('intersect', 'E', 'too_many_out', 4, @() intersect([1, 2], [2, 3]));

nk_probe('setdiff', 'A', 'row_row_out1',     1, @() setdiff([4, 1, 3, 1, 7], [3, 5]));
nk_probe('setdiff', 'B', 'flag_stable',      1, @() setdiff([4, 1, 3, 1, 7], [3, 5], 'stable'));
nk_probe('setdiff', 'B', 'rows_out2',        2, @() setdiff([2, 1; 1, 3; 4, 5], [1, 3], 'rows'));
nk_probe('setdiff', 'C', 'out2_ia',          2, @() setdiff([4, 1, 3, 1, 7], [3, 5]));
nk_probe('setdiff', 'D', 'int32_sets',       1, @() setdiff(int32([5, 3, 1]), int32([3])));
nk_probe('setdiff', 'D', 'strings',          1, @() setdiff(["c", "a", "b"], ["a"]));
nk_probe_err('setdiff', 'E', 'bad_flag_err', 1, @() setdiff([1, 2], [2], '__bad__'));
nk_probe_err('setdiff', 'E', 'out3_illegal', 3, @() setdiff([1, 2, 3], [2]));

nk_probe('setxor', 'A', 'row_row_out1',      1, @() setxor([4, 1, 3, 1], [3, 5, 2]));
nk_probe('setxor', 'B', 'flag_stable',       1, @() setxor([4, 1, 3, 1], [3, 5, 2], 'stable'));
nk_probe('setxor', 'B', 'rows_out3',         3, @() setxor([2, 1; 1, 3], [1, 3; 4, 5], 'rows'));
nk_probe('setxor', 'C', 'out2_ia',           2, @() setxor([4, 1, 3], [3, 5]));
nk_probe('setxor', 'C', 'out3_ia_ib',        3, @() setxor([4, 1, 3, 1], [3, 5, 4]));
nk_probe('setxor', 'D', 'strings',           1, @() setxor(["a", "b"], ["b", "c"]));
nk_probe_err('setxor', 'E', 'bad_flag_err',  1, @() setxor([1, 2], [2, 3], '__bad__'));
nk_probe_err('setxor', 'E', 'too_many_out',  4, @() setxor([1, 2], [2, 3]));
