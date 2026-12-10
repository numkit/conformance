% SPDX-License-Identifier: 0BSD
% Clean-room 5-Axis MATLAB R2025b API conformance probes:
% Core 21 -- Deepening 61 shallow functions across Axes A, B, C, D, and E.
% All probe_ids are prefixed with 'ext_' to guarantee zero collisions with m01..m18.

F = nk_api_fixtures();

%% ========================================================================
%% 1. Constructors: Inf, NaN
%% ========================================================================
nk_probe('Inf', 'A', 'ext_arg0_sq_3d',      1, @() {Inf(), Inf(3), Inf([2, 3, 2])});
nk_probe('Inf', 'B', 'ext_str_and_likes',   1, @() {Inf(2, 3, "single"), Inf(2, 2, 'like', F.sng), Inf(2, 2, 'like', F.cplx), Inf(2, 2, 'like', F.sp)});
nk_probe('Inf', 'D', 'ext_empty_and_neg',   1, @() {Inf(0, 3), -Inf(2, 1)});
nk_probe_err('Inf', 'E', 'ext_err_int32',   1, @() Inf(2, 'int32'));
nk_probe_err('Inf', 'E', 'ext_err_nout2',   2, @() Inf(2));

nk_probe('NaN', 'A', 'ext_arg0_sq_3d',      1, @() {NaN(), NaN(3), NaN([2, 3, 2])});
nk_probe('NaN', 'B', 'ext_str_and_likes',   1, @() {NaN(2, 3, "single"), NaN(2, 2, 'like', F.sng), NaN(2, 2, 'like', F.cplx), NaN(2, 2, 'like', F.sp)});
nk_probe('NaN', 'D', 'ext_empty_03',        1, @() NaN(0, 3));
nk_probe_err('NaN', 'E', 'ext_err_int32',   1, @() NaN(2, 'int32'));
nk_probe_err('NaN', 'E', 'ext_err_nout2',   2, @() NaN(2));

%% ========================================================================
%% 2. Degree & Hyperbolic Trigonometry (10 functions)
%% ========================================================================
M_t = F.mat * 0.1;
S_u = single([-0.75, -0.25, 0.0; 0.25, 0.5, 0.75]);
S_d = single([-60, -30, 15; 30, 45, 75]);
S_h = single([-1.5, -0.5, 0.25; 0.5, 1.0, 2.0]);

nk_probe('acosd', 'A', 'ext_mat_scaled',    1, @() acosd(M_t), 1e-10);
nk_probe('acosd', 'D', 'ext_sng_2x3',       1, @() acosd(S_u), 1e-4);
nk_probe('acosd', 'D', 'ext_cplx_and_oob',  1, @() {acosd(0.5 + 0.25i), acosd(1.5), acosd(F.e03)}, 1e-10);
nk_probe_err('acosd', 'E', 'ext_err_nout2', 2, @() acosd(0.5));

nk_probe('acot', 'A', 'ext_mat_scaled',     1, @() acot(M_t), 1e-10);
nk_probe('acot', 'D', 'ext_sng_2x3',        1, @() acot(S_h), 1e-5);
nk_probe('acot', 'D', 'ext_cplx_and_empty', 1, @() {acot(1.0 + 0.5i), acot(F.e03)}, 1e-10);
nk_probe_err('acot', 'E', 'ext_err_nout2',  2, @() acot(1.0));

nk_probe('asind', 'A', 'ext_mat_scaled',    1, @() asind(M_t), 1e-10);
nk_probe('asind', 'D', 'ext_sng_2x3',       1, @() asind(S_u), 1e-4);
nk_probe('asind', 'D', 'ext_cplx_and_oob',  1, @() {asind(0.5 - 0.25i), asind(1.5), asind(F.e03)}, 1e-10);
nk_probe_err('asind', 'E', 'ext_err_nout2', 2, @() asind(0.5));

nk_probe('atand', 'A', 'ext_mat_scaled',    1, @() atand(M_t), 1e-10);
nk_probe('atand', 'D', 'ext_sng_2x3',       1, @() atand(S_h), 1e-4);
nk_probe('atand', 'D', 'ext_cplx_and_inf',  1, @() {atand(0.5 + 0.25i), atand([-Inf, Inf]), atand(F.e03)}, 1e-10);
nk_probe_err('atand', 'E', 'ext_err_nout2', 2, @() atand(1.0));

nk_probe('cotd', 'A', 'ext_mat_scaled',     1, @() cotd(M_t), 1e-9);
nk_probe('cotd', 'D', 'ext_sng_and_empty',  1, @() {cotd(S_d), cotd(F.e03)}, 1e-5);
nk_probe_err('cotd', 'E', 'ext_err_0args',  1, @() cotd());
nk_probe_err('cotd', 'E', 'ext_err_nout2',  2, @() cotd(45));

nk_probe('coth', 'A', 'ext_mat_scaled',     1, @() coth(M_t), 1e-10);
nk_probe('coth', 'D', 'ext_sng_2x3',        1, @() coth(S_h), 1e-5);
nk_probe('coth', 'D', 'ext_cplx_and_empty', 1, @() {coth(0.5 + 0.5i), coth(F.e03)}, 1e-10);
nk_probe_err('coth', 'E', 'ext_err_nout2',  2, @() coth(1.0));

nk_probe('cscd', 'A', 'ext_mat_scaled',     1, @() cscd(M_t), 1e-9);
nk_probe('cscd', 'D', 'ext_sng_2x3',        1, @() cscd(S_d), 1e-5);
nk_probe('cscd', 'D', 'ext_cplx_and_empty', 1, @() {cscd(30 + 5i), cscd(F.e03)}, 1e-10);
nk_probe_err('cscd', 'E', 'ext_err_nout2',  2, @() cscd(30));

nk_probe('csch', 'A', 'ext_mat_scaled',     1, @() csch(M_t), 1e-10);
nk_probe('csch', 'D', 'ext_sng_2x3',        1, @() csch(S_h), 1e-5);
nk_probe('csch', 'D', 'ext_cplx_and_empty', 1, @() {csch(0.5 + 0.5i), csch(F.e03)}, 1e-10);
nk_probe_err('csch', 'E', 'ext_err_nout2',  2, @() csch(1.0));

nk_probe('secd', 'A', 'ext_mat_scaled',     1, @() secd(M_t), 1e-10);
nk_probe('secd', 'D', 'ext_sng_2x3',        1, @() secd(S_d), 1e-5);
nk_probe('secd', 'D', 'ext_cplx_and_empty', 1, @() {secd(30 + 5i), secd(F.e03)}, 1e-10);
nk_probe_err('secd', 'E', 'ext_err_nout2',  2, @() secd(60));

nk_probe('sech', 'A', 'ext_mat_scaled',     1, @() sech(M_t), 1e-10);
nk_probe('sech', 'D', 'ext_sng_2x3',        1, @() sech(S_h), 1e-5);
nk_probe('sech', 'D', 'ext_cplx_and_empty', 1, @() {sech(0.5 + 0.5i), sech(F.e03)}, 1e-10);
nk_probe_err('sech', 'E', 'ext_err_nout2',  2, @() sech(1.0));

%% ========================================================================
%% 3. Special Functions: betaln, erfc, erfcinv, erfcx
%% ========================================================================
nk_probe('betaln', 'A', 'ext_mat_scal_bcast',   1, @() {betaln(abs(F.mat) + 0.5, 2.0), betaln(1.5, abs(F.mat) + 0.25)}, 1e-10);
nk_probe('betaln', 'D', 'ext_sng_and_empty03',  1, @() {betaln(single([0.5, 1.5; 2.5, 4.0]), single(2.0)), betaln(F.e03, F.e03)}, 1e-5);
nk_probe('betaln', 'D', 'ext_bounds_zero_large',1, @() [betaln(0.0, 2.0), betaln(1.0, 1.0), betaln(100.0, 200.0), betaln(NaN, 2.0)], 1e-10);
nk_probe_err('betaln', 'E', 'ext_err_cplx',     1, @() betaln(1.0 + 1.0i, 2.0));
nk_probe_err('betaln', 'E', 'ext_err_nout2',    2, @() betaln(1.0, 2.0));

nk_probe('erfc', 'A', 'ext_mat2d',              1, @() erfc(M_t), 1e-10);
nk_probe('erfc', 'D', 'ext_sng_and_empty03',    1, @() {erfc(single([-1.0, 0.0, 0.5; 1.0, 2.0, -0.5])), erfc(F.e03)}, 1e-5);
nk_probe('erfc', 'D', 'ext_bounds_inf_nan',     1, @() erfc([-Inf, 0.0, 1.0, Inf, NaN]), 1e-10);
nk_probe_err('erfc', 'E', 'ext_err_cplx',       1, @() erfc(1.0 + 1.0i));
nk_probe_err('erfc', 'E', 'ext_err_nout2',      2, @() erfc(0.5));

nk_probe('erfcinv', 'D', 'ext_sng_and_empty03', 1, @() {erfcinv(single([0.25, 0.5, 1.0, 1.75])), erfcinv(F.e03)}, 1e-5);
nk_probe('erfcinv', 'D', 'ext_bounds_oob_nan',  1, @() erfcinv([-0.5, 0.0, 1.0, 2.0, 3.0, NaN]), 1e-10);
nk_probe_err('erfcinv', 'E', 'ext_err_cplx',    1, @() erfcinv(0.5 + 0.5i));
nk_probe_err('erfcinv', 'E', 'ext_err_0args',   1, @() erfcinv());
nk_probe_err('erfcinv', 'E', 'ext_err_nout2',   2, @() erfcinv(0.5));

nk_probe('erfcx', 'A', 'ext_mat2d',             1, @() erfcx(M_t), 1e-10);
nk_probe('erfcx', 'D', 'ext_sng_and_empty03',   1, @() {erfcx(single([-0.5, 0.0, 1.0, 4.0])), erfcx(F.e03)}, 1e-5);
nk_probe('erfcx', 'D', 'ext_bounds_inf_nan',    1, @() erfcx([-Inf, 0.0, 1.0, Inf, NaN]), 1e-10);
nk_probe_err('erfcx', 'E', 'ext_err_0args',     1, @() erfcx());
nk_probe_err('erfcx', 'E', 'ext_err_nout2',     2, @() erfcx(1.0));

%% ========================================================================
%% 4. Type & State Predicates (11 functions)
%% ========================================================================
T_p = table([1; 2], ["a"; "b"], 'VariableNames', {'n', 's'});
C_u = categorical({'a', 'b', 'a'});
C_o = categorical([1, 2], [1, 2], {'lo', 'hi'}, 'Ordinal', true);
C_p = categorical({'x', 'y'}, 'Protected', true);

nk_probe('iscell', 'A', 'ext_shapes_and_empty03', 1, @() [iscell({1}), iscell(cell(2, 3, 2)), iscell(cell(0, 3))]);
nk_probe('iscell', 'D', 'ext_cross_containers',   1, @() [iscell(F.cstr), iscell(F.sng), iscell(F.i16), iscell(F.sp), iscell(T_p), iscell(C_o)]);
nk_probe_err('iscell', 'E', 'ext_err_2args',      1, @() iscell({1}, {2}));
nk_probe_err('iscell', 'E', 'ext_err_nout2',      2, @() iscell({1}));

nk_probe('ischar', 'A', 'ext_mat2d_and_empty03',  1, @() [ischar(F.chr2d), ischar(char.empty(0, 3)), ischar('x')]);
nk_probe('ischar', 'D', 'ext_str_cell_cat_num',   1, @() [ischar("x"), ischar({'x'}), ischar(uint8('x')), ischar(C_u), ischar(T_p), ischar(F.sng)]);
nk_probe_err('ischar', 'E', 'ext_err_2args',      1, @() ischar('a', 'b'));
nk_probe_err('ischar', 'E', 'ext_err_nout2',      2, @() ischar('a'));

nk_probe('isfloat', 'A', 'ext_sng_cplx_empty03',  1, @() [isfloat(F.sng), isfloat(F.cplx), isfloat(single(F.e03)), isfloat(F.e03)]);
nk_probe('isfloat', 'D', 'ext_sp_int_tbl_cat',    1, @() [isfloat(F.sp), isfloat(sparse(F.log_mat)), isfloat(F.i16), isfloat(T_p), isfloat(C_o), isfloat("1.5")]);
nk_probe_err('isfloat', 'E', 'ext_err_2args',     1, @() isfloat(1.0, 2.0));
nk_probe_err('isfloat', 'E', 'ext_err_nout2',     2, @() isfloat(1.0));

nk_probe('isinteger', 'A', 'ext_all8_int_types',  1, @() [isinteger(int8(1)), isinteger(uint8(1)), isinteger(F.i16), isinteger(uint16(1)), isinteger(F.i32), isinteger(uint32(1)), isinteger(int64(1)), isinteger(uint64(1))]);
nk_probe('isinteger', 'D', 'ext_empty03_and_non', 1, @() [isinteger(int16.empty(0, 3)), isinteger(3.0), isinteger(single(3)), isinteger(F.sp), isinteger(true), isinteger(T_p), isinteger(C_o)]);
nk_probe_err('isinteger', 'E', 'ext_err_2args',   1, @() isinteger(int32(1), int32(2)));
nk_probe_err('isinteger', 'E', 'ext_err_nout2',   2, @() isinteger(int32(1)));

nk_probe('islogical', 'A', 'ext_sp_and_empty03',  1, @() [islogical(true), islogical(false(0, 3)), islogical(sparse(F.log_mat))]);
nk_probe('islogical', 'D', 'ext_num_cat_tbl_str', 1, @() [islogical(F.sng), islogical(F.i16), islogical(F.sp), islogical(T_p), islogical(C_o), islogical("true")]);
nk_probe_err('islogical', 'E', 'ext_err_2args',   1, @() islogical(true, false));
nk_probe_err('islogical', 'E', 'ext_err_nout2',   2, @() islogical(true));

nk_probe('isstring', 'A', 'ext_miss_and_empty03', 1, @() [isstring("ok"), isstring(string(NaN)), isstring(string.empty(0, 3))]);
nk_probe('isstring', 'D', 'ext_chr_cell_cat_tbl', 1, @() [isstring('ok'), isstring({'ok'}), isstring(C_u), isstring(T_p), isstring(F.sng), isstring(F.i16)]);
nk_probe_err('isstring', 'E', 'ext_err_2args',    1, @() isstring("a", "b"));
nk_probe_err('isstring', 'E', 'ext_err_nout2',    2, @() isstring("a"));

nk_probe('isstruct', 'A', 'ext_arr_and_empty03',  1, @() [isstruct(struct('x', {1, 2; 3, 4})), isstruct(struct('a', cell(0, 3)))]);
nk_probe('isstruct', 'D', 'ext_tbl_cat_me_num',   1, @() [isstruct(T_p), isstruct(C_o), isstruct(MException('a:b', 'm')), isstruct(F.sng), isstruct(F.cstr)]);
nk_probe_err('isstruct', 'E', 'ext_err_2args',    1, @() isstruct(struct(), struct()));
nk_probe_err('isstruct', 'E', 'ext_err_nout2',    2, @() isstruct(struct()));

nk_probe('isordinal', 'A', 'ext_mat2d_and_empty03', 1, @() [isordinal(categorical(["a", "b"; "b", "a"], 'Ordinal', true)), isordinal(categorical.empty(0, 3)), isordinal(categorical(zeros(0, 3), [1, 2], {'lo', 'hi'}, 'Ordinal', true))]);
nk_probe('isordinal', 'B', 'ext_ord_vs_prot_only',  1, @() [isordinal(C_o), isordinal(C_p), isordinal(C_u)]);
nk_probe('isordinal', 'D', 'ext_non_cat_false',     1, @() [isordinal(F.sng), isordinal(F.i16), isordinal(F.sp), isordinal(T_p), isordinal("lo")]);
nk_probe('isordinal', 'A', 'ext_0args_false',       1, @() isordinal());
nk_probe_err('isordinal', 'E', 'ext_err_nout2',     2, @() isordinal(C_o));

nk_probe('isprotected', 'A', 'ext_mat2d_and_empty03', 1, @() [isprotected(categorical(["x", "y"; "y", "x"], 'Protected', true)), isprotected(categorical.empty(0, 3)), isprotected(categorical(cell(0, 3), {'x', 'y'}, 'Protected', true))]);
nk_probe('isprotected', 'B', 'ext_ord_and_nv_eq',     1, @() [isprotected(categorical([1, 2], [1, 2], {'a', 'b'}, Ordinal=true)), isprotected(categorical({'a', 'b'}, Protected=false))]);
nk_probe_err('isprotected', 'E', 'ext_err_non_cat',   1, @() isprotected(F.sng));
nk_probe_err('isprotected', 'E', 'ext_err_0args',     1, @() isprotected());

nk_probe('iskeyword', 'A', 'ext_list_membership',   1, @() {iscell(iskeyword()), ismember('spmd', iskeyword()), ismember('parfor', iskeyword()), ismember('notakw', iskeyword())});
nk_probe('iskeyword', 'D', 'ext_str_scalar_case',   1, @() [iskeyword("for"), iskeyword("FOR"), iskeyword(""), iskeyword('end')]);
nk_probe_err('iskeyword', 'E', 'ext_err_2args',     1, @() iskeyword('for', 'if'));
nk_probe_err('iskeyword', 'E', 'ext_err_nout2',     2, @() iskeyword('for'));

nk_probe('isvarname', 'B', 'ext_namelengthmax_bnd', 1, @() [isvarname(repmat('a', 1, namelengthmax())), isvarname(repmat('a', 1, namelengthmax() + 1))]);
nk_probe('isvarname', 'D', 'ext_str_scalar_cases',  1, @() [isvarname("my_Var_1"), isvarname("while"), isvarname("_bad"), isvarname("a.b"), isvarname("")]);
nk_probe_err('isvarname', 'E', 'ext_err_0args',     1, @() isvarname());
nk_probe_err('isvarname', 'E', 'ext_err_nout2',     2, @() isvarname('x'));

%% ========================================================================
%% 5. Relational Operators: le, ge
%% ========================================================================
nk_probe('le', 'A', 'ext_bcast_3x1_1x4',     1, @() le([1; 3; 5], [0, 3, 4, 6]));
nk_probe('le', 'D', 'ext_nan_inf_signed0',   1, @() [le(NaN, NaN), le(NaN, Inf), le(-Inf, -Inf), le(0.0, -0.0)]);
nk_probe('le', 'D', 'ext_str_and_char_code', 1, @() {le(["apple", "banana", "pear"], "banana"), le('abc', 98), le(F.e03, 1)});
nk_probe_err('le', 'E', 'ext_err_incompat',  1, @() le(ones(2, 3), ones(4, 2)));
nk_probe_err('le', 'E', 'ext_err_nout2',     2, @() le(1, 2));

nk_probe('ge', 'A', 'ext_bcast_3x1_1x4',     1, @() ge([1; 3; 5], [0, 3, 4, 6]));
nk_probe('ge', 'D', 'ext_nan_inf_signed0',   1, @() [ge(NaN, NaN), ge(Inf, NaN), ge(Inf, Inf), ge(-0.0, 0.0)]);
nk_probe('ge', 'D', 'ext_str_and_char_code', 1, @() {ge(["apple", "banana", "pear"], "banana"), ge('abc', 98), ge(F.e03, 1)});
nk_probe_err('ge', 'E', 'ext_err_incompat',  1, @() ge(ones(2, 3), ones(4, 2)));
nk_probe_err('ge', 'E', 'ext_err_nout2',     2, @() ge(2, 1));

%% ========================================================================
%% 6. Validation Functions (9 functions)
%% ========================================================================
nk_probe('mustBeFinite', 'D', 'ext_sng_sp_log',      0, @() h_run_all({@() mustBeFinite(F.sng), @() mustBeFinite(F.sp), @() mustBeFinite(F.log_row)}));
nk_probe('mustBeFinite', 'D', 'ext_vacuous_empty03', 0, @() mustBeFinite(F.e03));
nk_probe_err('mustBeFinite', 'E', 'ext_err_sp_nan',  0, @() mustBeFinite(sparse([1.0, NaN])));
nk_probe_err('mustBeFinite', 'E', 'ext_err_nout1',   1, @() mustBeFinite(1.0));

nk_probe('mustBeInteger', 'D', 'ext_sng_sp_log',      0, @() h_run_all({@() mustBeInteger(single([-3, 0, 4])), @() mustBeInteger(sparse([0, -2; 5, 0])), @() mustBeInteger(F.log_row)}));
nk_probe('mustBeInteger', 'D', 'ext_vacuous_empty03', 0, @() mustBeInteger(F.e03));
nk_probe_err('mustBeInteger', 'E', 'ext_err_inf',     0, @() mustBeInteger(Inf));
nk_probe_err('mustBeInteger', 'E', 'ext_err_nout1',   1, @() mustBeInteger(2));

nk_probe('mustBeMember', 'A', 'ext_num_and_sng',      0, @() h_run_all({@() mustBeMember([10, 30; 20, 10], [10, 20, 30, 40]), @() mustBeMember(single([1.5, 2.5]), [1.5, 2.5, 3.5])}));
nk_probe('mustBeMember', 'D', 'ext_str_and_empty03',  0, @() h_run_all({@() mustBeMember(["a", "c"], ["a", "b", "c"]), @() mustBeMember(F.e03, [1, 2])}));
nk_probe_err('mustBeMember', 'E', 'ext_err_num_miss', 0, @() mustBeMember([1, 99], [1, 2, 3]));
nk_probe_err('mustBeMember', 'E', 'ext_err_nout1',    1, @() mustBeMember(1, [1, 2]));

nk_probe('mustBeNonempty', 'D', 'ext_sng_sp_str_log',  0, @() h_run_all({@() mustBeNonempty(F.sng), @() mustBeNonempty(sparse(1, 1, 0)), @() mustBeNonempty(""), @() mustBeNonempty(false)}));
nk_probe_err('mustBeNonempty', 'E', 'ext_err_empty03', 0, @() mustBeNonempty(F.e03));
nk_probe_err('mustBeNonempty', 'E', 'ext_err_empty_ch',0, @() mustBeNonempty(''));
nk_probe_err('mustBeNonempty', 'E', 'ext_err_nout1',   1, @() mustBeNonempty(1));

nk_probe('mustBeNonnegative', 'D', 'ext_sng_sp_log',      0, @() h_run_all({@() mustBeNonnegative(single([0, 2.5])), @() mustBeNonnegative(abs(F.sp)), @() mustBeNonnegative(F.log_row)}));
nk_probe('mustBeNonnegative', 'D', 'ext_vacuous_empty03', 0, @() mustBeNonnegative(F.e03));
nk_probe_err('mustBeNonnegative', 'E', 'ext_err_nan',     0, @() mustBeNonnegative([0, NaN]));
nk_probe_err('mustBeNonnegative', 'E', 'ext_err_nout1',   1, @() mustBeNonnegative(0));

nk_probe('mustBeNumeric', 'D', 'ext_sng_sp_cplx_empty', 0, @() h_run_all({@() mustBeNumeric(F.sng), @() mustBeNumeric(F.sp), @() mustBeNumeric(F.cplx), @() mustBeNumeric(F.e03)}));
nk_probe_err('mustBeNumeric', 'E', 'ext_err_logical',   0, @() mustBeNumeric(true));
nk_probe_err('mustBeNumeric', 'E', 'ext_err_string',    0, @() mustBeNumeric("123"));
nk_probe_err('mustBeNumeric', 'E', 'ext_err_nout1',     1, @() mustBeNumeric(1.0));

nk_probe('mustBePositive', 'D', 'ext_sng_sp_log_true', 0, @() h_run_all({@() mustBePositive(single([0.25, 4.0])), @() mustBePositive(sparse([1.0, 2.0; 3.0, 4.0])), @() mustBePositive(true)}));
nk_probe('mustBePositive', 'D', 'ext_vacuous_empty03', 0, @() mustBePositive(F.e03));
nk_probe_err('mustBePositive', 'E', 'ext_err_sp_zero', 0, @() mustBePositive(abs(F.sp)));
nk_probe_err('mustBePositive', 'E', 'ext_err_nout1',   1, @() mustBePositive(1));

nk_probe('mustBeReal', 'D', 'ext_sng_sp_log_empty',    0, @() h_run_all({@() mustBeReal(F.sng), @() mustBeReal(F.sp), @() mustBeReal(F.log_mat), @() mustBeReal(F.e03)}));
nk_probe_err('mustBeReal', 'E', 'ext_err_zero_imag',   0, @() mustBeReal(complex(3.0, 0.0)));
nk_probe_err('mustBeReal', 'E', 'ext_err_sp_cplx',     0, @() mustBeReal(sparse(1.0 + 2.0i)));
nk_probe_err('mustBeReal', 'E', 'ext_err_nout1',       1, @() mustBeReal(1.0));

nk_probe('validatestring', 'A', 'ext_3_4_5_arg_overloads', 1, @() {validatestring('all', {'all', 'none'}, 'myfn'), validatestring('non', {'all', 'none'}, 'myfn', 'mode'), validatestring('all', {'all', 'none'}, 'myfn', 'mode', 2)});
nk_probe('validatestring', 'D', 'ext_str_in_and_str_set',  1, @() {validatestring("OMIT", ["includenan", "omitnan", "all"]), validatestring("ALL", {'all', 'allfinite'})});
nk_probe_err('validatestring', 'E', 'ext_err_nomatch_5arg',1, @() validatestring('xyz', {'all', 'none'}, 'myfn', 'mode', 2));
nk_probe_err('validatestring', 'E', 'ext_err_nout2',       2, @() validatestring('all', {'all', 'none'}));

%% ========================================================================
%% 7. Legacy & Modern Date/Time: calendar, datestr, etime, hour, minute, year
%% ========================================================================
dt_m2d = reshape(datetime(2025, [1, 4, 8, 12], [5, 10, 20, 31], [0, 7, 14, 23], [0, 15, 35, 59], 0), 2, 2);

nk_probe('calendar', 'A', 'ext_ym_dec2025',    1, @() calendar(2025, 12));
nk_probe('calendar', 'A', 'ext_datenum_1arg',  1, @() calendar(datenum(2024, 2, 10)));
nk_probe('calendar', 'D', 'ext_dt_and_0arg_sz',1, @() {calendar(datetime(2025, 12, 15)), size(calendar())});
nk_probe_err('calendar', 'E', 'ext_err_nout2', 2, @() calendar(2025, 12));

nk_probe('datestr', 'B', 'ext_numfmt29_local', 1, @() {datestr(datenum(2026, 3, 15, 6, 15, 30), 29), datestr(datenum(2026, 3, 15, 6, 15, 30), 29, 'local'), datestr(datenum(2026, 3, 15, 6, 15, 30), 30)});
nk_probe('datestr', 'D', 'ext_multi_row_dt',   1, @() {datestr([2025, 1, 5, 0, 0, 0; 2026, 12, 31, 0, 0, 0], 29), datestr(datetime(2025, 7, 4, 14, 5, 9), 31)});
nk_probe_err('datestr', 'E', 'ext_err_0args',  1, @() datestr());
nk_probe_err('datestr', 'E', 'ext_err_nout2',  2, @() datestr(datenum(2026, 1, 1), 29));

nk_probe('etime', 'A', 'ext_mat_2x6_rows',     1, @() etime([2024, 3, 1, 0, 0, 0; 2025, 6, 1, 1, 0, 0], [2024, 2, 28, 0, 0, 0; 2025, 6, 1, 2, 30, 0]));
nk_probe('etime', 'D', 'ext_fractional_sec',   1, @() etime([2026, 1, 1, 0, 0, 2.75], [2026, 1, 1, 0, 0, 1.25]));
nk_probe_err('etime', 'E', 'ext_err_single',   1, @() etime(single([2026, 5, 1, 1, 0, 10]), single([2026, 5, 1, 1, 0, 0])));
nk_probe_err('etime', 'E', 'ext_err_1arg',     1, @() etime([2026, 1, 1, 0, 0, 0]));
nk_probe_err('etime', 'E', 'ext_err_nout2',    2, @() etime([2026, 1, 1, 0, 0, 5], [2026, 1, 1, 0, 0, 0]));

nk_probe('hour', 'A', 'ext_dt_mat2d',          1, @() hour(dt_m2d));
nk_probe('hour', 'D', 'ext_iso_str_and_dnum',  1, @() [hour('2026-05-19 14:35:10'), hour(datenum(2026, 5, 19, 9, 45, 0))]);
nk_probe('hour', 'D', 'ext_empty_and_nat',     1, @() {hour(datetime.empty(0, 3)), hour(NaT)});
nk_probe_err('hour', 'E', 'ext_err_0args',     1, @() hour());
nk_probe_err('hour', 'E', 'ext_err_nout2',     2, @() hour(dt_m2d));

nk_probe('minute', 'A', 'ext_dt_mat2d',        1, @() minute(dt_m2d));
nk_probe('minute', 'D', 'ext_iso_str_and_dnum',1, @() [minute('2026-05-19 14:35:10'), minute(datenum(2026, 5, 19, 9, 45, 0))]);
nk_probe('minute', 'D', 'ext_empty_and_nat',   1, @() {minute(datetime.empty(0, 3)), minute(NaT)});
nk_probe_err('minute', 'E', 'ext_err_0args',   1, @() minute());
nk_probe_err('minute', 'E', 'ext_err_nout2',   2, @() minute(dt_m2d));

nk_probe('year', 'A', 'ext_dt_mat2d',          1, @() year(dt_m2d));
nk_probe('year', 'B', 'ext_iso_vs_gregorian',  1, @() [year(datetime(0, 6, 15), 'iso'), year(datetime(0, 6, 15), 'gregorian'), year(datetime(2026, 5, 19), "iso")]);
nk_probe('year', 'B', 'ext_iso_str_fmt',       1, @() [year('2026-05-19', 'yyyy-MM-dd'), year(datenum(2024, 2, 29))]);
nk_probe('year', 'D', 'ext_empty_and_nat',     1, @() {year(datetime.empty(0, 3)), year(NaT)});
nk_probe_err('year', 'E', 'ext_err_nout2',     2, @() year(dt_m2d));

%% ========================================================================
%% 8. Workspace, Dynamic Eval & Exceptions (10 functions)
%% ========================================================================
nk_probe('MException', 'A', 'ext_str_ctor_empty_id', 1, @() h_me_basic());
nk_probe('MException', 'B', 'ext_add_cause_tree',    1, @() h_me_addcause());
nk_probe('MException', 'C', 'ext_throw_catch_stack', 1, @() h_me_throw_stack());
nk_probe_err('MException', 'E', 'ext_err_bad_ident', 1, @() MException('invalid_no_colon', 'msg'));
nk_probe_err('MException', 'E', 'ext_err_nout2',     2, @() MException('Pkg:Id', 'msg'));

nk_probe('rethrow', 'A', 'ext_caught_me_rethrow',    1, @() h_rethrow_me());
nk_probe('rethrow', 'D', 'ext_legacy_err_struct',    1, @() h_rethrow_struct());
nk_probe_err('rethrow', 'E', 'ext_err_non_struct',   0, @() rethrow(123));
nk_probe_err('rethrow', 'E', 'ext_err_0args',        0, @() rethrow());

nk_probe('assignin', 'A', 'ext_caller_multi_types',  1, @() h_assignin_types());
nk_probe('assignin', 'B', 'ext_string_ws_and_var',   1, @() h_assignin_strings());
nk_probe_err('assignin', 'E', 'ext_err_bad_ws',      0, @() assignin('__bad_ws__', 'x', 1));
nk_probe_err('assignin', 'E', 'ext_err_bad_varname', 0, @() assignin('caller', '9bad', 1));

nk_probe('eval', 'C', 'ext_multi_out_2',             2, @() eval('deal(10, 20)'));
nk_probe('eval', 'A', 'ext_local_stmt_mut',          1, @() h_eval_stmt());
nk_probe('eval', 'D', 'ext_string_scalar_expr',      1, @() eval("sum([1, 2, 3, 4])"));
nk_probe_err('eval', 'E', 'ext_err_undef_var',       1, @() eval('__nk_undef_var_99999__ + 1'));

nk_probe('evalc', 'B', 'ext_try_fallback_2arg',      1, @() strtrim(evalc('error(''e'')', 'disp(77)')));
nk_probe('evalc', 'C', 'ext_2out_capture_and_val',   2, @() evalc('fprintf(''nk_%d'', 42)'));
nk_probe('evalc', 'D', 'ext_string_scalar_in',       1, @() strtrim(evalc("fprintf('str_%d', 9)")));
nk_probe_err('evalc', 'E', 'ext_err_0args',          1, @() evalc());

nk_probe('evalin', 'C', 'ext_caller_2out',           2, @() h_evalin_2out());
nk_probe('evalin', 'B', 'ext_string_ws_and_expr',    1, @() h_evalin_str());
nk_probe_err('evalin', 'E', 'ext_err_base_undef',    1, @() evalin('base', '__nk_undef_base_var_99999__'));
nk_probe_err('evalin', 'E', 'ext_err_bad_ws',        1, @() evalin('__bad_ws__', '1 + 1'));

nk_probe('who', 'B', 'ext_regexp_filter',            1, @() h_who_regexp());
nk_probe('who', 'B', 'ext_mat_file_vars',            1, @() h_who_whos_file(false));
nk_probe('who', 'A', 'ext_multi_patterns',           1, @() h_who_multipat());
nk_probe_err('who', 'E', 'ext_err_nout2',            2, @() who());

nk_probe('whos', 'B', 'ext_regexp_filter',           1, @() h_whos_regexp());
nk_probe('whos', 'B', 'ext_mat_file_vars',           1, @() h_who_whos_file(true));
nk_probe('whos', 'D', 'ext_sparse_and_complex_meta', 1, @() h_whos_sp_cplx());
nk_probe_err('whos', 'E', 'ext_err_nout2',           2, @() whos());

nk_probe('namelengthmax', 'D', 'ext_cls_sz_val63',   1, @() {class(namelengthmax()), size(namelengthmax()), namelengthmax() == 63});
nk_probe_err('namelengthmax', 'E', 'ext_err_1arg',   1, @() namelengthmax(1));
nk_probe_err('namelengthmax', 'E', 'ext_err_nout2',  2, @() namelengthmax());

nk_probe('newline', 'D', 'ext_cls_sz_code10',        1, @() {class(newline()), size(newline()), double(newline())});
nk_probe('newline', 'D', 'ext_char_and_str_concat',  1, @() {['a', newline(), 'b'], "x" + newline() + "y"});
nk_probe_err('newline', 'E', 'ext_err_nout2',        2, @() newline());

%% ========================================================================
%% 9. File I/O, Text, 3D Interp, N-D Page Linalg & Geometry (7 functions)
%% ========================================================================
nk_probe('fileread', 'B', 'ext_utf8_encoding_nv',    1, @() h_fileread_utf8(false));
nk_probe('fileread', 'D', 'ext_str_path_and_empty',  1, @() h_fileread_utf8(true));
nk_probe_err('fileread', 'E', 'ext_err_nonexistent', 1, @() fileread('__nk_missing_utf8_99999__.txt'));
nk_probe_err('fileread', 'E', 'ext_err_0args',       1, @() fileread());

nk_probe('findstr', 'D', 'ext_nomatch_and_empty',    1, @() {findstr('abcdef', 'xyz'), findstr('abcdef', ''), findstr('', '')});
nk_probe('findstr', 'A', 'ext_overlapping_hits',     1, @() findstr('aaaaa', 'aa'));
nk_probe_err('findstr', 'E', 'ext_err_char_mat2d',   1, @() findstr(F.chr2d, 'al'));
nk_probe_err('findstr', 'E', 'ext_err_nout2',        2, @() findstr('abc', 'b'));

nk_probe('fscanf', 'A', 'ext_float_vec_and_2xinf',   1, @() h_fscanf_modes('float_2xinf'), 1e-11);
nk_probe('fscanf', 'B', 'ext_skip_star_fmt',         1, @() h_fscanf_modes('skip_star'), 1e-11);
nk_probe('fscanf', 'D', 'ext_hex_int_fmt',           1, @() h_fscanf_modes('hex_vals'));
nk_probe_err('fscanf', 'E', 'ext_err_bad_fid',       1, @() fscanf(-1, '%f'));
nk_probe_err('fscanf', 'E', 'ext_err_1arg',          1, @() fscanf(-1));

[X4, Y4, Z4] = meshgrid(1:4, 1:4, 1:4);
V4 = 2 * X4 - 3 * Y4 + 0.5 * Z4.^2;
nk_probe('interp3', 'A', 'ext_refine_1arg_and_k',    1, @() {size(interp3(ones(3, 3, 3))), interp3(reshape(1:8, 2, 2, 2))}, 1e-10);
nk_probe('interp3', 'B', 'ext_cubic_and_makima',     1, @() [interp3(X4, Y4, Z4, V4, 2.25, 1.75, 2.5, 'cubic'), interp3(X4, Y4, Z4, V4, 2.25, 1.75, 2.5, "makima")], 1e-9);
nk_probe('interp3', 'B', 'ext_extrapval_oob',        1, @() [interp3(X4, Y4, Z4, V4, 9.0, 2.0, 2.0, 'linear', -42.0), interp3(X4, Y4, Z4, V4, 9.0, 2.0, 2.0, 'linear')], 1e-10);
nk_probe('interp3', 'D', 'ext_single_4arg_grid',     1, @() interp3(single(V4), single(2.5), single(1.5), single(3.5)), 1e-5);
nk_probe_err('interp3', 'E', 'ext_err_bad_method',   1, @() interp3(X4, Y4, Z4, V4, 2, 2, 2, '__bad__'));

PS3 = cat(3, [4.0, 1.0; 1.0, 3.0], [5.0, -1.0; 2.0, 4.0]);
P4  = reshape([4, 1, 1, 3,  5, -1, 2, 4,  6, 2, 1, 3,  3, -1, -1, 5], 2, 2, 2, 2);
B3  = reshape([1.0, 2.0, -1.0, 3.0], 2, 1, 2);
B4  = reshape(1:8, 2, 1, 2, 2);

nk_probe('pageinv', 'A', 'ext_batch_4d_2x2x2x2',     1, @() pageinv(P4), 1e-10);
nk_probe('pageinv', 'D', 'ext_single_3d',            1, @() pageinv(single(PS3)), 1e-5);
nk_probe('pageinv', 'D', 'ext_complex_3d',           1, @() pageinv(PS3 + 1.0i * eye(2)), 1e-10);
nk_probe_err('pageinv', 'E', 'ext_err_int32',        1, @() pageinv(int32(ones(2, 2, 2))));
nk_probe_err('pageinv', 'E', 'ext_err_0args',        1, @() pageinv());

nk_probe('pagemldivide', 'A', 'ext_batch_4d_and_bcast', 1, @() {pagemldivide(P4, B4), pagemldivide(PS3, [1.0; 2.0])}, 1e-10);
nk_probe('pagemldivide', 'B', 'ext_trans_and_ctrans',   1, @() {pagemldivide(PS3, 'transpose', B3), pagemldivide(PS3 + 1.0i * eye(2), "ctranspose", B3 + 0.5i)}, 1e-10);
nk_probe('pagemldivide', 'D', 'ext_single_and_cplx',    1, @() {pagemldivide(single(PS3), single(B3)), pagemldivide(PS3 + 0.5i * eye(2), B3 - 1.0i)}, 1e-5);
nk_probe_err('pagemldivide', 'E', 'ext_err_bad_flag',   1, @() pagemldivide(PS3, '__bad__', B3));
nk_probe_err('pagemldivide', 'E', 'ext_err_1arg',       1, @() pagemldivide(PS3));

nk_probe('rectint', 'A', 'ext_1x4_vs_3x4_and_rev',   1, @() {rectint([0, 0, 5, 4], [1, 1, 2, 2; 4, 3, 3, 3; 10, 10, 2, 2]), rectint([1, 1, 2, 2; 4, 3, 3, 3; 10, 10, 2, 2], [0, 0, 5, 4])});
nk_probe('rectint', 'D', 'ext_single_in',            1, @() rectint(single([0, 0, 3.5, 2.0]), single([1.5, 0.5, 4.0, 3.0; -2.0, -2.0, 1.0, 1.0])), 1e-5);
nk_probe('rectint', 'D', 'ext_edge_touch_zero',      1, @() rectint([0, 0, 2, 2], [2, 0, 2, 2; 0, 2, 2, 2; -1, -1, 2, 2]));
nk_probe_err('rectint', 'E', 'ext_err_1arg',         1, @() rectint([0, 0, 2, 2]));
nk_probe_err('rectint', 'E', 'ext_err_nout2',        2, @() rectint([0, 0, 2, 2], [1, 1, 2, 2]));

%% ========================================================================
%% Local Helpers
%% ========================================================================
function h_run_all(thunks)
    for k = 1:numel(thunks)
        fn = thunks{k};
        fn();
    end
end

function out = h_me_basic()
    me1 = MException("NumKit:StrCtor", "Message %d", 5);
    me2 = MException('', 'Empty id allowed');
    out = {me1.identifier, me1.message, isempty(me1.cause), me2.identifier, me2.message};
end

function out = h_me_addcause()
    me1 = MException('NumKit:Outer', 'Outer failure');
    me2 = MException('NumKit:Inner', 'Root cause %d', 404);
    me  = addCause(me1, me2);
    out = {me.identifier, me.message, numel(me.cause), me.cause{1}.identifier, me.cause{1}.message};
end

function out = h_me_throw_stack()
    try
        throw(MException('NumKit:Thrown', 'boom %s', 'now'));
    catch ME
        out = {ME.identifier, ME.message, isstruct(ME.stack) && ~isempty(ME.stack)};
    end
end

function out = h_rethrow_me()
    try
        try
            error('NumKit:Root', 'inner msg %d', 7);
        catch innerME
            rethrow(innerME);
        end
    catch ME
        out = {ME.identifier, ME.message, isstruct(ME.stack) && ~isempty(ME.stack)};
    end
end

function out = h_rethrow_struct()
    s = struct('message', 'legacy failure', 'identifier', 'NumKit:Legacy');
    try
        rethrow(s);
    catch ME
        out = {ME.identifier, ME.message};
    end
end

function out = h_assignin_types()
    a_sng = single(0); %#ok<NASGU>
    a_st  = struct(); %#ok<NASGU>
    h_sub_assign_types();
    out = {eval('a_sng'), eval('a_st')};
end

function h_sub_assign_types()
    assignin('caller', 'a_sng', single([2.5, -1.5]));
    assignin('caller', 'a_st', struct('k', 9, 'ok', true));
end

function out = h_assignin_strings()
    h_sub_assign_str();
    out = eval('dyn_created');
end

function h_sub_assign_str()
    assignin("caller", "dyn_created", [10, 20, 30]);
end

function out = h_eval_stmt()
    eval('loc_arr = [3, 6, 9]; loc_arr(2) = 42;');
    out = loc_arr;
end

function [y1, y2] = h_evalin_2out()
    loc_a = 12; %#ok<NASGU>
    loc_b = 5; %#ok<NASGU>
    [y1, y2] = h_sub_evalin_2out();
end

function [u, v] = h_sub_evalin_2out()
    [u, v] = evalin('caller', 'deal(loc_a + 3, loc_b * 4)');
end

function out = h_evalin_str()
    loc_vec = [10, 20, 30, 40]; %#ok<NASGU>
    out = h_sub_evalin_str();
end

function r = h_sub_evalin_str()
    r = evalin("caller", "sum(loc_vec)");
end

function out = h_who_regexp()
    rx_1   = 10; %#ok<NASGU>
    rx_22  = 20; %#ok<NASGU>
    rx_abc = 30; %#ok<NASGU>
    skip_v = 40; %#ok<NASGU>
    names = sort(who('-regexp', '^rx_[0-9]+$'));
    out = names(:)';
end

function out = h_who_multipat()
    pre_one = 1; %#ok<NASGU>
    suf_two = 2; %#ok<NASGU>
    mid_ign = 3; %#ok<NASGU>
    names = sort(who('pre_*', 'suf_*'));
    out = names(:)';
end

function out = h_whos_regexp()
    item_a = [1.0, 2.0, 3.0]; %#ok<NASGU>
    item_b = int32([4; 5]); %#ok<NASGU>
    item_9 = 'ignore'; %#ok<NASGU>
    w = whos('-regexp', '^item_[ab]$');
    [~, ord] = sort({w.name});
    w = w(ord);
    out = {numel(w), w(1).name, w(1).size, w(1).bytes, w(1).class, w(2).name, w(2).size, w(2).class};
end

function out = h_whos_sp_cplx()
    z_cplx = [1 + 2i, 3 - 4i]; %#ok<NASGU>
    z_sp   = sparse([1, 0; 0, 2]); %#ok<NASGU>
    w = whos('z_*');
    [~, ord] = sort({w.name});
    w = w(ord);
    out = {w(1).name, w(1).complex, w(1).sparse, w(2).name, w(2).complex, w(2).sparse};
end

function out = h_who_whos_file(use_whos)
    tmp = [tempname(), '.mat'];
    c = onCleanup(@() h_rm_file(tmp));
    alpha_v = [10, 20, 30]; %#ok<NASGU>
    beta_v  = single([1.5; -2.5]); %#ok<NASGU>
    save(tmp, 'alpha_v', 'beta_v');
    if use_whos
        w = whos('-file', tmp);
        [~, ord] = sort({w.name});
        w = w(ord);
        out = {numel(w), w(1).name, w(1).size, w(1).class, w(2).name, w(2).size, w(2).class};
    else
        names = sort(who('-file', tmp));
        out = names(:)';
    end
end

function out = h_fileread_utf8(test_empty_and_str)
    tmp = [tempname(), '.txt'];
    c = onCleanup(@() h_rm_file(tmp));
    if test_empty_and_str
        fid = fopen(tmp, 'wb');
        fclose(fid);
        txt_e = fileread(string(tmp));
        fid = fopen(tmp, 'wb');
        fwrite(fid, uint8('NumKit'), 'uint8');
        fclose(fid);
        txt_s = fileread(string(tmp), Encoding="UTF-8");
        out = {isempty(txt_e), ischar(txt_e), txt_s};
    else
        % UTF-8 bytes for: 'A', U+00E9 ('e-acute'), ' ', U+20AC ('Euro')
        raw = uint8([65, 195, 169, 32, 226, 130, 172]);
        fid = fopen(tmp, 'wb');
        fwrite(fid, raw, 'uint8');
        fclose(fid);
        txt = fileread(tmp, 'Encoding', 'UTF-8');
        out = double(txt);
    end
end

function out = h_fscanf_modes(mode)
    tmp = [tempname(), '.txt'];
    c = onCleanup(@() h_rm_file(tmp));
    fid = fopen(tmp, 'w');
    switch mode
        case 'float_2xinf'
            fprintf(fid, '1.25 -2.5 3.75 0.5 -1.125 4.5');
        case 'skip_star'
            fprintf(fid, 'k1 1.5 k2 -3.25 k3 4.0');
        case 'hex_vals'
            fprintf(fid, 'ff 10 2a');
    end
    fclose(fid);

    fid = fopen(tmp, 'r');
    c2 = onCleanup(@() fclose(fid));
    switch mode
        case 'float_2xinf'
            v1 = fscanf(fid, '%f');
            frewind(fid);
            v2 = fscanf(fid, '%f', [2, Inf]);
            out = {v1, v2};
        case 'skip_star'
            out = fscanf(fid, '%*s %f');
        case 'hex_vals'
            out = fscanf(fid, '%x');
    end
end

function h_rm_file(p)
    if isfile(p)
        delete(p);
    end
end
