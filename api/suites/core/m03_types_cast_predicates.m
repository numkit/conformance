% SPDX-License-Identifier: 0BSD
% Clean-room 5-Axis MATLAB R2025b API conformance probes:
% Core 03 — Numeric/Logical Casts, Bit Reinterpretation, Numeric Limits & Type/Value Predicates.

F = nk_api_fixtures();

%% ========================================================================
%% double, single, logical
%% ========================================================================
nk_probe('double', 'A', 'from_single',       1, @() double(F.sng));
nk_probe('double', 'D', 'from_i32',          1, @() double(F.i32));
nk_probe('double', 'D', 'from_logical',      1, @() double(F.log_row));
nk_probe('double', 'D', 'from_char',         1, @() double('ABC'));
nk_probe('double', 'D', 'from_string',       1, @() double(["12.5", "-3", "bad"]));
nk_probe('double', 'D', 'from_cplx_sng',     1, @() double(single(F.cplx)));
nk_probe('double', 'D', 'from_sparse_keep',  1, @() double(F.sp));
nk_probe_err('double', 'E', 'arg0_err',      1, @() double());
nk_probe_err('double', 'E', 'cell_err',      1, @() double({1, 2}));
nk_probe_err('double', 'E', 'too_many_out',  2, @() double(1));

nk_probe('single', 'A', 'from_double',       1, @() single(F.mat));
nk_probe('single', 'D', 'from_i32',          1, @() single(F.i32));
nk_probe('single', 'D', 'from_logical',      1, @() single(F.log_row));
nk_probe('single', 'D', 'from_char',         1, @() single('ABC'));
nk_probe_err('single', 'E', 'from_string_err', 1, @() single(["2.5", "-1.25"]));
nk_probe('single', 'D', 'from_cplx',         1, @() single(F.cplx));
nk_probe_err('single', 'E', 'arg0_err',      1, @() single());
nk_probe('single', 'D', 'sparse_single_r2025b', 1, @() single(F.sp));
nk_probe_err('single', 'E', 'too_many_out',  2, @() single(1));

nk_probe('logical', 'A', 'from_double',      1, @() logical([0, 1, -2.5, Inf]));
nk_probe('logical', 'D', 'from_i32',         1, @() logical(F.i32));
nk_probe('logical', 'D', 'from_char',        1, @() logical(['a', char(0), '0']));
nk_probe('logical', 'D', 'from_sparse',      1, @() logical(F.sp));
nk_probe('logical', 'D', 'empty_03',         1, @() logical(F.e03));
nk_probe_err('logical', 'E', 'nan_err',      1, @() logical(NaN));
nk_probe_err('logical', 'E', 'cplx_err',     1, @() logical(1 + 2i));
nk_probe_err('logical', 'E', 'too_many_out', 2, @() logical(1));

%% ========================================================================
%% Integer Width Constructors (int8..int64, uint8..uint64)
%% ========================================================================
nk_probe('int8', 'A', 'round_sat',           1, @() int8([-200, -2.5, -1.4, 0, 2.5, 200, NaN, Inf, -Inf]));
nk_probe('int8', 'D', 'from_logical',        1, @() int8(F.log_row));
nk_probe_err('int8', 'E', 'sparse_err',      1, @() int8(F.sp));
nk_probe_err('int8', 'E', 'too_many_out',    2, @() int8(1));

nk_probe('int16', 'A', 'round_sat',          1, @() int16([-40000, -2.5, 2.5, 40000, NaN]));
nk_probe('int16', 'D', 'from_single',        1, @() int16(F.sng_row));
nk_probe_err('int16', 'E', 'arg0_err',       1, @() int16());
nk_probe_err('int16', 'E', 'too_many_out',   2, @() int16(1));

nk_probe('int32', 'A', 'round_sat',          1, @() int32([-3.5, -0.5, 0.5, 3.5, NaN, Inf, -Inf]));
nk_probe('int32', 'D', 'from_u8',            1, @() int32(F.u8));
nk_probe_err('int32', 'E', 'cell_err',       1, @() int32({1}));
nk_probe_err('int32', 'E', 'too_many_out',   2, @() int32(1));

nk_probe('int64', 'A', 'large_exact',        1, @() int64([-9007199254740992, -2.5, 2.5, 9007199254740992]));
nk_probe('int64', 'D', 'inf_nan_sat',        1, @() int64([NaN, Inf, -Inf]));
nk_probe_err('int64', 'E', 'arg0_err',       1, @() int64());
nk_probe_err('int64', 'E', 'too_many_out',   2, @() int64(1));

nk_probe('uint8', 'A', 'round_sat',          1, @() uint8([-10, -0.5, 0.5, 2.5, 300, NaN, Inf]));
nk_probe('uint8', 'D', 'from_char',          1, @() uint8('AZ09'));
nk_probe_err('uint8', 'E', 'sparse_err',     1, @() uint8(F.sp));
nk_probe_err('uint8', 'E', 'too_many_out',   2, @() uint8(1));

nk_probe('uint16', 'A', 'round_sat',         1, @() uint16([-5, 2.5, 70000, NaN]));
nk_probe('uint16', 'D', 'from_i16_neg_clamp', 1, @() uint16(F.i16));
nk_probe_err('uint16', 'E', 'arg0_err',      1, @() uint16());
nk_probe_err('uint16', 'E', 'too_many_out',  2, @() uint16(1));

nk_probe('uint32', 'A', 'round_sat',         1, @() uint32([-1, 0.5, 2.5, 5e9, NaN]));
nk_probe('uint32', 'D', 'empty_03',          1, @() uint32(F.e03));
nk_probe_err('uint32', 'E', 'arg0_err',      1, @() uint32());
nk_probe_err('uint32', 'E', 'too_many_out',  2, @() uint32(1));

nk_probe('uint64', 'A', 'round_sat',         1, @() uint64([-5, 0, 2.5, 1e15, NaN]));
nk_probe('uint64', 'D', 'from_logical',      1, @() uint64(F.log_mat));
nk_probe_err('uint64', 'E', 'arg0_err',      1, @() uint64());
nk_probe_err('uint64', 'E', 'too_many_out',  2, @() uint64(1));

%% ========================================================================
%% cast, typecast, swapbytes
%% ========================================================================
nk_probe('cast', 'B', 'cls_int16',           1, @() cast(F.mat, 'int16'));
nk_probe('cast', 'B', 'str_single',          1, @() cast(F.i16, "single"));
nk_probe('cast', 'B', 'cls_uint8_sat',       1, @() cast([-5, 10, 300], 'uint8'));
nk_probe('cast', 'B', 'cls_logical',         1, @() cast([0, 2, -1], 'logical'));
nk_probe('cast', 'B', 'like_sng',            1, @() cast(F.mat, 'like', F.sng));
nk_probe('cast', 'B', 'like_cplx',           1, @() cast([1, 2; 3, 4], 'like', F.cplx));
nk_probe('cast', 'B', 'like_sp',             1, @() cast([1, 0; 0, 2], 'like', F.sp));
nk_probe_err('cast', 'E', 'arg1_err',        1, @() cast(F.mat));
nk_probe_err('cast', 'E', 'bad_cls',         1, @() cast(F.mat, '__bad__'));
nk_probe_err('cast', 'E', 'nan_to_log_err',  1, @() cast(NaN, 'logical'));
nk_probe_err('cast', 'E', 'too_many_out',    2, @() cast(1, 'single'));

nk_probe('typecast', 'A', 'u8_to_u16',       1, @() typecast(uint8([1, 0, 2, 0]), 'uint16'));
nk_probe('typecast', 'B', 'u16_to_str_u8',   1, @() typecast(uint16([258, 772]), "uint8"));
nk_probe('typecast', 'D', 'i16_neg_to_u16',  1, @() typecast(int16(-5), 'uint16'));
nk_probe('typecast', 'D', 'dbl_to_u64',      1, @() typecast(1.5, 'uint64'));
nk_probe('typecast', 'D', 'sng_to_i32',      1, @() typecast(single([1.0, -2.0]), 'int32'));
nk_probe('typecast', 'D', 'empty_u8_to_u32', 1, @() typecast(zeros(1, 0, 'uint8'), 'uint32'));
nk_probe_err('typecast', 'E', 'odd_bytes_err', 1, @() typecast(uint8([1, 2, 3]), 'uint16'));
nk_probe_err('typecast', 'E', 'mat2d_err',   1, @() typecast(uint8([1, 2; 3, 4]), 'uint16'));
nk_probe('typecast', 'D', 'cplx_supported',  1, @() typecast(1 + 2i, 'uint64'));
nk_probe_err('typecast', 'E', 'too_many_out', 2, @() typecast(1.0, 'uint64'));

nk_probe('swapbytes', 'A', 'u16_scalar',     1, @() swapbytes(uint16(4660)));
nk_probe('swapbytes', 'D', 'u32_vec',        1, @() swapbytes(uint32([1, 256])));
nk_probe('swapbytes', 'D', 'i16_signed',     1, @() swapbytes(int16([-1, 258])));
nk_probe('swapbytes', 'D', 'u8_noop',        1, @() swapbytes(uint8([10, 200])));
nk_probe('swapbytes', 'D', 'dbl_roundtrip',  1, @() swapbytes(swapbytes(1.5)));
nk_probe('swapbytes', 'D', 'mat2d_u16',      1, @() swapbytes(reshape(uint16(1:4), 2, 2)));
nk_probe_err('swapbytes', 'E', 'arg0_err',   1, @() swapbytes());
nk_probe_err('swapbytes', 'E', 'logical_err', 1, @() swapbytes(true));
nk_probe('swapbytes', 'D', 'cplx_supported', 1, @() swapbytes(int16(1 + 2i)));
nk_probe_err('swapbytes', 'E', 'too_many_out', 2, @() swapbytes(uint16(1)));

%% ========================================================================
%% Numeric Limits (eps, realmax, realmin, intmax, intmin, flintmax)
%% ========================================================================
nk_probe('eps', 'A', 'arg0_dbl',             1, @() eps());
nk_probe('eps', 'A', 'val_zero_subnorm',     1, @() eps(0.0));
nk_probe('eps', 'A', 'val_array',            1, @() eps(F.row));
nk_probe('eps', 'B', 'cls_single',           1, @() eps('single'));
nk_probe('eps', 'B', 'str_double',           1, @() eps("double"));
nk_probe('eps', 'B', 'like_sng',             1, @() eps('like', F.sng));
nk_probe('eps', 'D', 'inf_nan_vals',         1, @() eps([Inf, -Inf, NaN]));
nk_probe('eps', 'D', 'single_val',           1, @() eps(single(10.0)));
nk_probe('eps', 'D', 'cplx_val',             1, @() eps(3 + 4i));
nk_probe_err('eps', 'E', 'int_cls_err',      1, @() eps('int32'));
nk_probe_err('eps', 'E', 'int_val_err',      1, @() eps(int32(1)));
nk_probe_err('eps', 'E', 'too_many_out',     2, @() eps());

nk_probe('realmax', 'A', 'arg0_dbl',         1, @() realmax());
nk_probe('realmax', 'B', 'cls_single',       1, @() realmax('single'));
nk_probe('realmax', 'B', 'str_double',       1, @() realmax("double"));
nk_probe('realmax', 'B', 'like_sng',         1, @() realmax('like', F.sng));
nk_probe_err('realmax', 'E', 'int_cls_err',  1, @() realmax('int32'));
nk_probe_err('realmax', 'E', 'num_arg_err',  1, @() realmax(1.0));
nk_probe_err('realmax', 'E', 'too_many_out', 2, @() realmax());

nk_probe('realmin', 'A', 'arg0_dbl',         1, @() realmin());
nk_probe('realmin', 'B', 'cls_single',       1, @() realmin('single'));
nk_probe('realmin', 'B', 'str_double',       1, @() realmin("double"));
nk_probe('realmin', 'B', 'like_sng',         1, @() realmin('like', F.sng));
nk_probe_err('realmin', 'E', 'int_cls_err',  1, @() realmin('int32'));
nk_probe_err('realmin', 'E', 'too_many_out', 2, @() realmin());

nk_probe('intmax', 'A', 'arg0_i32',          1, @() intmax());
nk_probe('intmax', 'B', 'all_signed',        1, @() {intmax('int8'), intmax('int16'), intmax('int32'), intmax('int64')});
nk_probe('intmax', 'B', 'all_unsigned',      1, @() {intmax('uint8'), intmax('uint16'), intmax('uint32'), intmax("uint64")});
nk_probe('intmax', 'B', 'like_i16',          1, @() intmax('like', F.i16));
nk_probe('intmax', 'B', 'like_u8',           1, @() intmax('like', F.u8));
nk_probe_err('intmax', 'E', 'dbl_cls_err',   1, @() intmax('double'));
nk_probe_err('intmax', 'E', 'too_many_out',  2, @() intmax());

nk_probe('intmin', 'A', 'arg0_i32',          1, @() intmin());
nk_probe('intmin', 'B', 'all_signed',        1, @() {intmin('int8'), intmin('int16'), intmin('int32'), intmin('int64')});
nk_probe('intmin', 'B', 'all_unsigned',      1, @() {intmin('uint8'), intmin('uint16'), intmin('uint32'), intmin("uint64")});
nk_probe('intmin', 'B', 'like_i16',          1, @() intmin('like', F.i16));
nk_probe_err('intmin', 'E', 'dbl_cls_err',   1, @() intmin('double'));
nk_probe_err('intmin', 'E', 'too_many_out',  2, @() intmin());

nk_probe('flintmax', 'A', 'arg0_dbl',        1, @() flintmax());
nk_probe('flintmax', 'B', 'cls_single',      1, @() flintmax('single'));
nk_probe('flintmax', 'B', 'str_double',      1, @() flintmax("double"));
nk_probe('flintmax', 'B', 'like_sng',        1, @() flintmax('like', F.sng));
nk_probe_err('flintmax', 'E', 'int_cls_err', 1, @() flintmax('int32'));
nk_probe_err('flintmax', 'E', 'too_many_out', 2, @() flintmax());

%% ========================================================================
%% Type Introspection & Class Predicates
%% ========================================================================
nk_probe('class', 'A', 'core_types',         1, @() {class(F.scal), class(F.sng), class(F.i32), class(F.u8), class(F.log_row)});
nk_probe('class', 'D', 'containers_sp',      1, @() {class(F.sp), class(F.chr), class(F.str_arr), class(F.cstr), class(struct('a', 1))});
nk_probe('class', 'D', 'fhandle',            1, @() class(@sin));
nk_probe_err('class', 'E', 'arg0_err',       1, @() class());
nk_probe_err('class', 'E', 'too_many_out',   2, @() class(1));

nk_probe('isa', 'B', 'str_double',           1, @() isa(F.mat, "double"));
nk_probe('isa', 'B', 'cat_numeric',          1, @() [isa(F.mat, 'numeric'), isa(F.i32, 'numeric'), isa(F.log_row, 'numeric')]);
nk_probe('isa', 'B', 'cat_float',            1, @() [isa(F.mat, 'float'), isa(F.sng, 'float'), isa(F.i32, 'float')]);
nk_probe('isa', 'B', 'cat_integer',          1, @() [isa(F.i32, 'integer'), isa(F.u8, 'integer'), isa(F.mat, 'integer')]);
nk_probe('isa', 'D', 'sparse_and_fhandle',   1, @() [isa(F.sp, 'double'), isa(@sin, 'function_handle'), isa(F.str_arr, 'string')]);
nk_probe_err('isa', 'E', 'arg1_err',         1, @() isa(1));
nk_probe_err('isa', 'E', 'non_text_cls_err', 1, @() isa(1, 2));
nk_probe_err('isa', 'E', 'too_many_out',     2, @() isa(1, 'double'));

nk_probe('isnumeric', 'D', 'type_matrix',    1, @() [isnumeric(F.mat), isnumeric(F.sng), isnumeric(F.i32), isnumeric(F.sp), isnumeric(F.log_row), isnumeric(F.chr)]);
nk_probe_err('isnumeric', 'E', 'arg0_err',   1, @() isnumeric());
nk_probe_err('isnumeric', 'E', 'too_many_out', 2, @() isnumeric(1));

nk_probe('isfloat', 'D', 'type_matrix',      1, @() [isfloat(F.mat), isfloat(F.sng), isfloat(F.sp), isfloat(F.i32), isfloat(F.log_row)]);
nk_probe_err('isfloat', 'E', 'arg0_err',     1, @() isfloat());

nk_probe('isinteger', 'D', 'type_matrix',    1, @() [isinteger(F.i32), isinteger(F.u8), isinteger(F.mat), isinteger(F.log_row)]);
nk_probe_err('isinteger', 'E', 'arg0_err',   1, @() isinteger());

nk_probe('islogical', 'D', 'type_matrix',    1, @() [islogical(F.log_row), islogical(sparse(F.log_mat)), islogical(1), islogical(0)]);
nk_probe_err('islogical', 'E', 'arg0_err',   1, @() islogical());

nk_probe('ischar', 'D', 'type_matrix',       1, @() [ischar(F.chr), ischar(''), ischar(F.str_arr), ischar(F.cstr)]);
nk_probe_err('ischar', 'E', 'arg0_err',      1, @() ischar());

nk_probe('isstring', 'D', 'type_matrix',     1, @() [isstring(F.str_arr), isstring(""), isstring(F.chr), isstring(F.cstr)]);
nk_probe_err('isstring', 'E', 'arg0_err',    1, @() isstring());

nk_probe('iscell', 'D', 'type_matrix',       1, @() [iscell(F.cstr), iscell({}), iscell(F.str_arr), iscell(struct())]);
nk_probe_err('iscell', 'E', 'arg0_err',      1, @() iscell());

nk_probe('iscellstr', 'D', 'valid_and_empty', 1, @() [iscellstr(F.cstr), iscellstr({}), iscellstr({'a', ''})]);
nk_probe('iscellstr', 'D', 'non_cellstr',    1, @() [iscellstr({'a', 1}), iscellstr({["a"]}), iscellstr(F.str_arr)]);
nk_probe_err('iscellstr', 'E', 'arg0_err',   1, @() iscellstr());

nk_probe('isstruct', 'D', 'type_matrix',     1, @() [isstruct(struct('a', 1)), isstruct(struct([])), isstruct(F.cstr), isstruct(F.mat)]);
nk_probe_err('isstruct', 'E', 'arg0_err',    1, @() isstruct());

nk_probe('istable', 'D', 'non_tables',       1, @() [istable(F.mat), istable(struct('a', 1)), istable(F.cstr)]);
nk_probe('istable', 'D', 'true_table',       1, @() istable(array2table([1, 2; 3, 4])));
nk_probe_err('istable', 'E', 'arg0_err',     1, @() istable());

nk_probe('iscategorical', 'D', 'non_cat',    1, @() [iscategorical(F.mat), iscategorical(F.str_arr), iscategorical(F.cstr)]);
nk_probe('iscategorical', 'D', 'true_cat',   1, @() iscategorical(categorical({'a', 'b'})));
nk_probe_err('iscategorical', 'E', 'arg0_err', 1, @() iscategorical());

nk_probe('isdatetime', 'D', 'non_dt',        1, @() [isdatetime(F.mat), isdatetime(F.str_arr), isdatetime('2025-01-01')]);
nk_probe('isdatetime', 'D', 'true_dt',       1, @() isdatetime(datetime(2025, 1, 1)));
nk_probe_err('isdatetime', 'E', 'arg0_err',  1, @() isdatetime());

nk_probe('isduration', 'D', 'non_dur',       1, @() [isduration(F.mat), isduration(F.str_arr)]);
nk_probe('isduration', 'D', 'true_dur',      1, @() isduration(hours(2)));
nk_probe_err('isduration', 'E', 'arg0_err',  1, @() isduration());

nk_probe('isobject', 'D', 'primitives_false', 1, @() [isobject(F.mat), isobject(F.chr), isobject(F.cstr), isobject(struct('a', 1)), isobject(@sin)]);
nk_probe('isobject', 'D', 'mcos_true',       1, @() [isobject(F.str_arr), isobject(MException('nk:t', 'm'))]);
nk_probe_err('isobject', 'E', 'arg0_err',    1, @() isobject());

%% ========================================================================
%% Representation & IEEE-754 / Missingness Predicates
%% ========================================================================
nk_probe('isreal', 'A', 'real_vs_cplx',      1, @() [isreal(F.mat), isreal(F.cplx)]);
nk_probe('isreal', 'D', 'zero_imag_alloc',   1, @() isreal(complex(3.0, 0.0)));
nk_probe('isreal', 'D', 'types_sweep',       1, @() [isreal(F.i32), isreal(F.log_row), isreal(F.chr), isreal(F.sp), isreal(F.str_arr)]);
nk_probe_err('isreal', 'E', 'arg0_err',      1, @() isreal());
nk_probe_err('isreal', 'E', 'too_many_out',  2, @() isreal(1));

nk_probe('issparse', 'A', 'sp_vs_full',      1, @() [issparse(F.sp), issparse(full(F.sp)), issparse(F.mat)]);
nk_probe('issparse', 'D', 'sp_logical',      1, @() issparse(sparse(F.log_mat)));
nk_probe_err('issparse', 'E', 'arg0_err',    1, @() issparse());
nk_probe_err('issparse', 'E', 'too_many_out', 2, @() issparse(F.sp));

nk_probe('isnan', 'A', 'inf_vec',            1, @() isnan(F.inf_vec));
nk_probe('isnan', 'D', 'nan_mat',            1, @() isnan(F.nan_mat));
nk_probe('isnan', 'D', 'cplx_imag_nan',      1, @() [isnan(1 + 2i), isnan(complex(1, NaN))]);
nk_probe('isnan', 'D', 'int_and_log',        1, @() [any(isnan(F.i32(:))), any(isnan(F.log_row))]);
nk_probe('isnan', 'D', 'sparse_nan',         1, @() isnan(sparse([1, 2], [1, 2], [3.0, NaN], 2, 2)));
nk_probe_err('isnan', 'E', 'cell_err',       1, @() isnan({1}));
nk_probe_err('isnan', 'E', 'too_many_out',   2, @() isnan(NaN));

nk_probe('isinf', 'A', 'inf_vec',            1, @() isinf(F.inf_vec));
nk_probe('isinf', 'D', 'cplx_inf',           1, @() [isinf(complex(Inf, 0)), isinf(complex(1, -Inf)), isinf(complex(1, NaN))]);
nk_probe('isinf', 'D', 'int_false',          1, @() isinf(F.i32));
nk_probe('isinf', 'D', 'sparse_inf',         1, @() isinf(sparse([1, 2], [1, 2], [Inf, 2.0], 2, 2)));
nk_probe_err('isinf', 'E', 'cell_err',       1, @() isinf({1}));
nk_probe_err('isinf', 'E', 'too_many_out',   2, @() isinf(Inf));

nk_probe('isfinite', 'A', 'inf_vec',         1, @() isfinite(F.inf_vec));
nk_probe('isfinite', 'D', 'cplx_vals',       1, @() [isfinite(1 + 2i), isfinite(complex(1, NaN)), isfinite(complex(Inf, 1))]);
nk_probe('isfinite', 'D', 'int_true',        1, @() isfinite(F.i32));
nk_probe('isfinite', 'D', 'sparse_full_out', 1, @() isfinite(F.sp(1:2, 1:2)));
nk_probe_err('isfinite', 'E', 'cell_err',    1, @() isfinite({1}));
nk_probe_err('isfinite', 'E', 'too_many_out', 2, @() isfinite(1));

nk_probe('ismissing', 'A', 'nan_row',        1, @() ismissing(F.nan_row));
nk_probe('ismissing', 'A', 'custom_num_ind', 1, @() ismissing([1, -99, 3, NaN], -99));
nk_probe('ismissing', 'A', 'custom_str_ind', 1, @() ismissing(["a", "NA", "b", ""], "NA"));
nk_probe('ismissing', 'D', 'str_miss_arr',   1, @() ismissing(F.str_miss));
nk_probe('ismissing', 'D', 'cellstr_empty',  1, @() ismissing({'pear', '', 'apple'}));
nk_probe_err('ismissing', 'E', 'arg0_err',   1, @() ismissing());
nk_probe_err('ismissing', 'E', 'too_many_out', 2, @() ismissing(F.nan_row));

nk_probe('anynan', 'A', 'clean_vs_nan',      1, @() [anynan(F.mat), anynan(F.nan_row), anynan([Inf, -Inf, 1])]);
nk_probe('anynan', 'D', 'empty_cplx_int',    1, @() [anynan(F.e00), anynan(complex(1, NaN)), anynan(F.i32)]);
nk_probe_err('anynan', 'E', 'arg0_err',      1, @() anynan());
nk_probe_err('anynan', 'E', 'too_many_out',  2, @() anynan(F.mat));

nk_probe('anymissing', 'A', 'num_and_str',   1, @() [anymissing(F.mat), anymissing(F.nan_row), anymissing(F.str_miss), anymissing(F.str_arr)]);
nk_probe('anymissing', 'D', 'empty_cellstr', 1, @() [anymissing(F.e00), anymissing({'a', ''}), anymissing(F.cstr)]);
nk_probe_err('anymissing', 'E', 'arg0_err',  1, @() anymissing());
nk_probe_err('anymissing', 'E', 'too_many_out', 2, @() anymissing(F.mat));

nk_probe('allfinite', 'A', 'cases',          1, @() [allfinite(F.mat), allfinite(F.nan_row), allfinite(F.inf_vec), allfinite([1, -Inf])]);
nk_probe('allfinite', 'D', 'empty_int_cplx', 1, @() [allfinite(F.e00), allfinite(F.i32), allfinite(complex(1, Inf)), allfinite(F.cplx)]);
nk_probe_err('allfinite', 'E', 'cell_err',   1, @() allfinite({1}));
nk_probe_err('allfinite', 'E', 'too_many_out', 2, @() allfinite(F.mat));
