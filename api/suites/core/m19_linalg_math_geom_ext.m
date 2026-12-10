% SPDX-License-Identifier: 0BSD
% 5-Axis MATLAB R2025b API conformance suite: Extended linear algebra, special math,
% sparse orderings/preconditioners, computational geometry, interpolation & quadrature.
% Functions: acotd, acoth, acscd, acsch, asecd, asech, besselh, ellipj,
%            ldl, cholupdate, condest, funm, decomposition, polyeig, polyvalm,
%            ordeig, ordschur, cdf2rdf, planerot, subspace,
%            ichol, ilu, colperm, dmperm, etree, symbfact, matchpairs,
%            delaunay, dsearchn, boundary, griddatan, interpft, padecoef,
%            freqspace, integral3, quad2d, histcounts2.

F = nk_api_fixtures();

% Auxiliary symmetric indefinite 4x4 matrix for ldl & decomposition:
SymIndef = [ 3.0,  1.0, -0.5,  0.2;
             1.0, -2.5,  0.4, -0.3;
            -0.5,  0.4,  4.0,  0.6;
             0.2, -0.3,  0.6, -1.8];

% Upper Cholesky factor and update vector for cholupdate:
R_spd = chol(F.spd);
u_upd = [0.5; -0.2; 0.3; 0.1];

% Coupled 2x2 quadratic eigenvalue problem with 4 distinct real roots near {1, 2, 3, 4}:
P0_pe = [2.0,  0.10; 0.05, 12.0];
P1_pe = [-3.0, 0.00; 0.00, -7.0];
P2_pe = eye(2);

% Real quasi-triangular matrix with two 2x2 Schur blocks (1 +- 2i, 3.5 +- 1.5i):
T_quasi = [1.0, -2.0,  0.3,  0.1;
           2.0,  1.0, -0.2,  0.4;
           0.0,  0.0,  3.5, -1.5;
           0.0,  0.0,  1.5,  3.5];

% Dense non-symmetric 4x4 matrix with eigenvalues {-2.5, 0.4, -0.3, 3.0}
% (splits cleanly across LHP/RHP and UDI/UDO for ordschur):
H_orth = eye(4) - 0.5 * ones(4, 4);
T_seed = [-2.5,  0.4, -0.2,  0.1;
           0.0,  0.4,  0.3, -0.1;
           0.0,  0.0, -0.3,  0.5;
           0.0,  0.0,  0.0,  3.0];
A_ord = H_orth * T_seed * H_orth;

% 4x4 real matrix with 1 complex-conjugate eigenvalue pair (1 +- 2i) and 2 real eigenvalues (3, -1.5):
A_cdf4 = H_orth * [1.0, -2.0, 0.0,  0.0;
                   2.0,  1.0, 0.0,  0.0;
                   0.0,  0.0, 3.0,  0.0;
                   0.0,  0.0, 0.0, -1.5] * H_orth;

% Sparse 5x4 matrix with strictly distinct column nnz counts [3, 1, 4, 2] -> unique colperm [2, 4, 1, 3]:
SpColUniq = sparse([1, 3, 5,  2,  1, 2, 4, 5,  1, 4], ...
                   [1, 1, 1,  2,  3, 3, 3, 3,  4, 4], ...
                   [2, 1, 3,  4,  1, 2, 5, 1,  3, 2], 5, 4);

% Sparse 3x3 structurally singular symmetric matrix for dmperm:
SpSing = sparse([1, 1, 3, 3], [1, 3, 1, 3], [1.0, 2.0, 3.0, 4.0], 3, 3);

% Geometry & scattered interpolation point clouds (strictly non-degenerate):
P2_dt = [0.0, 0.0;
         1.0, 0.0;
         0.1, 1.1;
         1.2, 0.9;
         0.4, 0.35;
         0.7, 0.6];

P3_dt = [0.0,  0.0, 0.0;
         1.0,  0.0, 0.0;
         0.0,  1.0, 0.0;
         0.0,  0.0, 1.0;
         0.9,  0.8, 0.7;
         0.25, 0.3, 0.2];

P2_nn  = [0.0, 0.0; 2.0, 0.0; 0.0, 2.0; 2.0, 2.0];
PQ2_nn = [0.1, 0.2; 1.8, 0.1; 1.9, 1.7; 0.2, 1.6];

P3_nn  = [0.0, 0.0, 0.0; 2.0, 0.0, 0.0; 0.0, 2.0, 0.0; 0.0, 0.0, 2.0];
PQ3_nn = [0.1, 0.2, 0.1; 1.7, 0.1, 0.2; 0.1, 0.2, 1.8];

xb_hull = [0.0; 2.0; 2.5; 0.5];
yb_hull = [0.0; 0.2; 2.5; 2.8];
xb_pts  = [xb_hull; 1.0; 1.3];
yb_pts  = [yb_hull; 1.1; 1.5];

X3_grd = [0.0, 0.0, 0.0;
          1.0, 0.0, 0.0;
          0.0, 1.0, 0.0;
          1.0, 1.0, 0.0;
          0.0, 0.0, 1.0;
          1.0, 0.0, 1.0;
          0.0, 1.0, 1.0;
          1.0, 1.0, 1.0;
          0.3, 0.4, 0.5;
          0.7, 0.2, 0.6];
v3_grd  = 2.0 * X3_grd(:, 1) - X3_grd(:, 2) + 3.0 * X3_grd(:, 3);
Xq3_in  = [0.25, 0.35, 0.45;
           0.60, 0.25, 0.75;
           0.40, 0.70, 0.20];
Xq3_nn  = [0.02, 0.01, 0.03;
           0.98, 0.99, 0.97;
           0.31, 0.39, 0.51];

hx_pts = [0.2, 0.8, 1.3, 1.7, 0.5, 1.9];
hy_pts = [0.3, 1.4, 0.6, 1.8, 0.5, 1.2];

%% ========================================================================
%% 1. acotd
%% ========================================================================
nk_probe('acotd', 'A', 'scal',       1, @() acotd(F.scal), 1e-11);
nk_probe('acotd', 'A', 'mat_zero',   1, @() acotd([0.0, 1.0, -1.0; 2.0, -3.5, 0.5]), 1e-11);
nk_probe('acotd', 'D', 'complex',    1, @() acotd(F.cplx), 1e-11);
nk_probe('acotd', 'D', 'single',     1, @() acotd(F.sng_row), 1e-5);
nk_probe('acotd', 'D', 'empty_0x3',  1, @() acotd(F.e03), 1e-11);
nk_probe_err('acotd', 'E', 'no_args',  1, @() acotd());
nk_probe_err('acotd', 'E', 'two_outs', 2, @() acotd(F.scal));

%% ========================================================================
%% 2. acoth
%% ========================================================================
nk_probe('acoth', 'A', 'real_dom',   1, @() acoth([2.0, -3.0; 1.5, -4.0]), 1e-11);
nk_probe('acoth', 'A', 'unit_branch', 1, @() acoth([0.5, -0.25, 0.0]), 1e-11);
nk_probe('acoth', 'D', 'complex',    1, @() acoth(F.cplx), 1e-11);
nk_probe('acoth', 'D', 'single',     1, @() acoth(single([2.0, -3.0, 1.5])), 1e-5);
nk_probe('acoth', 'D', 'empty_0x3',  1, @() acoth(F.e03), 1e-11);
nk_probe_err('acoth', 'E', 'no_args',  1, @() acoth());
nk_probe_err('acoth', 'E', 'two_outs', 2, @() acoth(2.0));

%% ========================================================================
%% 3. acscd
%% ========================================================================
nk_probe('acscd', 'A', 'real_dom',   1, @() acscd([1.0, -2.0; 4.0, -1.5]), 1e-11);
nk_probe('acscd', 'A', 'sub_unit',   1, @() acscd([0.5, -0.5, 2.0]), 1e-11);
nk_probe('acscd', 'D', 'complex',    1, @() acscd(F.cplx), 1e-11);
nk_probe('acscd', 'D', 'single',     1, @() acscd(single([1.0, -2.0, 4.0])), 1e-5);
nk_probe('acscd', 'D', 'empty_0x3',  1, @() acscd(F.e03), 1e-11);
nk_probe_err('acscd', 'E', 'no_args',  1, @() acscd());
nk_probe_err('acscd', 'E', 'two_outs', 2, @() acscd(2.0));

%% ========================================================================
%% 4. acsch
%% ========================================================================
nk_probe('acsch', 'A', 'scal',       1, @() acsch(F.scal), 1e-11);
nk_probe('acsch', 'A', 'mat',        1, @() acsch(F.mat), 1e-11);
nk_probe('acsch', 'D', 'complex',    1, @() acsch(F.cplx), 1e-11);
nk_probe('acsch', 'D', 'single',     1, @() acsch(F.sng), 1e-5);
nk_probe('acsch', 'D', 'empty_0x3',  1, @() acsch(F.e03), 1e-11);
nk_probe_err('acsch', 'E', 'no_args',  1, @() acsch());
nk_probe_err('acsch', 'E', 'two_outs', 2, @() acsch(F.scal));

%% ========================================================================
%% 5. asecd
%% ========================================================================
nk_probe('asecd', 'A', 'real_dom',   1, @() asecd([1.0, -2.0; 4.0, -1.5]), 1e-11);
nk_probe('asecd', 'A', 'sub_unit',   1, @() asecd([0.5, -0.25, 2.0]), 1e-11);
nk_probe('asecd', 'D', 'complex',    1, @() asecd(F.cplx), 1e-11);
nk_probe('asecd', 'D', 'single',     1, @() asecd(single([1.0, -2.0, 4.0])), 1e-5);
nk_probe('asecd', 'D', 'empty_0x3',  1, @() asecd(F.e03), 1e-11);
nk_probe_err('asecd', 'E', 'no_args',  1, @() asecd());
nk_probe_err('asecd', 'E', 'two_outs', 2, @() asecd(2.0));

%% ========================================================================
%% 6. asech
%% ========================================================================
nk_probe('asech', 'A', 'real_dom',   1, @() asech([0.25, 0.5; 0.75, 1.0]), 1e-11);
nk_probe('asech', 'A', 'out_dom',    1, @() asech([-0.5, 2.0, 3.0]), 1e-11);
nk_probe('asech', 'D', 'complex',    1, @() asech(F.cplx), 1e-11);
nk_probe('asech', 'D', 'single',     1, @() asech(single([0.25, 0.5, 1.0])), 1e-5);
nk_probe('asech', 'D', 'empty_0x3',  1, @() asech(F.e03), 1e-11);
nk_probe_err('asech', 'E', 'no_args',  1, @() asech());
nk_probe_err('asech', 'E', 'two_outs', 2, @() asech(0.5));

%% ========================================================================
%% 7. besselh
%% ========================================================================
nk_probe('besselh', 'A', 'def_k1_2arg',  1, @() besselh(1.5, [1.2, 2.5, 3.8]), 1e-10);
nk_probe('besselh', 'A', 'kind1_3arg',   1, @() besselh(0.5, 1, [1.5 + 0.5i, 2.0 - 0.5i]), 1e-10);
nk_probe('besselh', 'A', 'kind2_3arg',   1, @() besselh(1.0, 2, [1.2, 2.4; 3.6, 4.8]), 1e-10);
nk_probe('besselh', 'B', 'scaled_k1',    1, @() besselh(1.0, 1, [1.5, 3.0], 1), 1e-10);
nk_probe('besselh', 'D', 'single_z',     1, @() besselh(1.0, 1, single([1.5, 2.5])), 1e-5);
nk_probe_err('besselh', 'E', 'bad_kind_k3',  1, @() besselh(0.0, 3, 2.0));
nk_probe_err('besselh', 'E', 'removed_2out', 2, @() besselh(0.0, 1, 2.0));

%% ========================================================================
%% 8. ellipj
%% ========================================================================
nk_probe('ellipj', 'A', 'scal_3out',    3, @() ellipj(0.7, 0.5), 1e-11);
nk_probe('ellipj', 'A', 'mat_3out',     3, @() ellipj([0.0, 0.5; 1.0, 1.5], [0.2, 0.5; 0.8, 1.0]), 1e-11);
nk_probe('ellipj', 'B', 'custom_tol',   3, @() ellipj([0.3, 0.9], 0.4, 1e-8), 1e-8);
nk_probe('ellipj', 'C', 'sn_1out',      1, @() ellipj([0.3, 0.9, 1.5], 0.4), 1e-11);
nk_probe('ellipj', 'D', 'single_3out',  3, @() ellipj(single([0.3, 0.9]), single(0.4)), 1e-5);
nk_probe_err('ellipj', 'E', 'm_gt_1',       3, @() ellipj(0.5, 1.5));
nk_probe_err('ellipj', 'E', 'four_outs',    4, @() ellipj(0.5, 0.5));

%% ========================================================================
%% 9. ldl
%% ========================================================================
nk_probe('ldl', 'A', 'sym_2out',       2, @() h_ldl2(SymIndef), 1e-11);
nk_probe('ldl', 'B', 'lower_vec',      2, @() h_ldl3_vec(SymIndef, 'lower'), 1e-11);
nk_probe('ldl', 'B', 'upper_mat',      2, @() h_ldl3_mat(SymIndef, 'upper'), 1e-11);
nk_probe('ldl', 'B', 'upper_vec_str',  2, @() h_ldl3_vec(SymIndef, "upper"), 1e-11);
nk_probe('ldl', 'C', 'sym_3out_def',   2, @() h_ldl3_mat(SymIndef, 'default'), 1e-11);
nk_probe_err('ldl', 'E', 'nonsquare',    2, @() ldl(F.mat));
nk_probe_err('ldl', 'E', 'bad_flag',     3, @() ldl(SymIndef, 'badflag'));

%% ========================================================================
%% 10. cholupdate
%% ========================================================================
nk_probe('cholupdate', 'A', 'upd_default',  1, @() cholupdate(R_spd, u_upd), 1e-11);
nk_probe('cholupdate', 'B', 'upd_plus',     1, @() cholupdate(R_spd, u_upd, '+'), 1e-11);
nk_probe('cholupdate', 'B', 'downdate_ok',  1, @() cholupdate(R_spd, u_upd, '-'), 1e-11);
nk_probe('cholupdate', 'C', 'down_2out_ok', 2, @() cholupdate(R_spd, u_upd, '-'), 1e-11);
nk_probe('cholupdate', 'C', 'down_2out_p',  2, @() h_cholupdate_fail2(R_spd, [100.0; 0.0; 0.0; 0.0]), 1e-11);
nk_probe('cholupdate', 'D', 'single_plus',  1, @() cholupdate(single(R_spd), single(u_upd), '+'), 1e-5);
nk_probe_err('cholupdate', 'E', 'down_1out_fail', 1, @() cholupdate(R_spd, [100.0; 0.0; 0.0; 0.0], '-'));
nk_probe_err('cholupdate', 'E', 'bad_vec_len',    1, @() cholupdate(R_spd, [1.0; 2.0], '+'));

%% ========================================================================
%% 11. condest
%% ========================================================================
nk_probe('condest', 'A', 'dense_sq',    1, @() condest(F.sq), 1e-6);
nk_probe('condest', 'A', 'sparse_spd',  1, @() condest(F.sp_spd), 1e-6);
nk_probe('condest', 'B', 'cols_t3',     1, @() condest(F.sq, 3), 1e-6);
nk_probe('condest', 'C', 'vec_2out',    2, @() h_condest2(F.sq), 1e-6);
nk_probe('condest', 'D', 'scal_1x1',    1, @() condest(5.0), 1e-11);
nk_probe_err('condest', 'E', 'nonsquare', 1, @() condest(F.mat));
nk_probe_err('condest', 'E', 'nan_t_err', 1, @() condest(F.sq, NaN));

%% ========================================================================
%% 12. funm
%% ========================================================================
nk_probe('funm', 'A', 'exp_sq',         1, @() funm(0.2 * F.sq, @exp), 1e-10);
nk_probe('funm', 'A', 'sin_sq',         1, @() funm(0.2 * F.sq, @sin), 1e-10);
nk_probe('funm', 'A', 'cos_sq',         1, @() funm(0.2 * F.sq, @cos), 1e-10);
nk_probe('funm', 'C', 'exp_2out',       2, @() funm(0.2 * F.sq, @exp), 1e-10);
nk_probe('funm', 'D', 'log_spd',        1, @() funm(0.2 * F.spd, @log), 1e-10);
nk_probe_err('funm', 'E', 'nonsquare',    1, @() funm(F.mat, @exp));
nk_probe_err('funm', 'E', 'no_args',      1, @() funm());

%% ========================================================================
%% 13. decomposition
%% ========================================================================
nk_probe('decomposition', 'A', 'auto_mldiv',   2, @() h_decomp_solve(F.sq, F.rhs4), 1e-11);
nk_probe('decomposition', 'B', 'type_lu',      2, @() h_decomp_solve(F.sq, F.rhs4, 'lu'), 1e-11);
nk_probe('decomposition', 'B', 'type_qr_rect', 2, @() h_decomp_solve(F.mat', F.rhs4, 'qr'), 1e-11);
nk_probe('decomposition', 'B', 'type_chol',    2, @() h_decomp_solve(F.spd, F.rhs4, 'chol'), 1e-11);
nk_probe('decomposition', 'D', 'mrdiv_lu',     2, @() h_decomp_rdiv(F.sq, F.rhs4', 'lu'), 1e-11);
nk_probe('decomposition', 'D', 'singular_ill', 1, @() h_decomp_ill(diag([1.0, 2.0, 0.0]), 'lu', 'CheckCondition', false), 1e-11);
nk_probe_err('decomposition', 'E', 'chol_indef', 2, @() h_decomp_solve(SymIndef, F.rhs4, 'chol'));
nk_probe_err('decomposition', 'E', 'bad_type',   2, @() h_decomp_solve(F.sq, F.rhs4, 'badtype'));

%% ========================================================================
%% 14. polyeig
%% ========================================================================
nk_probe('polyeig', 'A', 'quad_eye3',     1, @() sort(abs(polyeig(eye(3), -3.0 * eye(3), 2.0 * eye(3)))), 1e-9);
nk_probe('polyeig', 'A', 'quad_coupled',  1, @() sort(polyeig(P0_pe, P1_pe, P2_pe)), 1e-9);
nk_probe('polyeig', 'A', 'linear_p1',     1, @() sort(polyeig(-F.spd, eye(4))), 1e-9);
nk_probe('polyeig', 'C', 'vecs_2out',     3, @() h_polyeig2(P0_pe, P1_pe, P2_pe), 1e-9);
nk_probe('polyeig', 'C', 'cond_3out',     2, @() h_polyeig3(P0_pe, P1_pe, P2_pe), 1e-9);
nk_probe_err('polyeig', 'E', 'nonsquare',     1, @() polyeig(F.mat, F.mat));
nk_probe_err('polyeig', 'E', 'size_mismatch', 1, @() polyeig(eye(2), eye(3)));

%% ========================================================================
%% 15. polyvalm
%% ========================================================================
nk_probe('polyvalm', 'A', 'quad_sq',     1, @() polyvalm([2.0, -3.0, 5.0], F.sq), 1e-11);
nk_probe('polyvalm', 'A', 'const_scal',  1, @() polyvalm(7.5, F.sq), 1e-11);
nk_probe('polyvalm', 'D', 'empty_poly',  1, @() polyvalm([], F.sq), 1e-11);
nk_probe('polyvalm', 'D', 'single_sq',   1, @() polyvalm(single([1.0, -2.0, 3.0]), F.sng_sq), 1e-5);
nk_probe('polyvalm', 'D', 'complex_sq',  1, @() polyvalm([1.0 + 1.0i, -2.0], F.cplx), 1e-11);
nk_probe_err('polyvalm', 'E', 'nonsquare', 1, @() polyvalm([1.0, 2.0], F.mat));
nk_probe_err('polyvalm', 'E', 'mat_poly',  1, @() polyvalm([1.0, 2.0; 3.0, 4.0], F.sq));

%% ========================================================================
%% 16. ordeig
%% ========================================================================
nk_probe('ordeig', 'A', 'triu_1arg',     1, @() ordeig(triu(F.sq)), 1e-11);
nk_probe('ordeig', 'A', 'gen_triu_2arg', 1, @() ordeig(triu(F.sq), triu(F.spd)), 1e-11);
nk_probe('ordeig', 'D', 'quasi_2x2',     1, @() ordeig(T_quasi), 1e-11);
nk_probe('ordeig', 'D', 'cplx_triu',     1, @() ordeig(triu(F.cplx)), 1e-11);
nk_probe_err('ordeig', 'E', 'nonsquare',     1, @() ordeig(F.mat));
nk_probe_err('ordeig', 'E', 'size_mismatch', 1, @() ordeig(triu(F.sq), eye(3)));

%% ========================================================================
%% 17. ordschur
%% ========================================================================
nk_probe('ordschur', 'A', 'sq_rhp',      3, @() h_ordschur_kw(F.sq, 'rhp'), 1e-10);
nk_probe('ordschur', 'B', 'kw_lhp',      3, @() h_ordschur_kw(A_ord, 'lhp'), 1e-10);
nk_probe('ordschur', 'B', 'kw_udi',      3, @() h_ordschur_kw(A_ord, 'udi'), 1e-10);
nk_probe('ordschur', 'B', 'kw_udo',      3, @() h_ordschur_kw(A_ord, 'udo'), 1e-10);
nk_probe('ordschur', 'D', 'log_select',  2, @() h_ordschur_sel(A_ord), 1e-10);
nk_probe_err('ordschur', 'E', 'bad_kw',      2, @() ordschur(eye(4), triu(F.sq), 'badkw'));
nk_probe_err('ordschur', 'E', 'bad_sel_len', 2, @() ordschur(eye(4), triu(F.sq), logical([1, 0])));

%% ========================================================================
%% 18. cdf2rdf
%% ========================================================================
nk_probe('cdf2rdf', 'A', 'rot2x2',       2, @() h_cdf2rdf([0.0, -1.0; 1.0, 0.0]), 1e-11);
nk_probe('cdf2rdf', 'A', 'mixed4x4',     2, @() h_cdf2rdf(A_cdf4), 1e-10);
nk_probe('cdf2rdf', 'D', 'real_spd',     2, @() h_cdf2rdf(F.spd), 1e-10);
nk_probe('cdf2rdf', 'D', 'single_rot',   2, @() h_cdf2rdf(single([0.0, -1.0; 1.0, 0.0])), 1e-5);
nk_probe_err('cdf2rdf', 'E', 'unpaired_cplx', 2, @() cdf2rdf(eye(2), diag([1.0 + 2.0i, 3.0])));
nk_probe_err('cdf2rdf', 'E', 'one_arg',       2, @() cdf2rdf(eye(2)));

%% ========================================================================
%% 19. planerot
%% ========================================================================
nk_probe('planerot', 'A', 'vec_3_4',     2, @() planerot([3.0; 4.0]), 1e-11);
nk_probe('planerot', 'A', 'vec_neg5_12', 2, @() planerot([-5.0; 12.0]), 1e-11);
nk_probe('planerot', 'D', 'zero_second', 2, @() planerot([7.0; 0.0]), 1e-11);
nk_probe('planerot', 'D', 'single_vec',  2, @() planerot(single([3.0; 4.0])), 1e-5);
nk_probe_err('planerot', 'E', 'len3_vec',  2, @() planerot([1.0; 2.0; 3.0]));
nk_probe_err('planerot', 'E', 'no_args',   2, @() planerot());

%% ========================================================================
%% 20. subspace
%% ========================================================================
nk_probe('subspace', 'A', 'angle_pi4',   1, @() subspace([1.0; 0.0; 0.0], [1.0; 1.0; 0.0]), 1e-11);
nk_probe('subspace', 'A', 'orth_pi2',    1, @() subspace([1.0; 0.0; 0.0], [0.0; 1.0; 0.0]), 1e-11);
nk_probe('subspace', 'A', 'parallel_0',  1, @() subspace([2.0; -4.0; 6.0], [-1.0; 2.0; -3.0]), 1e-11);
nk_probe('subspace', 'A', 'line_plane',  1, @() subspace([1.0; 0.0; 1.0], [1.0, 0.0; 0.0, 1.0; 0.0, 0.0]), 1e-11);
nk_probe('subspace', 'D', 'single_vecs', 1, @() subspace(single([1.0; 0.0; 0.0]), single([1.0; 1.0; 0.0])), 1e-6);
nk_probe_err('subspace', 'E', 'row_mismatch', 1, @() subspace([1.0; 0.0], [1.0; 0.0; 0.0]));
nk_probe_err('subspace', 'E', 'two_outs',     2, @() subspace([1.0; 0.0], [0.0; 1.0]));

%% ========================================================================
%% 21. ichol
%% ========================================================================
nk_probe('ichol', 'A', 'nofill_def',     2, @() h_ichol(F.sp_spd, false, struct()), 1e-11);
nk_probe('ichol', 'B', 'ict_droptol',    2, @() h_ichol(F.sp_spd, true, struct('type', 'ict', 'droptol', 1e-2)), 1e-11);
nk_probe('ichol', 'B', 'michol_on',      2, @() h_ichol(F.sp_spd, true, struct('michol', 'on')), 1e-11);
nk_probe('ichol', 'B', 'shape_upper',    2, @() h_ichol(F.sp_spd, true, struct('shape', 'upper')), 1e-11);
nk_probe_err('ichol', 'E', 'dense_err',    1, @() ichol(F.spd));
nk_probe_err('ichol', 'E', 'neg_def_err',  1, @() ichol(-F.sp_spd));

%% ========================================================================
%% 22. ilu
%% ========================================================================
nk_probe('ilu', 'A', 'nofill_2out',      2, @() h_ilu2(F.sp_spd, false, struct()), 1e-11);
nk_probe('ilu', 'B', 'crout_droptol',    2, @() h_ilu2(F.sp_spd, true, struct('type', 'crout', 'droptol', 1e-2)), 1e-11);
nk_probe('ilu', 'B', 'milu_row',         2, @() h_ilu2(F.sp_spd, true, struct('milu', 'row')), 1e-11);
nk_probe('ilu', 'C', 'ilutp_3out',       2, @() h_ilu3(F.sp_spd, struct('type', 'ilutp', 'droptol', 1e-2)), 1e-11);
nk_probe_err('ilu', 'E', 'dense_err',      2, @() ilu(F.spd));
nk_probe_err('ilu', 'E', 'nonsquare_err',  2, @() ilu(sparse(F.mat)));

%% ========================================================================
%% 23. colperm
%% ========================================================================
nk_probe('colperm', 'A', 'sp_perm_valid', 1, @() sort(colperm(F.sp)), 1e-11);
nk_probe('colperm', 'A', 'sp_uniq_order', 1, @() colperm(SpColUniq), 1e-11);
nk_probe('colperm', 'D', 'sp_rect_wide',  1, @() sort(colperm(SpColUniq')), 1e-11);
nk_probe('colperm', 'D', 'sp_empty',      1, @() colperm(sparse(0, 0)), 1e-11);
nk_probe_err('colperm', 'E', 'no_args',     1, @() colperm());
nk_probe_err('colperm', 'E', 'two_outs',    2, @() colperm(F.sp));

%% ========================================================================
%% 24. dmperm
%% ========================================================================
nk_probe('dmperm', 'A', 'sp_1out_full',   1, @() sort(dmperm(F.sp)), 1e-11);
nk_probe('dmperm', 'A', 'sp_1out_sing',   1, @() sort(dmperm(SpSing)), 1e-11);
nk_probe('dmperm', 'C', 'sp_4out_sq',     3, @() h_dmperm4(F.sp), 1e-11);
nk_probe('dmperm', 'C', 'sp_4out_rect',   3, @() h_dmperm4(sparse(F.mat)), 1e-11);
nk_probe_err('dmperm', 'E', 'no_args',      1, @() dmperm());
nk_probe_err('dmperm', 'E', 'nd3_err',      1, @() dmperm(F.nd3));

%% ========================================================================
%% 25. etree
%% ========================================================================
nk_probe('etree', 'A', 'sym_1out',        1, @() etree(F.sp_spd), 1e-11);
nk_probe('etree', 'B', 'flag_sym',        1, @() etree(F.sp_spd, 'sym'), 1e-11);
nk_probe('etree', 'B', 'flag_col',        1, @() etree(F.sp, 'col'), 1e-11);
nk_probe('etree', 'C', 'post_2out',       2, @() h_etree2(F.sp_spd), 1e-11);
nk_probe_err('etree', 'E', 'nonsquare_sym', 1, @() etree(sparse(F.mat)));
nk_probe_err('etree', 'E', 'bad_flag',      1, @() etree(F.sp_spd, 'badmode'));

%% ========================================================================
%% 26. symbfact
%% ========================================================================
nk_probe('symbfact', 'A', 'spd_1out',     1, @() symbfact(F.sp_spd), 1e-11);
nk_probe('symbfact', 'B', 'flag_sym',     1, @() symbfact(F.sp_spd, 'sym'), 1e-11);
nk_probe('symbfact', 'B', 'flag_col',     1, @() symbfact(sparse(F.mat), 'col'), 1e-11);
nk_probe('symbfact', 'B', 'flag_lo',      1, @() symbfact(F.sp_spd, 'lo'), 1e-11);
nk_probe('symbfact', 'C', 'full_5out',    4, @() h_symbfact5(F.sp_spd), 1e-11);
nk_probe_err('symbfact', 'E', 'nonsq_sym',  1, @() symbfact(sparse(F.mat), 'sym'));
nk_probe_err('symbfact', 'E', 'bad_flag',   1, @() symbfact(F.sp_spd, 'badflag'));

%% ========================================================================
%% 27. matchpairs
%% ========================================================================
nk_probe('matchpairs', 'A', 'rect_1out',    1, @() matchpairs([1.0, 10.0; 10.0, 2.0; 5.0, 6.0], 4.0), 1e-11);
nk_probe('matchpairs', 'A', 'sq_col_sort',  1, @() matchpairs([10.0, 1.0, 10.0; 1.0, 10.0, 10.0; 10.0, 10.0, 2.0], 100.0), 1e-11);
nk_probe('matchpairs', 'B', 'goal_max',     3, @() matchpairs([10.0, 1.0; 2.0, 12.0; 3.0, 4.0], 2.0, 'max'), 1e-11);
nk_probe('matchpairs', 'C', 'rect_2out',    2, @() matchpairs([1.0, 10.0; 10.0, 2.0; 5.0, 6.0], 4.0), 1e-11);
nk_probe('matchpairs', 'C', 'rect_3out',    3, @() matchpairs([1.0, 10.0; 10.0, 2.0; 5.0, 6.0], 4.0), 1e-11);
nk_probe('matchpairs', 'D', 'single_3out',  3, @() matchpairs(single([1.0, 10.0; 10.0, 2.0]), single(5.0)), 1e-5);
nk_probe_err('matchpairs', 'E', 'nan_cost',   1, @() matchpairs([1.0, NaN; 2.0, 3.0], 1.0));
nk_probe_err('matchpairs', 'E', 'bad_flag',   1, @() matchpairs([1.0, 2.0; 3.0, 4.0], 1.0, 'badflag'));

%% ========================================================================
%% 28. delaunay
%% ========================================================================
nk_probe('delaunay', 'A', 'xy_2d',        3, @() h_delaunay2d(P2_dt, true), 1e-11);
nk_probe('delaunay', 'A', 'mat_2d',       3, @() h_delaunay2d(P2_dt, false), 1e-11);
nk_probe('delaunay', 'A', 'xyz_3d',       3, @() h_delaunay3d(P3_dt, true), 1e-11);
nk_probe('delaunay', 'D', 'mat_3d',       3, @() h_delaunay3d(P3_dt, false), 1e-11);
nk_probe_err('delaunay', 'E', 'len_mismatch', 1, @() delaunay([1.0; 2.0; 3.0], [1.0; 2.0]));
nk_probe_err('delaunay', 'E', 'no_args',      1, @() delaunay());

%% ========================================================================
%% 29. dsearchn
%% ========================================================================
nk_probe('dsearchn', 'A', 'notri_1out',   1, @() dsearchn(P2_nn, PQ2_nn), 1e-11);
nk_probe('dsearchn', 'A', 'withtri_1out', 1, @() dsearchn(P2_dt, delaunay(P2_dt), [0.05, 0.05; 0.95, 0.05]), 1e-11);
nk_probe('dsearchn', 'B', 'outval_zero',  1, @() dsearchn(P2_dt, delaunay(P2_dt), [0.4, 0.4; 5.0, 5.0], 0), 1e-11);
nk_probe('dsearchn', 'C', 'notri_2out',   2, @() dsearchn(P2_nn, PQ2_nn), 1e-11);
nk_probe('dsearchn', 'D', 'pts3d_2out',   2, @() dsearchn(P3_nn, PQ3_nn), 1e-11);
nk_probe_err('dsearchn', 'E', 'col_mismatch', 1, @() dsearchn(P2_nn, [0.1, 0.2, 0.3]));
nk_probe_err('dsearchn', 'E', 'three_outs',   3, @() dsearchn(P2_nn, PQ2_nn));

%% ========================================================================
%% 30. boundary
%% ========================================================================
nk_probe('boundary', 'A', 'xy_1out_def',  1, @() boundary(xb_hull, yb_hull), 1e-11);
nk_probe('boundary', 'A', 'mat_1out_def', 1, @() boundary([xb_hull, yb_hull]), 1e-11);
nk_probe('boundary', 'B', 'shrink0_2out', 2, @() boundary(xb_pts, yb_pts, 0), 1e-11);
nk_probe('boundary', 'D', 'pts3d_hull',   3, @() h_boundary3d(P3_dt, 0), 1e-11);
nk_probe_err('boundary', 'E', 'shrink_gt1',   1, @() boundary(xb_hull, yb_hull, 1.5));
nk_probe_err('boundary', 'E', 'len_mismatch', 1, @() boundary([0.0; 1.0; 2.0], [0.0; 1.0]));

%% ========================================================================
%% 31. griddatan
%% ========================================================================
nk_probe('griddatan', 'A', 'lin3d_def',    1, @() griddatan(X3_grd, v3_grd, Xq3_in), 1e-10);
nk_probe('griddatan', 'A', 'lin2d_def',    1, @() griddatan(P2_dt, 3.0 * P2_dt(:, 1) + 4.0 * P2_dt(:, 2) - 1.0, [0.3, 0.4; 0.6, 0.5]), 1e-10);
nk_probe('griddatan', 'B', 'flag_linear',  1, @() griddatan(X3_grd, v3_grd, Xq3_in, 'linear'), 1e-10);
nk_probe('griddatan', 'B', 'flag_nearest', 1, @() griddatan(X3_grd, v3_grd, Xq3_nn, 'nearest'), 1e-11);
nk_probe('griddatan', 'D', 'oob_nan',      1, @() griddatan(X3_grd, v3_grd, [0.5, 0.5, 0.5; 2.5, 2.5, 2.5], 'linear'), 1e-10);
nk_probe_err('griddatan', 'E', 'col_mismatch', 1, @() griddatan(X3_grd, v3_grd, [0.5, 0.5]));
nk_probe_err('griddatan', 'E', 'bad_method',   1, @() griddatan(X3_grd, v3_grd, Xq3_in, 'badmethod'));

%% ========================================================================
%% 32. interpft
%% ========================================================================
nk_probe('interpft', 'A', 'row_up8',      1, @() interpft([1.0, 0.0, -1.0, 0.0], 8), 1e-11);
nk_probe('interpft', 'A', 'col_up8',      1, @() interpft([1.0; 0.0; -1.0; 0.0], 8), 1e-11);
nk_probe('interpft', 'A', 'mat_dim2',     1, @() interpft([1.0, 0.0, -1.0, 0.0; 0.0, 2.0, 0.0, -2.0], 8, 2), 1e-11);
nk_probe('interpft', 'D', 'downsample',   1, @() interpft([1.0, 2.0, 3.0, 2.0, 1.0, 0.0], 4), 1e-11);
nk_probe('interpft', 'D', 'single_row',   1, @() interpft(single([1.0, 0.0, -1.0, 0.0]), 8), 1e-5);
nk_probe_err('interpft', 'E', 'neg_ny',     1, @() interpft([1.0, 0.0, -1.0, 0.0], -4));
nk_probe_err('interpft', 'E', 'one_arg',    1, @() interpft([1.0, 2.0, 3.0]));

%% ========================================================================
%% 33. padecoef
%% ========================================================================
nk_probe('padecoef', 'A', 'ord3_2out',    2, @() padecoef(0.5, 3), 1e-10);
nk_probe('padecoef', 'A', 'def_ord1',     2, @() padecoef(0.5), 1e-11);
nk_probe('padecoef', 'A', 'ord0_2out',    2, @() padecoef(0.5, 0), 1e-11);
nk_probe('padecoef', 'C', 'ord2_1out',    1, @() padecoef(0.5, 2), 1e-11);
nk_probe('padecoef', 'D', 'zero_delay',   2, @() padecoef(0.0, 3), 1e-11);
nk_probe_err('padecoef', 'E', 'neg_delay',  2, @() padecoef(-0.5, 2));
nk_probe_err('padecoef', 'E', 'neg_order',  2, @() padecoef(0.5, -1));

%% ========================================================================
%% 34. freqspace
%% ========================================================================
nk_probe('freqspace', 'A', 'even_1out',    1, @() freqspace(8), 1e-11);
nk_probe('freqspace', 'A', 'odd_1out',     1, @() freqspace(7), 1e-11);
nk_probe('freqspace', 'A', 'vec2d_2out',   2, @() freqspace([8, 6]), 1e-11);
nk_probe('freqspace', 'B', 'whole_1out',   1, @() freqspace(8, 'whole'), 1e-11);
nk_probe('freqspace', 'B', 'meshgrid_2d',  2, @() freqspace([8, 6], 'meshgrid'), 1e-11);
nk_probe('freqspace', 'C', 'scal_2out',    2, @() freqspace(8), 1e-11);
nk_probe_err('freqspace', 'E', 'no_args',    1, @() freqspace());
nk_probe_err('freqspace', 'E', 'three_outs', 3, @() freqspace(8));

%% ========================================================================
%% 35. integral3
%% ========================================================================
nk_probe('integral3', 'A', 'box_linear',   1, @() integral3(@(x, y, z) x + 2.0 * y + 3.0 * z, 0.0, 1.0, 0.0, 1.0, 0.0, 1.0), 1e-8);
nk_probe('integral3', 'A', 'simplex_lims', 1, @() integral3(@(x, y, z) ones(size(x)), 0.0, 1.0, @(x) zeros(size(x)), @(x) 1.0 - x, @(x, y) zeros(size(x)), @(x, y) 1.0 - x - y), 1e-8);
nk_probe('integral3', 'B', 'nv_tols',      1, @() integral3(@(x, y, z) x .* y .* z, 0.0, 2.0, 0.0, 1.0, 0.0, 3.0, 'AbsTol', 1e-10, 'RelTol', 1e-8), 1e-8);
nk_probe('integral3', 'B', 'method_tiled', 1, @() integral3(@(x, y, z) x.^2 + y.^2 + z.^2, 0.0, 1.0, 0.0, 1.0, 0.0, 1.0, 'Method', 'tiled'), 1e-8);
nk_probe('integral3', 'D', 'complex_fun',  1, @() integral3(@(x, y, z) x + 1.0i * y, 0.0, 1.0, 0.0, 2.0, 0.0, 1.0), 1e-8);
nk_probe_err('integral3', 'E', 'not_fhandle', 1, @() integral3(123.0, 0.0, 1.0, 0.0, 1.0, 0.0, 1.0));
nk_probe_err('integral3', 'E', 'bad_method',  1, @() integral3(@(x, y, z) x, 0.0, 1.0, 0.0, 1.0, 0.0, 1.0, 'Method', 'badmethod'));

%% ========================================================================
%% 36. quad2d
%% ========================================================================
nk_probe('quad2d', 'A', 'box_1out',       1, @() quad2d(@(x, y) x.^2 + y.^2, 0.0, 1.0, 0.0, 1.0), 1e-8);
nk_probe('quad2d', 'A', 'tri_varlim',     1, @() quad2d(@(x, y) x + y, 0.0, 1.0, 0.0, @(x) 1.0 - x), 1e-8);
nk_probe('quad2d', 'B', 'nv_tols',        1, @() quad2d(@(x, y) exp(x + y), 0.0, 1.0, 0.0, 1.0, 'AbsTol', 1e-10, 'RelTol', 1e-8), 1e-8);
nk_probe('quad2d', 'C', 'box_2out_err',   2, @() quad2d(@(x, y) x.^2 + y.^2, 0.0, 1.0, 0.0, 1.0), 1e-8);
nk_probe('quad2d', 'D', 'complex_fun',    1, @() quad2d(@(x, y) x + 1.0i * y, 0.0, 1.0, 0.0, 2.0), 1e-8);
nk_probe_err('quad2d', 'E', 'inf_limit',    1, @() quad2d(@(x, y) exp(-x.^2 - y.^2), 0.0, Inf, 0.0, 1.0));
nk_probe_err('quad2d', 'E', 'not_fhandle',  1, @() quad2d(42.0, 0.0, 1.0, 0.0, 1.0));

%% ========================================================================
%% 37. histcounts2
%% ========================================================================
nk_probe('histcounts2', 'A', 'edges_1out',  1, @() histcounts2(hx_pts, hy_pts, [0.0, 1.0, 2.0], [0.0, 1.0, 2.0]), 1e-11);
nk_probe('histcounts2', 'A', 'nbins_3out',  3, @() histcounts2([0.0, 1.0, 2.0, 3.0], [0.0, 2.0, 4.0, 6.0], [2, 3]), 1e-11);
nk_probe('histcounts2', 'B', 'norm_prob',   1, @() histcounts2(hx_pts, hy_pts, [0.0, 1.0, 2.0], [0.0, 1.0, 2.0], 'Normalization', 'probability'), 1e-11);
nk_probe('histcounts2', 'B', 'norm_cdens',  1, @() histcounts2(hx_pts, hy_pts, [0.0, 1.0, 3.0], [0.0, 1.0, 2.0], 'Normalization', 'countdensity'), 1e-11);
nk_probe('histcounts2', 'C', 'edges_2out',  2, @() histcounts2(hx_pts, hy_pts, [0.0, 1.0, 2.0], [0.0, 1.0, 2.0]), 1e-11);
nk_probe('histcounts2', 'C', 'edges_3out',  3, @() histcounts2(hx_pts, hy_pts, [0.0, 1.0, 2.0], [0.0, 1.0, 2.0]), 1e-11);
nk_probe('histcounts2', 'D', 'bins_5out',   5, @() histcounts2([0.5, NaN, 5.0, 1.5], [0.5, 0.5, 0.5, 1.5], [0.0, 1.0, 2.0], [0.0, 1.0, 2.0]), 1e-11);
nk_probe_err('histcounts2', 'E', 'size_mismatch', 1, @() histcounts2([1.0, 2.0, 3.0], [1.0, 2.0], [0.0, 2.0, 4.0], [0.0, 2.0, 4.0]));
nk_probe_err('histcounts2', 'E', 'bad_edges',     1, @() histcounts2([1.0, 2.0], [1.0, 2.0], [2.0, 1.0, 0.0], [0.0, 1.0, 2.0]));

%% ========================================================================
%% Local canonical helper functions (sign- and ordering-invariant)
%% ========================================================================

function [sz, ok] = h_ldl2(A)
    [L, D] = ldl(A);
    sz = [size(L), size(D)];
    rec_ok = norm(L * D * L' - A, 'fro') < 1e-11;
    sym_ok = norm(D - D', 'fro') < 1e-12;
    blk_ok = (norm(tril(D, -2), 'fro') == 0) && (norm(triu(D, 2), 'fro') == 0);
    ok = logical([rec_ok, sym_ok, blk_ok]);
end

function [sz, ok] = h_ldl3_mat(A, uplo)
    uplo_c = char(uplo);
    if strcmp(uplo_c, 'default')
        [L, D, P] = ldl(A);
    else
        [L, D, P] = ldl(A, uplo);
    end
    n = size(A, 1);
    sz = [size(L), size(D), size(P)];
    rec_ok = norm(P' * A * P - L * D * L', 'fro') < 1e-11;
    if strcmp(uplo_c, 'upper')
        tri_ok = istriu(L);
    else
        tri_ok = istril(L);
    end
    perm_ok = norm(P' * P - eye(n), 'fro') < 1e-12;
    blk_ok = (norm(tril(D, -2), 'fro') == 0) && (norm(triu(D, 2), 'fro') == 0);
    ok = logical([rec_ok, tri_ok, perm_ok, blk_ok]);
end

function [p_sorted, ok] = h_ldl3_vec(A, uplo)
    [L, D, p] = ldl(A, uplo, 'vector');
    n = size(A, 1);
    p_sorted = sort(p(:)).';
    rec_ok = norm(A(p, p) - L * D * L', 'fro') < 1e-11;
    if strcmp(char(uplo), 'upper')
        tri_ok = istriu(L);
    else
        tri_ok = istril(L);
    end
    blk_ok = (norm(tril(D, -2), 'fro') == 0) && (norm(triu(D, 2), 'fro') == 0);
    ok = logical([isequal(p_sorted, 1:n), rec_ok, tri_ok, blk_ok]);
end

function [sz, ok] = h_cholupdate_fail2(R, x)
    [R1, p] = cholupdate(R, x, '-');
    sz = size(R1);
    ok = logical([p > 0, isequal(sz, size(R))]);
end

function [c, ok] = h_condest2(A)
    [c, v] = condest(A);
    rel = abs(norm(A * v, 1) - norm(A, 1) / c) / max(1.0, norm(A, 1));
    ok = logical([numel(v) == size(A, 1), abs(norm(v, 1) - 1.0) < 1e-10, rel < 1e-9]);
end

function [y, ill] = h_decomp_solve(A, b, varargin)
    dA = decomposition(A, varargin{:});
    y = dA \ b;
    ill = logical(isIllConditioned(dA));
end

function [y, ill] = h_decomp_rdiv(A, b_row, dtype)
    dA = decomposition(A, dtype);
    y = b_row / dA;
    ill = logical(isIllConditioned(dA));
end

function ill = h_decomp_ill(A, varargin)
    dA = decomposition(A, varargin{:});
    ill = logical(isIllConditioned(dA));
end

function [e_abs_sorted, sz, ok] = h_polyeig2(A0, A1, A2)
    [X, e] = polyeig(A0, A1, A2);
    sz = [size(X), size(e)];
    e_abs_sorted = sort(abs(e));
    m = numel(e);
    max_res = 0.0;
    scale = norm(A0, 'fro') + norm(A1, 'fro') + norm(A2, 'fro');
    for k = 1:m
        xk = X(:, k);
        rk = norm((A0 + e(k) * A1 + (e(k)^2) * A2) * xk) / (scale * max(1e-15, norm(xk)));
        if rk > max_res
            max_res = rk;
        end
    end
    ok = logical([norm(X, 'fro') > 0, max_res < 1e-9]);
end

function [e_abs_sorted, ok] = h_polyeig3(A0, A1, A2)
    [X, e, s] = polyeig(A0, A1, A2);
    e_abs_sorted = sort(abs(e));
    ok = logical([size(X, 2) == numel(e), numel(s) == numel(e), all(s >= 0)]);
end

function [sz, n_sel, ok] = h_ordschur_kw(A, kw)
    [U, T] = schur(A);
    [US, TS] = ordschur(U, T, kw);
    n = size(A, 1);
    sz = [size(US), size(TS)];
    e = ordeig(TS);
    kw_c = char(kw);
    if strcmp(kw_c, 'lhp')
        mask = real(e) < 0;
    elseif strcmp(kw_c, 'rhp')
        mask = real(e) > 0;
    elseif strcmp(kw_c, 'udi')
        mask = abs(e) < 1;
    else
        mask = abs(e) > 1;
    end
    n_sel = double(sum(mask));
    ord_ok = all(mask(1:n_sel)) && ~any(mask(n_sel+1:end));
    rec_ok = norm(US * TS * US' - A, 'fro') < 1e-10;
    orth_ok = norm(US' * US - eye(n), 'fro') < 1e-11;
    tri_ok = norm(tril(TS, -2), 'fro') < 1e-12;
    ok = logical([ord_ok, rec_ok, orth_ok, tri_ok]);
end

function [top_eig, ok] = h_ordschur_sel(A)
    [U, T] = schur(A);
    sel = real(ordeig(T)) > 2.0;
    [US, TS] = ordschur(U, T, sel);
    n = size(A, 1);
    e = ordeig(TS);
    top_eig = real(e(1));
    rec_ok = norm(US * TS * US' - A, 'fro') < 1e-10;
    orth_ok = norm(US' * US - eye(n), 'fro') < 1e-11;
    ok = logical([sum(sel) == 1, rec_ok, orth_ok]);
end

function [A_rec, ok] = h_cdf2rdf(A)
    [V, D] = eig(A);
    [Vr, Dr] = cdf2rdf(V, D);
    A_rec = Vr * Dr / Vr;
    blk_ok = (norm(tril(Dr, -2), 'fro') == 0) && (norm(triu(Dr, 2), 'fro') == 0);
    tol_rec = 1e-10;
    if isa(A, 'single')
        tol_rec = 1e-4;
    end
    rec_ok = norm(A_rec - A, 'fro') < tol_rec;
    ok = logical([isreal(Vr), isreal(Dr), blk_ok, rec_ok]);
end

function [stats, ok] = h_ichol(A, use_opts, opts)
    if use_opts
        L = ichol(A, opts);
    else
        L = ichol(A);
    end
    is_up = use_opts && isfield(opts, 'shape') && strcmp(opts.shape, 'upper');
    if is_up
        tri_ok = istriu(L);
        approx_A = L' * L;
    else
        tri_ok = istril(L);
        approx_A = L * L';
    end
    stats = [double(size(L)), double(nnz(L))];
    pos_diag = all(full(diag(L)) > 0);
    rel_err = norm(full(approx_A - A), 'fro') / norm(full(A), 'fro');
    if use_opts && isfield(opts, 'michol') && strcmp(opts.michol, 'on')
        e = ones(size(A, 1), 1);
        rsum_ok = norm(full(approx_A * e - A * e)) < 1e-10;
    else
        rsum_ok = true;
    end
    ok = logical([issparse(L), tri_ok, pos_diag, rel_err < 0.5, rsum_ok]);
end

function [sz, ok] = h_ilu2(A, use_opts, opts)
    if use_opts
        [L, U] = ilu(A, opts);
    else
        [L, U] = ilu(A);
    end
    n = size(A, 1);
    sz = [double(size(L)), double(size(U))];
    unit_l = norm(full(diag(L)) - ones(n, 1)) < 1e-12;
    rel_err = norm(full(L * U - A), 'fro') / norm(full(A), 'fro');
    ok = logical([issparse(L), issparse(U), istril(L), istriu(U), unit_l, rel_err < 0.5]);
end

function [sz, ok] = h_ilu3(A, opts)
    [L, U, P] = ilu(A, opts);
    n = size(A, 1);
    sz = [double(size(L)), double(size(U)), double(size(P))];
    unit_l = norm(full(diag(L)) - ones(n, 1)) < 1e-12;
    perm_ok = issparse(P) && (norm(full(P' * P) - eye(n), 'fro') < 1e-12);
    rel_err = norm(full(L * U - P * A), 'fro') / norm(full(A), 'fro');
    ok = logical([issparse(L), issparse(U), istril(L), istriu(U), unit_l, perm_ok, rel_err < 0.1]);
end

function [p_sorted, q_sorted, ok] = h_dmperm4(A)
    [p, q, r, s] = dmperm(A);
    [m, n] = size(A);
    p_sorted = sort(p);
    q_sorted = sort(q);
    perm_ok = isequal(p_sorted, 1:m) && isequal(q_sorted, 1:n);
    bnd_ok = (r(1) == 1) && (r(end) == m + 1) && (s(1) == 1) && (s(end) == n + 1) && ...
             (numel(r) == numel(s)) && all(diff(r) >= 0) && all(diff(s) >= 0);
    B = A(p, q);
    btri_ok = true;
    nb = numel(r) - 1;
    for k = 1:nb
        if r(k+1) <= m && s(k) <= s(k+1) - 1
            if nnz(B(r(k+1):m, s(k):(s(k+1) - 1))) ~= 0
                btri_ok = false;
            end
        end
    end
    ok = logical([perm_ok, bnd_ok, btri_ok]);
end

function [parent, ok] = h_etree2(A)
    [parent, post] = etree(A);
    n = numel(parent);
    perm_ok = isequal(sort(post), 1:n);
    inv_post = zeros(1, n);
    if perm_ok
        inv_post(post) = 1:n;
    end
    ord_ok = perm_ok;
    for k = 1:n
        if parent(k) > 0 && ord_ok
            if inv_post(k) >= inv_post(parent(k))
                ord_ok = false;
            end
        end
    end
    ok = logical([perm_ok, ord_ok]);
end

function [count, h, parent, ok] = h_symbfact5(A)
    [count, h, parent, post, R] = symbfact(A);
    n = size(A, 1);
    ok = logical([isequal(sort(post), 1:n), issparse(R), istriu(R), nnz(R) == sum(count)]);
end

function [sz, total_area, ok] = h_delaunay2d(P, use_xy)
    if use_xy
        DT = delaunay(P(:, 1), P(:, 2));
    else
        DT = delaunay(P);
    end
    sz = size(DT);
    n = size(P, 1);
    idx_ok = all(DT(:) >= 1) && all(DT(:) <= n);
    total_area = 0.0;
    distinct_ok = true;
    for k = 1:size(DT, 1)
        r = DT(k, :);
        if numel(r) ~= 3 || r(1) == r(2) || r(2) == r(3) || r(1) == r(3)
            distinct_ok = false;
        end
        v1 = P(r(2), :) - P(r(1), :);
        v2 = P(r(3), :) - P(r(1), :);
        total_area = total_area + 0.5 * abs(v1(1) * v2(2) - v1(2) * v2(1));
    end
    ok = logical([size(DT, 2) == 3, size(DT, 1) >= 2, idx_ok, distinct_ok]);
end

function [sz_cols, total_vol, ok] = h_delaunay3d(P, use_xyz)
    if use_xyz
        DT = delaunay(P(:, 1), P(:, 2), P(:, 3));
    else
        DT = delaunay(P);
    end
    sz_cols = size(DT, 2);
    n = size(P, 1);
    idx_ok = all(DT(:) >= 1) && all(DT(:) <= n);
    total_vol = 0.0;
    for k = 1:size(DT, 1)
        r = DT(k, :);
        M = [P(r(2), :) - P(r(1), :);
             P(r(3), :) - P(r(1), :);
             P(r(4), :) - P(r(1), :)];
        total_vol = total_vol + abs(det(M)) / 6.0;
    end
    ok = logical([sz_cols == 4, size(DT, 1) >= 2, idx_ok]);
end

function [ncols, vol, ok] = h_boundary3d(P, s)
    [K, vol] = boundary(P, s);
    ncols = size(K, 2);
    n = size(P, 1);
    ok = logical([ncols == 3, size(K, 1) >= 4, all(K(:) >= 1 & K(:) <= n)]);
end
