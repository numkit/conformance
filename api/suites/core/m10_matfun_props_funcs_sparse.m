% SPDX-License-Identifier: 0BSD
% 5-Axis MATLAB R2025b API conformance suite: Matrix properties, norms, matrix functions & sparse.
% Functions: norm, vecnorm, pagenorm, cond, rcond, condeig, det, trace, rank,
%            ishermitian, issymmetric, isbanded, isdiag, istril, istriu, bandwidth,
%            kron, cross, dot, expm, logm, sqrtm,
%            sparse, full, spconvert, spdiags, speye, spones, spfun, spalloc,
%            nzmax, sprank, symrcm, amd, colamd, symamd.

F = nk_api_fixtures();

HpdCplx  = F.cplx' * F.cplx + 2.0 * eye(3);
SkewH    = F.cplx - F.cplx';
SymCplx  = F.cplx + F.cplx.';
SkewReal = F.sq - F.sq.';
Tridiag4 = diag([4.0, 4.0, 4.0, 4.0]) + diag([-1.0, -1.0, -1.0], 1) + diag([2.0, 2.0, 2.0], -1);
B_band4  = [-1.0, 4.0, 0.5;
            -1.0, 5.0, 0.5;
            -1.0, 6.0, 0.5;
             0.0, 7.0, 0.5];

%% ========================================================================
%% 1. norm, 2. vecnorm, 3. pagenorm
%% ========================================================================
nk_probe('norm', 'A', 'mat_default_2', 1, @() norm(F.mat), 1e-11);
nk_probe('norm', 'A', 'mat_1',         1, @() norm(F.mat, 1), 1e-11);
nk_probe('norm', 'A', 'mat_2',         1, @() norm(F.mat, 2), 1e-11);
nk_probe('norm', 'A', 'mat_inf',       1, @() norm(F.mat, Inf), 1e-11);
nk_probe('norm', 'A', 'vec_p3',        1, @() norm(F.row, 3), 1e-11);
nk_probe('norm', 'A', 'vec_neginf',    1, @() norm(F.row, -Inf), 1e-11);
nk_probe('norm', 'B', 'mat_fro',       1, @() norm(F.mat, 'fro'), 1e-11);
nk_probe('norm', 'B', 'mat_str_fro',   1, @() norm(F.mat, "fro"), 1e-11);
nk_probe('norm', 'D', 'sparse_1',      1, @() norm(F.sp, 1), 1e-11);
nk_probe('norm', 'D', 'sparse_fro',    1, @() norm(F.sp, 'fro'), 1e-11);
nk_probe('norm', 'D', 'single_mat',    1, @() norm(F.sng), 1e-5);
nk_probe('norm', 'D', 'complex_mat',   1, @() norm(F.cplx), 1e-11);
nk_probe('norm', 'D', 'empty_00',      1, @() norm(F.e00), 1e-11);
nk_probe_err('norm', 'E', 'no_args',      1, @() norm());
nk_probe_err('norm', 'E', 'nd3_err',      1, @() norm(F.nd3));
nk_probe_err('norm', 'E', 'mat_neginf',   1, @() norm(F.mat, -Inf));

nk_probe('vecnorm', 'A', 'mat_default', 1, @() vecnorm(F.mat), 1e-11);
nk_probe('vecnorm', 'A', 'row_default', 1, @() vecnorm(F.row), 1e-11);
nk_probe('vecnorm', 'A', 'mat_p1',      1, @() vecnorm(F.mat, 1), 1e-11);
nk_probe('vecnorm', 'A', 'mat_pinf',    1, @() vecnorm(F.mat, Inf), 1e-11);
nk_probe('vecnorm', 'A', 'mat_p2_dim2', 1, @() vecnorm(F.mat, 2, 2), 1e-11);
nk_probe('vecnorm', 'A', 'nd3_dim3',    1, @() vecnorm(F.nd3, 2, 3), 1e-11);
nk_probe('vecnorm', 'D', 'complex_d1',  1, @() vecnorm(F.cplx, 2, 1), 1e-11);
nk_probe('vecnorm', 'D', 'single_d2',   1, @() vecnorm(F.sng, 2, 2), 1e-5);
nk_probe_err('vecnorm', 'E', 'no_args', 1, @() vecnorm());
nk_probe_err('vecnorm', 'E', 'neg_p',   1, @() vecnorm(F.mat, -1));

nk_probe('pagenorm', 'A', 'nd3_default', 1, @() pagenorm(F.nd3), 1e-11);
nk_probe('pagenorm', 'A', 'nd3_p1',      1, @() pagenorm(F.nd3, 1), 1e-11);
nk_probe('pagenorm', 'A', 'nd3_pinf',    1, @() pagenorm(F.nd3, Inf), 1e-11);
nk_probe('pagenorm', 'B', 'nd3_fro',     1, @() pagenorm(F.nd3, 'fro'), 1e-11);
nk_probe('pagenorm', 'D', 'mat_2d',      1, @() pagenorm(F.mat), 1e-11);
nk_probe_err('pagenorm', 'E', 'no_args', 1, @() pagenorm());
nk_probe_err('pagenorm', 'E', 'bad_p',   1, @() pagenorm(F.nd3, 'badflag'));

%% ========================================================================
%% 4. cond, 5. rcond, 6. condeig
%% ========================================================================
nk_probe('cond', 'A', 'sq_default_2', 1, @() cond(F.sq), 1e-11);
nk_probe('cond', 'A', 'sq_1',         1, @() cond(F.sq, 1), 1e-11);
nk_probe('cond', 'A', 'sq_inf',       1, @() cond(F.sq, Inf), 1e-11);
nk_probe('cond', 'A', 'rect_2',       1, @() cond(F.mat), 1e-11);
nk_probe('cond', 'B', 'sq_fro',       1, @() cond(F.sq, 'fro'), 1e-11);
nk_probe('cond', 'D', 'complex_sq',   1, @() cond(F.cplx), 1e-11);
nk_probe('cond', 'D', 'empty_00',     1, @() cond(F.e00), 1e-11);
nk_probe_err('cond', 'E', 'no_args',     1, @() cond());
nk_probe_err('cond', 'E', 'rect_p1_err', 1, @() cond(F.mat, 1));

nk_probe('rcond', 'A', 'sq_well',      1, @() rcond(F.sq), 1e-9);
nk_probe('rcond', 'A', 'spd_well',     1, @() rcond(F.spd), 1e-9);
nk_probe('rcond', 'D', 'singular_z',   1, @() rcond(zeros(3, 3)), 1e-11);
nk_probe('rcond', 'D', 'single_sq',    1, @() rcond(F.sng_sq), 1e-5);
nk_probe('rcond', 'D', 'complex_sq',   1, @() rcond(F.cplx), 1e-9);
nk_probe('rcond', 'D', 'empty_00',     1, @() rcond(F.e00), 1e-11);
nk_probe_err('rcond', 'E', 'nonsquare', 1, @() rcond(F.mat));

nk_probe('condeig', 'A', 'sq_1out_sorted',  1, @() sort(condeig(F.sq)), 1e-10);
nk_probe('condeig', 'A', 'spd_1out_ones',   1, @() sort(condeig(F.spd)), 1e-11);
nk_probe('condeig', 'C', 'sq_3out_canon',   3, @() h_condeig3(F.sq), 1e-10);
nk_probe('condeig', 'D', 'complex_1out',    1, @() sort(condeig(F.cplx)), 1e-10);
nk_probe_err('condeig', 'E', 'nonsquare',   1, @() condeig(F.mat));

%% ========================================================================
%% 7. det, 8. trace, 9. rank
%% ========================================================================
nk_probe('det', 'A', 'sq_dense',      1, @() det(F.sq), 1e-10);
nk_probe('det', 'D', 'complex_sq',    1, @() det(F.cplx), 1e-10);
nk_probe('det', 'D', 'single_sq',     1, @() det(F.sng_sq), 1e-4);
nk_probe('det', 'D', 'sparse_sq',     1, @() det(F.sp), 1e-10);
nk_probe('det', 'D', 'empty_00',      1, @() det(F.e00), 1e-11);
nk_probe_err('det', 'E', 'nonsquare', 1, @() det(F.mat));

nk_probe('trace', 'A', 'sq_dense',      1, @() trace(F.sq), 1e-11);
nk_probe('trace', 'D', 'complex_sq',    1, @() trace(F.cplx), 1e-11);
nk_probe('trace', 'D', 'single_sq',     1, @() trace(F.sng_sq), 1e-5);
nk_probe('trace', 'D', 'sparse_sq',     1, @() trace(F.sp), 1e-11);
nk_probe('trace', 'D', 'empty_00',      1, @() trace(F.e00), 1e-11);
nk_probe_err('trace', 'E', 'nonsquare', 1, @() trace(F.mat));

nk_probe('rank', 'A', 'full_sq',       1, @() rank(F.sq), 1e-11);
nk_probe('rank', 'A', 'full_rect',     1, @() rank(F.mat), 1e-11);
nk_probe('rank', 'A', 'deficient',     1, @() rank([1.0, 2.0, 3.0; 2.0, 4.0, 6.0]), 1e-11);
nk_probe('rank', 'A', 'custom_tol',    1, @() rank([1.0, 0.0; 0.0, 1e-6], 1e-3), 1e-11);
nk_probe('rank', 'D', 'complex_sq',    1, @() rank(F.cplx), 1e-11);
nk_probe('rank', 'D', 'empty_03',      1, @() rank(F.e03), 1e-11);
nk_probe_err('rank', 'E', 'nd3_err',   1, @() rank(F.nd3));

%% ========================================================================
%% 10..16. Structure Predicates & bandwidth
%% ========================================================================
nk_probe('ishermitian', 'A', 'spd_true',      1, @() ishermitian(F.spd), 1e-11);
nk_probe('ishermitian', 'A', 'sq_false',      1, @() ishermitian(F.sq), 1e-11);
nk_probe('ishermitian', 'B', 'skew_cplx',     1, @() ishermitian(SkewH, 'skew'), 1e-11);
nk_probe('ishermitian', 'B', 'nonskew_hpd',   1, @() ishermitian(HpdCplx, 'nonskew'), 1e-11);
nk_probe('ishermitian', 'B', 'str_skew',      1, @() ishermitian(SkewReal, "skew"), 1e-11);
nk_probe('ishermitian', 'D', 'sym_cplx_false',1, @() ishermitian(SymCplx), 1e-11);
nk_probe('ishermitian', 'D', 'sparse_spd',    1, @() ishermitian(F.sp_spd), 1e-11);
nk_probe_err('ishermitian', 'E', 'bad_flag',  1, @() ishermitian(F.spd, 'badflag'));

nk_probe('issymmetric', 'A', 'spd_true',       1, @() issymmetric(F.spd), 1e-11);
nk_probe('issymmetric', 'A', 'rect_false',     1, @() issymmetric(F.mat), 1e-11);
nk_probe('issymmetric', 'B', 'skew_real',      1, @() issymmetric(SkewReal, 'skew'), 1e-11);
nk_probe('issymmetric', 'B', 'nonskew_spd',    1, @() issymmetric(F.spd, 'nonskew'), 1e-11);
nk_probe('issymmetric', 'D', 'sym_cplx_true',  1, @() issymmetric(SymCplx), 1e-11);
nk_probe('issymmetric', 'D', 'hpd_cplx_false', 1, @() issymmetric(HpdCplx), 1e-11);
nk_probe('issymmetric', 'D', 'sparse_spd',     1, @() issymmetric(F.sp_spd), 1e-11);
nk_probe_err('issymmetric', 'E', 'bad_flag',   1, @() issymmetric(F.spd, 'badflag'));

nk_probe('isbanded', 'A', 'tridiag_true',   1, @() isbanded(Tridiag4, 1, 1), 1e-11);
nk_probe('isbanded', 'A', 'tridiag_false',  1, @() isbanded(Tridiag4, 0, 1), 1e-11);
nk_probe('isbanded', 'A', 'upper_tri',      1, @() isbanded(triu(F.sq), 0, 3), 1e-11);
nk_probe('isbanded', 'D', 'sparse_mat',     1, @() isbanded(F.sp, 2, 3), 1e-11);
nk_probe_err('isbanded', 'E', 'two_args',   1, @() isbanded(F.sq, 1));
nk_probe_err('isbanded', 'E', 'neg_band',   1, @() isbanded(F.sq, -1, 1));

nk_probe('isdiag', 'A', 'diag_true',    1, @() isdiag(diag([1.0, 2.0, 3.0])), 1e-11);
nk_probe('isdiag', 'A', 'sq_false',     1, @() isdiag(F.sq), 1e-11);
nk_probe('isdiag', 'D', 'scalar_true',  1, @() isdiag(F.scal), 1e-11);
nk_probe('isdiag', 'D', 'speye_true',   1, @() isdiag(speye(4)), 1e-11);
nk_probe('isdiag', 'D', 'nd3_false',    1, @() isdiag(F.nd3));

nk_probe('istril', 'A', 'tril_true',    1, @() istril(tril(F.sq)), 1e-11);
nk_probe('istril', 'A', 'sq_false',     1, @() istril(F.sq), 1e-11);
nk_probe('istril', 'D', 'rect_tril',    1, @() istril(tril(F.mat)), 1e-11);
nk_probe('istril', 'D', 'speye_true',   1, @() istril(speye(4)), 1e-11);
nk_probe('istril', 'D', 'nd3_false',    1, @() istril(F.nd3));

nk_probe('istriu', 'A', 'triu_true',    1, @() istriu(triu(F.sq)), 1e-11);
nk_probe('istriu', 'A', 'sq_false',     1, @() istriu(F.sq), 1e-11);
nk_probe('istriu', 'D', 'rect_triu',    1, @() istriu(triu(F.mat)), 1e-11);
nk_probe('istriu', 'D', 'speye_true',   1, @() istriu(speye(4)), 1e-11);
nk_probe('istriu', 'D', 'nd3_false',    1, @() istriu(F.nd3));

nk_probe('bandwidth', 'B', 'flag_lower',    1, @() bandwidth(Tridiag4, 'lower'), 1e-11);
nk_probe('bandwidth', 'B', 'flag_upper',    1, @() bandwidth(triu(F.sq), 'upper'), 1e-11);
nk_probe('bandwidth', 'B', 'str_upper',     1, @() bandwidth(triu(F.sq), "upper"), 1e-11);
nk_probe('bandwidth', 'C', 'tridiag_2out',  2, @() bandwidth(Tridiag4), 1e-11);
nk_probe('bandwidth', 'D', 'sparse_2out',   2, @() bandwidth(F.sp), 1e-11);
nk_probe_err('bandwidth', 'E', 'bad_flag',  1, @() bandwidth(F.sq, 'badflag'));
nk_probe_err('bandwidth', 'E', 'nd3_err',   1, @() bandwidth(F.nd3));

%% ========================================================================
%% 17. kron, 18. cross, 19. dot
%% ========================================================================
nk_probe('kron', 'A', 'dense_2x2',     1, @() kron([1.0, 2.0; 3.0, 4.0], [0.0, 5.0; 6.0, 7.0]), 1e-11);
nk_probe('kron', 'A', 'row_col_vec',   1, @() kron([1.0, -2.0, 3.0], [10.0; 20.0]), 1e-11);
nk_probe('kron', 'D', 'sp_sp',         1, @() kron(speye(2), F.sp), 1e-11);
nk_probe('kron', 'D', 'sp_dense',      1, @() kron(speye(2), [1.0, 2.0; 3.0, 4.0]), 1e-11);
nk_probe('kron', 'D', 'complex_kron',  1, @() kron([1.0 + 1.0i, 2.0], [3.0; -1.0i]), 1e-11);
nk_probe('kron', 'D', 'single_kron',   1, @() kron(single([1.0, 2.0]), single([3.0; 4.0])), 1e-5);
nk_probe_err('kron', 'E', 'one_arg',   1, @() kron(F.sq));
nk_probe_err('kron', 'E', 'nd3_err',   1, @() kron(F.nd3, F.sq));

nk_probe('cross', 'A', 'row_vec3',     1, @() cross([1.0, 2.0, 3.0], [4.0, 5.0, 6.0]), 1e-11);
nk_probe('cross', 'A', 'col_vec3',     1, @() cross([1.0; 2.0; 3.0], [4.0; 5.0; 6.0]), 1e-11);
nk_probe('cross', 'A', 'mat_3x4',      1, @() cross(F.mat, F.mat2), 1e-11);
nk_probe('cross', 'A', 'mat_4x3_dim2', 1, @() cross(F.mat', F.mat2', 2), 1e-11);
nk_probe('cross', 'D', 'complex_v3',   1, @() cross(F.cplx(:, 1), F.cplx(:, 2)), 1e-11);
nk_probe('cross', 'D', 'single_3x4',   1, @() cross(F.sng, single(F.mat2)), 1e-5);
nk_probe_err('cross', 'E', 'len4_err', 1, @() cross([1, 2, 3, 4], [5, 6, 7, 8]));
nk_probe_err('cross', 'E', 'bad_dim',  1, @() cross(F.mat, F.mat2, 2));

nk_probe('dot', 'A', 'row_vecs',       1, @() dot(F.row, [1.0, 2.0, 3.0, 4.0, 5.0]), 1e-11);
nk_probe('dot', 'A', 'row_and_col',    1, @() dot(F.row, F.col), 1e-11);
nk_probe('dot', 'A', 'mat_default_d1', 1, @() dot(F.mat, F.mat2), 1e-11);
nk_probe('dot', 'A', 'mat_dim2',       1, @() dot(F.mat, F.mat2, 2), 1e-11);
nk_probe('dot', 'A', 'nd3_dim3',       1, @() dot(F.nd3, 2.0 * F.nd3, 3), 1e-11);
nk_probe('dot', 'D', 'complex_sesqui', 1, @() dot([1.0 + 2.0i, 3.0 - 1.0i], [2.0 - 1.0i, 1.0 + 4.0i]), 1e-11);
nk_probe('dot', 'D', 'single_mat',     1, @() dot(F.sng, single(F.mat2)), 1e-5);
nk_probe_err('dot', 'E', 'len_mismatch', 1, @() dot([1.0, 2.0], [1.0, 2.0, 3.0]));
nk_probe_err('dot', 'E', 'one_arg',      1, @() dot(F.row));

%% ========================================================================
%% 20. expm, 21. logm, 22. sqrtm
%% ========================================================================
nk_probe('expm', 'A', 'sq_scaled',     1, @() expm(0.2 * F.sq), 1e-11);
nk_probe('expm', 'D', 'skew_orth',     1, @() expm(0.25 * SkewReal), 1e-11);
nk_probe('expm', 'D', 'complex_sq',    1, @() expm(0.2 * F.cplx), 1e-11);
nk_probe('expm', 'D', 'single_sq',     1, @() expm(single(0.2 * F.sq)), 1e-5);
nk_probe('expm', 'D', 'empty_00',      1, @() expm(F.e00), 1e-11);
nk_probe_err('expm', 'E', 'nonsquare', 1, @() expm(F.mat));

nk_probe('logm', 'A', 'spd_1out',      1, @() logm(F.spd), 1e-10);
nk_probe('logm', 'C', 'spd_2out',      2, @() logm(F.spd), 1e-10);
nk_probe('logm', 'D', 'complex_hpd',   1, @() logm(HpdCplx), 1e-10);
nk_probe('logm', 'D', 'single_spd',    1, @() logm(single(F.spd)), 1e-4);
nk_probe_err('logm', 'E', 'nonsquare', 1, @() logm(F.mat));

nk_probe('sqrtm', 'A', 'spd_1out',     1, @() sqrtm(F.spd), 1e-10);
nk_probe('sqrtm', 'C', 'spd_2out',     2, @() sqrtm(F.spd), 1e-9);
nk_probe('sqrtm', 'D', 'complex_hpd',  1, @() sqrtm(HpdCplx), 1e-10);
nk_probe('sqrtm', 'D', 'single_spd',   1, @() sqrtm(single(F.spd)), 1e-4);
nk_probe_err('sqrtm', 'E', 'nonsquare', 1, @() sqrtm(F.mat));

%% ========================================================================
%% 23..37. Sparse Constructors, Conversions, Diagonals & Reorderings
%% ========================================================================
nk_probe('sparse', 'A', 'from_dense',    1, @() sparse(F.mat), 1e-11);
nk_probe('sparse', 'A', 'mn_zeros',      1, @() sparse(3, 4), 1e-11);
nk_probe('sparse', 'A', 'ijv_auto',      1, @() sparse([1, 3, 2], [2, 1, 3], [4.5, -1.0, 2.0]), 1e-11);
nk_probe('sparse', 'A', 'ijv_dup_accum', 1, @() sparse([1, 2, 1], [1, 3, 1], [2.0, 5.0, 3.5], 3, 4), 1e-11);
nk_probe('sparse', 'A', 'ijv_nzmax',     1, @() sparse([1, 2], [2, 3], [1.0, -2.0], 4, 4, 16), 1e-11);
nk_probe('sparse', 'A', 'ij_scalar_v',   1, @() sparse([1, 2, 3], [1, 2, 3], 7.0, 3, 3), 1e-11);
nk_probe('sparse', 'D', 'logical_mat',   1, @() sparse(F.log_mat), 1e-11);
nk_probe('sparse', 'D', 'logical_ijv',   1, @() sparse([1, 3], [2, 1], [true, true], 3, 3), 1e-11);
nk_probe('sparse', 'D', 'complex_mat',   1, @() sparse(F.cplx), 1e-11);
nk_probe_err('sparse', 'E', 'no_args',   1, @() sparse());
nk_probe_err('sparse', 'E', 'len_err',   1, @() sparse([1, 2], [1, 2, 3], [1.0, 2.0]));
nk_probe_err('sparse', 'E', 'zero_idx',  1, @() sparse(0, 1, 1.0));

nk_probe('full', 'A', 'sp_double',     1, @() full(F.sp), 1e-11);
nk_probe('full', 'D', 'sp_logical',    1, @() full(sparse(F.log_mat)), 1e-11);
nk_probe('full', 'D', 'sp_complex',    1, @() full(sparse(F.cplx)), 1e-11);
nk_probe('full', 'D', 'dense_noop',    1, @() full(F.mat), 1e-11);
nk_probe_err('full', 'E', 'no_args',   1, @() full());

nk_probe('spconvert', 'A', 'real_3col',    1, @() spconvert([1, 2, 4.5; 3, 1, -2.0; 4, 4, 0.0]), 1e-11);
nk_probe('spconvert', 'D', 'complex_4col', 1, @() spconvert([1, 1, 2.0, -1.5; 2, 3, 0.0, 4.0]), 1e-11);
nk_probe('spconvert', 'D', 'sp_passthru',  1, @() spconvert(F.sp), 1e-11);
nk_probe_err('spconvert', 'E', 'bad_cols', 1, @() spconvert([1, 2; 3, 4]));

nk_probe('spdiags', 'A', 'extract_1out', 1, @() spdiags(F.sp), 1e-11);
nk_probe('spdiags', 'A', 'extract_d',    1, @() spdiags(F.sp, [-2, 0, 3]), 1e-11);
nk_probe('spdiags', 'A', 'replace_in_s', 1, @() spdiags(B_band4, [-1, 0, 1], F.sp), 1e-11);
nk_probe('spdiags', 'A', 'create_4x4',   1, @() spdiags(B_band4, [-1, 0, 1], 4, 4), 1e-11);
nk_probe('spdiags', 'A', 'create_3x5',   1, @() spdiags(B_band4(1:3, :), [-1, 0, 1], 3, 5), 1e-11);
nk_probe('spdiags', 'C', 'extract_2out', 2, @() spdiags(F.sp), 1e-11);
nk_probe_err('spdiags', 'E', 'no_args',  1, @() spdiags());
nk_probe_err('spdiags', 'E', 'col_d_mm', 1, @() spdiags(ones(4, 2), [-1, 0, 1], 4, 4));

nk_probe('speye', 'A', 'sq_1arg',       1, @() speye(4), 1e-11);
nk_probe('speye', 'A', 'rect_2arg',     1, @() speye(3, 5), 1e-11);
nk_probe('speye', 'A', 'vec_size',      1, @() speye([4, 2]), 1e-11);
nk_probe('speye', 'D', 'zero_size',     1, @() speye(0), 1e-11);
nk_probe_err('speye', 'E', 'three_dim', 1, @() speye(2, 3, 4));

nk_probe('spones', 'A', 'sp_input',     1, @() spones(F.sp), 1e-11);
nk_probe('spones', 'D', 'dense_input',  1, @() spones(F.mat), 1e-11);
nk_probe('spones', 'D', 'cplx_sp',      1, @() spones(sparse(F.cplx)), 1e-11);
nk_probe_err('spones', 'E', 'no_args',  1, @() spones());

nk_probe('spfun', 'A', 'sin_sp',        1, @() spfun(@sin, F.sp), 1e-11);
nk_probe('spfun', 'A', 'anon_poly',     1, @() spfun(@(x) x.^2 + 1.0, F.sp), 1e-11);
nk_probe_err('spfun', 'E', 'one_arg',   1, @() spfun(@sin));

nk_probe('spalloc', 'A', 'alloc_4x5',   1, @() spalloc(4, 5, 10), 1e-11);
nk_probe('spalloc', 'D', 'alloc_nzmax', 1, @() nzmax(spalloc(4, 5, 12)), 1e-11);
nk_probe_err('spalloc', 'E', 'two_arg', 1, @() spalloc(4, 5));
nk_probe_err('spalloc', 'E', 'neg_nz',  1, @() spalloc(4, 5, -1));

nk_probe('nzmax', 'A', 'sp_alloc_12',   1, @() nzmax(spalloc(3, 3, 12)), 1e-11);
nk_probe('nzmax', 'D', 'sp_empty_min1', 1, @() nzmax(sparse(0, 0)), 1e-11);
nk_probe('nzmax', 'D', 'dense_numel',   1, @() nzmax(F.mat), 1e-11);
nk_probe_err('nzmax', 'E', 'no_args',   1, @() nzmax());

nk_probe('sprank', 'A', 'full_sp4',     1, @() sprank(F.sp), 1e-11);
nk_probe('sprank', 'A', 'struct_gt_num',1, @() sprank(sparse([1.0, 1.0; 2.0, 2.0])), 1e-11);
nk_probe('sprank', 'A', 'col1_only',    1, @() sprank(sparse([1, 2], [1, 1], [3.0, 4.0], 3, 3)), 1e-11);
nk_probe_err('sprank', 'E', 'no_args',  1, @() sprank());

nk_probe('symrcm', 'A', 'sp_spd_perm',   2, @() h_perm_sq(symrcm(F.sp_spd), F.sp_spd), 1e-11);
nk_probe('symrcm', 'A', 'sp_nonsym',     2, @() h_perm_sq(symrcm(F.sp), F.sp), 1e-11);
nk_probe_err('symrcm', 'E', 'nonsquare', 1, @() symrcm(sparse(F.mat)));

nk_probe('amd', 'A', 'sp_spd_perm',      2, @() h_perm_sq(amd(F.sp_spd), F.sp_spd), 1e-11);
nk_probe('amd', 'B', 'sp_opts_struct',   2, @() h_perm_sq(amd(F.sp_spd, struct('dense', 10.0)), F.sp_spd), 1e-11);
nk_probe_err('amd', 'E', 'nonsquare',    1, @() amd(sparse(F.mat)));

nk_probe('colamd', 'A', 'sp_rect_perm',  2, @() h_perm_col(colamd(sparse(F.mat)), sparse(F.mat)), 1e-11);
nk_probe('colamd', 'C', 'sp_sq_2out',    2, @() h_colamd2(F.sp), 1e-11);
nk_probe_err('colamd', 'E', 'nd3_err',   1, @() colamd(F.nd3));

nk_probe('symamd', 'A', 'sp_spd_perm',   2, @() h_perm_sq(symamd(F.sp_spd), F.sp_spd), 1e-11);
nk_probe('symamd', 'A', 'sp_nonsym',     2, @() h_perm_sq(symamd(F.sp), F.sp), 1e-11);
nk_probe_err('symamd', 'E', 'nonsquare', 1, @() symamd(sparse(F.mat)));

%% ========================================================================
%% Local Canonical Helpers
%% ========================================================================

function [sz, s_sorted, ok] = h_condeig3(A)
    [V, D, s] = condeig(A);
    sz = [size(V), size(D), size(s)];
    s_sorted = sort(s(:))';
    res = norm(A * V - V * D, 'fro') / (norm(A, 'fro') * norm(V, 'fro'));
    ok = logical([res < 1e-10, all(s >= 1.0 - 1e-12)]);
end

function [sz_and_sorted, ok] = h_perm_sq(p, S)
    n = size(S, 1);
    sz_and_sorted = [size(p), sort(p(:))'];
    ok = logical([isequal(size(p), [1, n]), nnz(S(p, p)) == nnz(S)]);
end

function [sz_and_sorted, ok] = h_perm_col(p, S)
    nc = size(S, 2);
    sz_and_sorted = [size(p), sort(p(:))'];
    ok = logical([isequal(size(p), [1, nc]), nnz(S(:, p)) == nnz(S)]);
end

function [sz_and_sorted, ok] = h_colamd2(S)
    [p, stats] = colamd(S);
    nc = size(S, 2);
    sz_and_sorted = [size(p), sort(p(:))'];
    ok = logical([isequal(size(p), [1, nc]), numel(stats) >= 1, nnz(S(:, p)) == nnz(S)]);
end
