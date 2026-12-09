% SPDX-License-Identifier: 0BSD
% 5-Axis MATLAB R2025b API conformance suite: Matrix factorizations, eigensystems & linear solvers.
% Functions: lu, chol, qr, svd, gsvd, eig, schur, rsf2csf, hess, qz, balance,
%            orth, null, inv, pinv, linsolve, sylvester.

F = nk_api_fixtures();

% Well-posed auxiliary matrices with strictly separated pivots, singular values, and eigenvalues:
SqSwap = F.sq([3, 1, 4, 2], :);
CplxWell = F.cplx + diag([3.0, 2.0, 1.0]);
HpdCplx = F.cplx' * F.cplx + 2.0 * eye(3);
B_spd = [4.0, 0.5, -0.2, 0.1;
         0.5, 3.5,  0.4, -0.3;
        -0.2, 0.4,  5.0,  0.2;
         0.1, -0.3, 0.2,  3.0];

IndefMat = [4.0,  2.0,  2.0, 0.0;
            2.0, 10.0,  5.0, 1.0;
            2.0,  5.0, -1.0, 2.0;
            0.0,  1.0,  2.0, 7.0];

SymIndef = [3.0,  1.0, -0.5, 0.2;
            1.0, -2.5,  0.4, -0.3;
           -0.5,  0.4,  4.0, 0.6;
            0.2, -0.3,  0.6, -1.8];

% 6x4 matrix with strictly separated column norms (unique QR pivot order [3, 1, 4, 2]):
A_piv = [ 4.00,  0.10, 20.00,  1.00;
          3.00,  0.20, -15.00, 1.00;
         -2.00, -0.10, 25.00,  1.00;
          5.00,  0.15, 10.00, -1.00;
          1.00, -0.05, -30.00, 1.00;
         -3.00,  0.10, 12.00,  1.00];

% 6x4 and 5x4 full-column-rank pair for gsvd:
A_gsvd = [ 1.8, -0.5,  0.3,  0.2;
          -0.4,  2.1,  0.6, -0.3;
           0.7,  0.2, -1.5,  0.4;
           0.1, -0.8,  0.4,  1.9;
          -0.6,  0.3,  0.9, -0.5;
           0.5,  0.4, -0.2,  0.7];
B_gsvd = [ 2.0,  0.3, -0.4,  0.1;
          -0.2,  1.6,  0.5, -0.3;
           0.4, -0.5,  1.8,  0.2;
           0.1,  0.2, -0.3,  1.5;
          -0.3,  0.6,  0.2,  0.8];

% Real matrix with two distinct complex-conjugate eigenvalue pairs (1 +- 2i, 3.5 +- 1.5i):
RotSkew = [1.0, -2.0,  0.3,  0.1;
           2.0,  1.0, -0.2,  0.4;
           0.0,  0.0,  3.5, -1.5;
           0.0,  0.0,  1.5,  3.5];

% Badly scaled similarity transform of F.sq for balance:
D_scale = diag([1.0, 64.0, 4096.0, 0.03125]);
A_unbal = D_scale \ F.sq * D_scale;

% Rank-2 4x5 matrix and perturbed near-rank-2 matrix for orth / null / pinv tol:
B_rows2 = [1.0,  0.0,  2.0, -1.0,  3.0;
           0.0,  1.0, -1.0,  2.0,  1.0];
Comb2   = [1.0,  2.0;
          -1.0,  1.0;
           2.0, -1.0;
           0.5,  1.5];
M_rk2   = Comb2 * B_rows2;
E_pert  = [0.0; 1.0; 1.0; -1.0] * [2.0, -1.0, 0.0, 1.0, -1.0];
M_near  = M_rk2 + 1e-4 * E_pert;

%% ========================================================================
%% 1. lu
%% ========================================================================
nk_probe('lu', 'A', 'sq_1out',        1, @() lu(SqSwap), 1e-11);
nk_probe('lu', 'A', 'rect_wide_2out', 2, @() lu(F.mat), 1e-11);
nk_probe('lu', 'A', 'rect_tall_3out', 3, @() lu(F.mat'), 1e-11);
nk_probe('lu', 'B', 'flag_matrix',    3, @() lu(SqSwap, 'matrix'), 1e-11);
nk_probe('lu', 'B', 'flag_vector',    3, @() lu(SqSwap, 'vector'), 1e-11);
nk_probe('lu', 'B', 'flag_str_vec',   3, @() lu(SqSwap, "vector"), 1e-11);
nk_probe('lu', 'C', 'dense_2out',     2, @() lu(SqSwap), 1e-11);
nk_probe('lu', 'C', 'dense_3out',     3, @() lu(SqSwap), 1e-11);
nk_probe('lu', 'C', 'sp_3out_mat',    3, @() h_sp_lu3(F.sp, 'matrix'), 1e-11);
nk_probe('lu', 'C', 'sp_3out_vec',    3, @() h_sp_lu3(F.sp, 'vector'), 1e-11);
nk_probe('lu', 'C', 'sp_4out_mat',    3, @() h_sp_lu4(F.sp, 'matrix'), 1e-11);
nk_probe('lu', 'C', 'sp_4out_vec',    3, @() h_sp_lu4(F.sp, 'vector'), 1e-11);
nk_probe('lu', 'C', 'sp_5out_mat',    3, @() h_sp_lu5(F.sp), 1e-11);
nk_probe('lu', 'D', 'single_3out',    3, @() lu(single(SqSwap)), 1e-5);
nk_probe('lu', 'D', 'complex_3out',   3, @() lu(CplxWell), 1e-11);
nk_probe('lu', 'D', 'empty_2out',     2, @() lu(F.e00), 1e-11);
nk_probe_err('lu', 'E', 'no_args',       1, @() lu());
nk_probe_err('lu', 'E', 'bad_flag',      3, @() lu(F.sq, 'badflag'));
nk_probe_err('lu', 'E', 'dense_4out',    4, @() lu(F.sq));
nk_probe_err('lu', 'E', 'nd3_err',       2, @() lu(F.nd3));

%% ========================================================================
%% 2. chol
%% ========================================================================
nk_probe('chol', 'A', 'spd_1out',         1, @() chol(F.spd), 1e-11);
nk_probe('chol', 'B', 'flag_upper',       1, @() chol(F.spd, 'upper'), 1e-11);
nk_probe('chol', 'B', 'flag_lower',       1, @() chol(F.spd, 'lower'), 1e-11);
nk_probe('chol', 'B', 'flag_str_lower',   1, @() chol(F.spd, "lower"), 1e-11);
nk_probe('chol', 'C', 'spd_2out_upper',   2, @() chol(F.spd), 1e-11);
nk_probe('chol', 'C', 'spd_2out_lower',   2, @() chol(F.spd, 'lower'), 1e-11);
nk_probe('chol', 'C', 'indef_2out',       2, @() chol(IndefMat), 1e-11);
nk_probe('chol', 'C', 'sp_3out_default',  3, @() h_sp_chol3(F.sp_spd, 'upper', 'matrix'), 1e-11);
nk_probe('chol', 'C', 'sp_3out_low_vec',  3, @() h_sp_chol3(F.sp_spd, 'lower', 'vector'), 1e-11);
nk_probe('chol', 'D', 'sp_1out',          1, @() chol(F.sp_spd), 1e-11);
nk_probe('chol', 'D', 'single_spd',       1, @() chol(single(F.spd)), 1e-5);
nk_probe('chol', 'D', 'complex_hpd',      1, @() chol(HpdCplx), 1e-11);
nk_probe_err('chol', 'E', 'indef_1out',   1, @() chol(IndefMat));
nk_probe_err('chol', 'E', 'nonsquare',    1, @() chol(F.mat));
nk_probe_err('chol', 'E', 'bad_flag',     1, @() chol(F.spd, 'badflag'));

%% ========================================================================
%% 3. qr
%% ========================================================================
nk_probe('qr', 'A', 'sq_1out',           2, @() h_qr1(F.sq), 1e-11);
nk_probe('qr', 'A', 'tall_1out_econ0',   2, @() h_qr1_econ(F.mat', 0), 1e-11);
nk_probe('qr', 'A', 'tall_2out',         2, @() h_qr2(F.mat', 'full'), 1e-11);
nk_probe('qr', 'A', 'wide_2out',         2, @() h_qr2(F.mat, 'full'), 1e-11);
nk_probe('qr', 'B', 'tall_2out_zero',    2, @() h_qr2(F.mat', 0), 1e-11);
nk_probe('qr', 'B', 'tall_2out_econ',    2, @() h_qr2(F.mat', 'econ'), 1e-11);
nk_probe('qr', 'B', 'wide_2out_econ',    2, @() h_qr2(F.mat, 'econ'), 1e-11);
nk_probe('qr', 'B', 'str_econ',          2, @() h_qr2(F.mat', "econ"), 1e-11);
nk_probe('qr', 'C', 'piv_3out_mat',      3, @() h_qr3(A_piv, 'full_mat'), 1e-11);
nk_probe('qr', 'C', 'piv_3out_flag_mat', 3, @() h_qr3(A_piv, 'matrix'), 1e-11);
nk_probe('qr', 'C', 'piv_3out_vec',      3, @() h_qr3(A_piv, 'vector'), 1e-11);
nk_probe('qr', 'C', 'piv_3out_zero',     3, @() h_qr3(A_piv, 'zero'), 1e-11);
nk_probe('qr', 'C', 'piv_3out_econ_vec', 3, @() h_qr3(A_piv, 'econ_vec'), 1e-11);
nk_probe('qr', 'C', 'piv_3out_econ_mat', 3, @() h_qr3(A_piv, 'econ_mat'), 1e-11);
nk_probe('qr', 'D', 'single_2out',       2, @() h_qr2(F.sng_sq, 'full'), 1e-5);
nk_probe('qr', 'D', 'complex_2out',      2, @() h_qr2(CplxWell, 'full'), 1e-11);
nk_probe('qr', 'D', 'sparse_2out',       2, @() h_sp_qr2(F.sp), 1e-11);
nk_probe('qr', 'D', 'empty_2out',        2, @() qr(F.e00), 1e-11);
nk_probe_err('qr', 'E', 'no_args',       1, @() qr());
nk_probe_err('qr', 'E', 'bad_flag',      2, @() qr(F.sq, 'badflag'));
nk_probe_err('qr', 'E', 'too_many_outs', 4, @() qr(F.sq));

%% ========================================================================
%% 4. svd
%% ========================================================================
nk_probe('svd', 'A', 'sq_1out',           1, @() svd(F.sq), 1e-11);
nk_probe('svd', 'A', 'wide_1out',         1, @() svd(F.mat), 1e-11);
nk_probe('svd', 'A', 'tall_1out',         1, @() svd(F.mat'), 1e-11);
nk_probe_err('svd', 'E', 'two_mat_bad_opt_err', 1, @() svd(F.sq, F.spd));
nk_probe('svd', 'B', 'str_econ_3out',     3, @() h_svd3(F.mat', "econ", 'matrix'), 1e-11);
nk_probe('svd', 'B', 'zero_3out_tall',    3, @() h_svd3(F.mat', 0, 'matrix'), 1e-11);
nk_probe('svd', 'B', 'econ_3out_tall',    3, @() h_svd3(F.mat', 'econ', 'matrix'), 1e-11);
nk_probe('svd', 'B', 'econ_3out_wide',    3, @() h_svd3(F.mat, 'econ', 'matrix'), 1e-11);
nk_probe('svd', 'B', 'econ_vec_3out',     3, @() h_svd3(F.mat', 'econ', 'vector'), 1e-11);
nk_probe('svd', 'B', 'str_vec_3out',      3, @() h_svd3(F.sq, 'full', "vector"), 1e-11);
nk_probe('svd', 'C', 'sq_2out',           2, @() h_svd2(F.sq), 1e-11);
nk_probe('svd', 'C', 'sq_3out_full',      3, @() h_svd3(F.sq, 'full', 'matrix'), 1e-11);
nk_probe('svd', 'D', 'single_1out',       1, @() svd(F.sng), 1e-5);
nk_probe('svd', 'D', 'single_3out_econ',  3, @() h_svd3(F.sng, 'econ', 'matrix'), 1e-4);
nk_probe('svd', 'D', 'complex_1out',      1, @() svd(F.cplx), 1e-11);
nk_probe('svd', 'D', 'complex_3out',      3, @() h_svd3(F.cplx, 'full', 'matrix'), 1e-11);
nk_probe('svd', 'D', 'empty_00',          1, @() svd(F.e00), 1e-11);
nk_probe('svd', 'D', 'empty_03',          1, @() svd(F.e03), 1e-11);
nk_probe_err('svd', 'E', 'no_args',       1, @() svd());
nk_probe_err('svd', 'E', 'bad_flag',      3, @() svd(F.sq, 'badflag'));
nk_probe_err('svd', 'E', 'nd3_err',       1, @() svd(F.nd3));
nk_probe_err('svd', 'E', 'too_many_outs', 4, @() svd(F.sq));

%% ========================================================================
%% 5. gsvd
%% ========================================================================
nk_probe('gsvd', 'A', 'pair_1out',      1, @() sort(gsvd(A_gsvd, B_gsvd)), 1e-10);
nk_probe('gsvd', 'B', 'econ_zero_5out', 3, @() h_gsvd5(A_gsvd, B_gsvd, 0), 1e-10);
nk_probe('gsvd', 'B', 'econ_flag_5out', 3, @() h_gsvd5(A_gsvd, B_gsvd, 'econ'), 1e-10);
nk_probe('gsvd', 'C', 'full_5out',      3, @() h_gsvd5(A_gsvd, B_gsvd, 'full'), 1e-10);
nk_probe('gsvd', 'D', 'complex_1out',   1, @() sort(gsvd(CplxWell, HpdCplx)), 1e-10);
nk_probe_err('gsvd', 'E', 'one_arg',    1, @() gsvd(F.sq));
nk_probe_err('gsvd', 'E', 'col_mismatch', 1, @() gsvd(F.mat', F.sq));

%% ========================================================================
%% 6. eig
%% ========================================================================
nk_probe('eig', 'A', 'sym_1out',          1, @() sort(eig(F.spd)), 1e-11);
nk_probe('eig', 'A', 'gen_sq_1out',       1, @() h_eig_sort(eig(F.sq)), 1e-11);
nk_probe('eig', 'A', 'gen_pencil_1out',   1, @() sort(eig(F.spd, B_spd)), 1e-11);
nk_probe('eig', 'B', 'flag_balance',      1, @() h_eig_sort(eig(A_unbal, 'balance')), 1e-10);
nk_probe('eig', 'B', 'flag_nobalance',    1, @() h_eig_sort(eig(F.sq, 'nobalance')), 1e-11);
nk_probe('eig', 'B', 'flag_matrix_1out',  1, @() sort(diag(eig(F.spd, 'matrix'))), 1e-11);
nk_probe('eig', 'B', 'flag_vector_2out',  2, @() h_eig2(F.spd, 'vector'), 1e-11);
nk_probe('eig', 'B', 'gen_chol_vec_2out', 2, @() h_geig2(F.spd, B_spd, 'chol_vec'), 1e-11);
nk_probe('eig', 'B', 'gen_qz_2out',       2, @() h_geig2(F.sq, B_spd, 'qz_mat'), 1e-11);
nk_probe('eig', 'C', 'std_2out_mat',      2, @() h_eig2(F.sq, 'matrix'), 1e-11);
nk_probe('eig', 'C', 'std_3out_mat',      3, @() h_eig3(F.sq, 'matrix'), 1e-10);
nk_probe('eig', 'C', 'std_3out_vec',      3, @() h_eig3(F.sq, 'vector'), 1e-10);
nk_probe('eig', 'C', 'gen_2out_mat',      2, @() h_geig2(F.spd, B_spd, 'default'), 1e-11);
nk_probe('eig', 'C', 'gen_3out_mat',      3, @() h_geig3(F.spd, B_spd), 1e-10);
nk_probe('eig', 'D', 'rotskew_1out',      1, @() h_eig_sort(eig(RotSkew)), 1e-11);
nk_probe('eig', 'D', 'complex_1out',      1, @() h_eig_sort(eig(F.cplx)), 1e-11);
nk_probe('eig', 'D', 'single_sym_1out',   1, @() sort(eig(single(F.spd))), 1e-5);
nk_probe('eig', 'D', 'empty_1out',        1, @() eig(F.e00), 1e-11);
nk_probe_err('eig', 'E', 'no_args',       1, @() eig());
nk_probe_err('eig', 'E', 'nonsquare',     1, @() eig(F.mat));
nk_probe_err('eig', 'E', 'bad_flag',      1, @() eig(F.sq, 'badflag'));
nk_probe_err('eig', 'E', 'size_mismatch', 1, @() eig(F.sq, F.cplx));

%% ========================================================================
%% 7. schur & 8. rsf2csf
%% ========================================================================
nk_probe('schur', 'A', 'sq_1out',          2, @() h_schur1(F.sq, 'default'), 1e-11);
nk_probe('schur', 'B', 'rotskew_real_1',   2, @() h_schur1(RotSkew, 'real'), 1e-11);
nk_probe('schur', 'B', 'rotskew_cplx_1',   2, @() h_schur1(RotSkew, 'complex'), 1e-11);
nk_probe('schur', 'B', 'str_complex_2',    2, @() h_schur2(RotSkew, "complex"), 1e-11);
nk_probe('schur', 'C', 'rotskew_2out_re',  2, @() h_schur2(RotSkew, 'real'), 1e-11);
nk_probe('schur', 'C', 'rotskew_2out_cx',  2, @() h_schur2(RotSkew, 'complex'), 1e-11);
nk_probe('schur', 'D', 'complex_2out',     2, @() h_schur2(F.cplx, 'default'), 1e-11);
nk_probe('schur', 'D', 'single_2out',      2, @() h_schur2(F.sng_sq, 'default'), 1e-4);
nk_probe_err('schur', 'E', 'no_args',      1, @() schur());
nk_probe_err('schur', 'E', 'nonsquare',    1, @() schur(F.mat));
nk_probe_err('schur', 'E', 'bad_flag',     1, @() schur(F.sq, 'badflag'));

nk_probe('rsf2csf', 'A', 'rotskew_conv',   2, @() h_rsf2csf(RotSkew), 1e-11);
nk_probe('rsf2csf', 'C', 'real_sq_conv',   2, @() h_rsf2csf(F.sq), 1e-11);
nk_probe('rsf2csf', 'D', 'single_conv',    2, @() h_rsf2csf(single(RotSkew)), 1e-4);
nk_probe_err('rsf2csf', 'E', 'one_arg',    2, @() rsf2csf(F.sq));
nk_probe_err('rsf2csf', 'E', 'nonsquare',  2, @() rsf2csf(F.mat, F.mat));

%% ========================================================================
%% 9. hess
%% ========================================================================
nk_probe('hess', 'A', 'sq_1out',          2, @() h_hess1(F.sq), 1e-11);
nk_probe('hess', 'C', 'sq_2out',          2, @() h_hess2(F.sq), 1e-11);
nk_probe('hess', 'D', 'complex_2out',     2, @() h_hess2(CplxWell), 1e-11);
nk_probe('hess', 'D', 'single_2out',      2, @() h_hess2(F.sng_sq), 1e-4);
nk_probe('hess', 'D', 'empty_1out',       1, @() hess(F.e00), 1e-11);
nk_probe_err('hess', 'E', 'no_args',      1, @() hess());
nk_probe_err('hess', 'E', 'nonsquare',    1, @() hess(F.mat));
nk_probe_err('hess', 'E', 'too_many_out', 3, @() hess(F.sq));

%% ========================================================================
%% 10. qz
%% ========================================================================
nk_probe('qz', 'A', 'pair_2out',         2, @() h_qz2(F.sq, B_spd, 'default'), 1e-10);
nk_probe('qz', 'B', 'flag_real_4out',    3, @() h_qz4(RotSkew, B_spd, 'real'), 1e-10);
nk_probe('qz', 'B', 'flag_cplx_4out',    3, @() h_qz4(RotSkew, B_spd, 'complex'), 1e-10);
nk_probe('qz', 'B', 'str_cplx_4out',     3, @() h_qz4(RotSkew, B_spd, "complex"), 1e-10);
nk_probe('qz', 'C', 'default_4out',      3, @() h_qz4(F.sq, B_spd, 'default'), 1e-10);
nk_probe('qz', 'C', 'symdef_6out',       3, @() h_qz6(F.spd, B_spd, 'default'), 1e-10);
nk_probe('qz', 'C', 'general_6out_cplx', 3, @() h_qz6(F.sq, B_spd, 'complex'), 1e-10);
nk_probe('qz', 'D', 'complex_4out',      3, @() h_qz4(CplxWell, HpdCplx, 'default'), 1e-10);
nk_probe_err('qz', 'E', 'one_arg',       2, @() qz(F.sq));
nk_probe_err('qz', 'E', 'nonsquare',     2, @() qz(F.mat, F.mat2));
nk_probe_err('qz', 'E', 'bad_flag',      2, @() qz(F.sq, B_spd, 'badflag'));

%% ========================================================================
%% 11. balance
%% ========================================================================
nk_probe('balance', 'A', 'unbal_1out',     2, @() h_bal1(A_unbal, 'default'), 1e-10);
nk_probe('balance', 'B', 'noperm_1out',    2, @() h_bal1(A_unbal, 'noperm'), 1e-10);
nk_probe('balance', 'B', 'str_noperm_1',   2, @() h_bal1(A_unbal, "noperm"), 1e-10);
nk_probe('balance', 'C', 'sq_2out',        2, @() h_bal2(F.sq), 1e-10);
nk_probe('balance', 'C', 'unbal_2out',     2, @() h_bal2(A_unbal), 1e-10);
nk_probe('balance', 'C', 'unbal_3out',     3, @() h_bal3(A_unbal), 1e-10);
nk_probe('balance', 'D', 'complex_2out',   2, @() h_bal2(CplxWell), 1e-10);
nk_probe_err('balance', 'E', 'no_args',    1, @() balance());
nk_probe_err('balance', 'E', 'nonsquare',  1, @() balance(F.mat));
nk_probe_err('balance', 'E', 'bad_flag',   1, @() balance(F.sq, 'badflag'));

%% ========================================================================
%% 12. orth & 13. null
%% ========================================================================
nk_probe('orth', 'A', 'full_sq',         2, @() h_orth_proj(F.sq), 1e-11);
nk_probe('orth', 'A', 'rank2_mat',       2, @() h_orth_proj(M_rk2), 1e-11);
nk_probe('orth', 'A', 'tol_default',     2, @() h_orth_proj(M_near), 1e-10);
nk_probe('orth', 'A', 'tol_trunc',       2, @() h_orth_proj(M_near, 1e-2), 1e-10);
nk_probe('orth', 'D', 'complex_mat',     2, @() h_orth_proj(F.cplx), 1e-11);
nk_probe('orth', 'D', 'single_mat',      2, @() h_orth_proj(single(M_rk2)), 1e-5);
nk_probe('orth', 'D', 'zero_mat',        2, @() h_orth_proj(zeros(3, 4)), 1e-11);
nk_probe_err('orth', 'E', 'no_args',     1, @() orth());
nk_probe_err('orth', 'E', 'nd3_err',     1, @() orth(F.nd3));
nk_probe_err('orth', 'E', 'too_many_in', 1, @() orth(F.mat, 1e-3, 2));

nk_probe('null', 'A', 'rank2_mat',       2, @() h_null_proj(M_rk2), 1e-11);
nk_probe('null', 'A', 'full_rank_sq',    2, @() h_null_proj(F.sq), 1e-11);
nk_probe('null', 'A', 'tol_trunc',       2, @() h_null_proj(M_near, 1e-2), 1e-10);
nk_probe('null', 'B', 'flag_r',          1, @() null([1, 2, 3; 2, 4, 6], 'r'), 1e-11);
nk_probe('null', 'B', 'flag_rational',   1, @() null([1, 2, 3; 2, 4, 6], 'rational'), 1e-11);
nk_probe('null', 'D', 'complex_wide',    2, @() h_null_proj(F.cplx(1:2, :)), 1e-11);
nk_probe('null', 'D', 'single_mat',      2, @() h_null_proj(single(M_rk2)), 1e-5);
nk_probe_err('null', 'E', 'no_args',     1, @() null());
nk_probe_err('null', 'E', 'nd3_err',     1, @() null(F.nd3));
nk_probe_err('null', 'E', 'bad_flag',    1, @() null(M_rk2, 'badflag'));

%% ========================================================================
%% 14. inv & 15. pinv
%% ========================================================================
nk_probe('inv', 'A', 'sq_dense',        1, @() inv(F.sq), 1e-11);
nk_probe('inv', 'A', 'spd_dense',       1, @() inv(F.spd), 1e-11);
nk_probe('inv', 'D', 'scalar',          1, @() inv(F.scal), 1e-11);
nk_probe('inv', 'D', 'single_sq',       1, @() inv(F.sng_sq), 1e-5);
nk_probe('inv', 'D', 'complex_sq',      1, @() inv(F.cplx), 1e-11);
nk_probe('inv', 'D', 'sparse_spd',      1, @() inv(F.sp_spd), 1e-11);
nk_probe('inv', 'D', 'empty_00',        1, @() inv(F.e00), 1e-11);
nk_probe_err('inv', 'E', 'no_args',     1, @() inv());
nk_probe_err('inv', 'E', 'nonsquare',   1, @() inv(F.mat));
nk_probe_err('inv', 'E', 'nd3_err',     1, @() inv(F.nd3));

nk_probe('pinv', 'A', 'wide_mat',       1, @() pinv(F.mat), 1e-11);
nk_probe('pinv', 'A', 'tall_mat',       1, @() pinv(F.mat'), 1e-11);
nk_probe('pinv', 'A', 'rank_def',       1, @() pinv(M_rk2), 1e-11);
nk_probe('pinv', 'A', 'tol_trunc',      1, @() pinv(M_near, 1e-2), 1e-10);
nk_probe('pinv', 'D', 'single_mat',     1, @() pinv(F.sng), 1e-5);
nk_probe('pinv', 'D', 'complex_mat',    1, @() pinv(F.cplx), 1e-11);
nk_probe('pinv', 'D', 'empty_00',       1, @() pinv(F.e00), 1e-11);
nk_probe('pinv', 'D', 'empty_03',       1, @() pinv(F.e03), 1e-11);
nk_probe_err('pinv', 'E', 'no_args',    1, @() pinv());
nk_probe_err('pinv', 'E', 'nd3_err',    1, @() pinv(F.nd3));
nk_probe_err('pinv', 'E', 'too_many_o', 2, @() pinv(F.mat));

%% ========================================================================
%% 16. linsolve & 17. sylvester
%% ========================================================================
nk_probe('linsolve', 'A', 'sq_1out',       1, @() linsolve(F.sq, F.rhs4), 1e-11);
nk_probe('linsolve', 'A', 'multi_rhs',     1, @() linsolve(F.sq, [F.rhs4, -2.0 * F.rhs4]), 1e-11);
nk_probe('linsolve', 'A', 'tall_qr_ls',    1, @() linsolve(F.mat', F.rhs4), 1e-11);
nk_probe('linsolve', 'B', 'opt_ut',        1, @() linsolve(triu(F.sq), F.rhs4, struct('UT', true)), 1e-11);
nk_probe('linsolve', 'B', 'opt_ut_transa', 1, @() linsolve(triu(F.sq), F.rhs4, struct('UT', true, 'TRANSA', true)), 1e-11);
nk_probe('linsolve', 'B', 'opt_lt',        1, @() linsolve(tril(F.sq), F.rhs4, struct('LT', true)), 1e-11);
nk_probe('linsolve', 'B', 'opt_lt_transa', 1, @() linsolve(tril(F.sq), F.rhs4, struct('LT', true, 'TRANSA', true)), 1e-11);
nk_probe('linsolve', 'B', 'opt_posdef',    1, @() linsolve(F.spd, F.rhs4, struct('SYM', true, 'POSDEF', true)), 1e-11);
nk_probe('linsolve', 'B', 'opt_sym_indef', 1, @() linsolve(SymIndef, F.rhs4, struct('SYM', true)), 1e-11);
nk_probe('linsolve', 'C', 'sq_2out',       2, @() linsolve(F.sq, F.rhs4), 1e-9);
nk_probe('linsolve', 'C', 'tall_2out_rk',  2, @() linsolve(F.mat', F.rhs4), 1e-11);
nk_probe('linsolve', 'D', 'single_sq',     1, @() linsolve(F.sng_sq, single(F.rhs4)), 1e-5);
nk_probe('linsolve', 'D', 'complex_sq',    1, @() linsolve(F.cplx, [1.0; 2.0i; -1.0 + 0.5i]), 1e-11);
nk_probe_err('linsolve', 'E', 'one_arg',      1, @() linsolve(F.sq));
nk_probe_err('linsolve', 'E', 'dim_mismatch', 1, @() linsolve(F.mat, F.rhs4));
nk_probe_err('linsolve', 'E', 'bad_opts',     1, @() linsolve(F.spd, F.rhs4, struct('SYM', false, 'POSDEF', true)));

nk_probe('sylvester', 'A', 'sq_4x4',       1, @() sylvester(F.sq, F.spd, eye(4)), 1e-11);
nk_probe('sylvester', 'A', 'rect_3x4',     1, @() sylvester(F.sq(1:3, 1:3), F.spd, F.mat), 1e-11);
nk_probe('sylvester', 'D', 'scalar',       1, @() sylvester(2.0, 3.0, 10.0), 1e-11);
nk_probe('sylvester', 'D', 'complex_3x3',  1, @() sylvester(F.cplx, 2.0 * eye(3), ones(3, 3)), 1e-11);
nk_probe('sylvester', 'D', 'single_4x4',   1, @() sylvester(F.sng_sq, single(F.spd), single(eye(4))), 1e-4);
nk_probe('sylvester', 'D', 'empty_00',     1, @() sylvester(F.e00, F.e00, F.e00), 1e-11);
nk_probe_err('sylvester', 'E', 'two_args',     1, @() sylvester(F.sq, F.spd));
nk_probe_err('sylvester', 'E', 'a_nonsquare',  1, @() sylvester(F.mat, F.sq, F.mat));
nk_probe_err('sylvester', 'E', 'c_dim_err',    1, @() sylvester(F.sq, F.spd, F.mat));

%% ========================================================================
%% Local Sign/Phase-Invariant Canonical Helpers
%% ========================================================================

function [sz, sp_flags, ok] = h_sp_lu3(S, mode)
    if strcmp(mode, 'vector')
        [L, U, p] = lu(S, 'vector');
        sz = [size(L), size(U), size(p)];
        sp_flags = logical([issparse(L), issparse(U), ~issparse(p)]);
        res = norm(full(S(p, :) - L * U), 'fro') / norm(full(S), 'fro');
        perm_ok = isequal(sort(p(:))', 1:size(S, 1));
    else
        [L, U, P] = lu(S, 'matrix');
        sz = [size(L), size(U), size(P)];
        sp_flags = logical([issparse(L), issparse(U), issparse(P)]);
        res = norm(full(P * S - L * U), 'fro') / norm(full(S), 'fro');
        perm_ok = norm(full(P' * P) - eye(size(S, 1)), 'fro') < 1e-12;
    end
    ok = logical([res < 1e-12, perm_ok, norm(full(tril(U, -1)), 'fro') < 1e-12]);
end

function [sz, sp_flags, ok] = h_sp_lu4(S, mode)
    if strcmp(mode, 'vector')
        [L, U, p, q] = lu(S, 'vector');
        sz = [size(L), size(U), numel(p), numel(q)];
        sp_flags = logical([issparse(L), issparse(U)]);
        res = norm(full(S(p, q) - L * U), 'fro') / norm(full(S), 'fro');
        perm_ok = isequal(sort(p(:))', 1:size(S, 1)) && isequal(sort(q(:))', 1:size(S, 2));
    else
        [L, U, P, Q] = lu(S);
        sz = [size(L), size(U), size(P, 1), size(Q, 2)];
        sp_flags = logical([issparse(L), issparse(U), issparse(P), issparse(Q)]);
        res = norm(full(P * S * Q - L * U), 'fro') / norm(full(S), 'fro');
        perm_ok = norm(full(P' * P) - eye(size(S, 1)), 'fro') < 1e-12 && ...
                  norm(full(Q' * Q) - eye(size(S, 2)), 'fro') < 1e-12;
    end
    ok = logical([res < 1e-12, perm_ok, norm(full(triu(L, 1)), 'fro') < 1e-12]);
end

function [sz, sp_flags, ok] = h_sp_lu5(S)
    [L, U, P, Q, D] = lu(S);
    sz = [size(L), size(U), size(D)];
    sp_flags = logical([issparse(L), issparse(U), issparse(P), issparse(Q), issparse(D)]);
    res = norm(full(P * (D \ S) * Q - L * U), 'fro') / norm(full(S), 'fro');
    ok = logical([res < 1e-12, norm(full(tril(U, -1)), 'fro') < 1e-12]);
end

function [flag, perm_sorted, ok] = h_sp_chol3(S, tri_flag, perm_flag)
    if strcmp(tri_flag, 'lower') && strcmp(perm_flag, 'vector')
        [L, flag, p] = chol(S, 'lower', 'vector');
        perm_sorted = sort(p(:))';
        res = norm(full(L * L' - S(p, p)), 'fro') / norm(full(S), 'fro');
        tri_ok = norm(full(triu(L, 1)), 'fro') < 1e-12;
        sp_ok = issparse(L);
    else
        [R, flag, P] = chol(S);
        [ii, ~] = find(P);
        perm_sorted = sort(ii(:))';
        res = norm(full(R' * R - P' * S * P), 'fro') / norm(full(S), 'fro');
        tri_ok = norm(full(tril(R, -1)), 'fro') < 1e-12;
        sp_ok = issparse(R) && issparse(P);
    end
    ok = logical([flag == 0, res < 1e-12, tri_ok, sp_ok]);
end

function [sz, abs_d] = h_qr1(A)
    X = qr(A);
    sz = size(X);
    abs_d = double(abs(diag(X)))';
end

function [sz, abs_d] = h_qr1_econ(A, flag)
    X = qr(A, flag);
    sz = size(X);
    abs_d = double(abs(diag(X)))';
end

function [sz_and_diag, ok] = h_qr2(A, mode)
    tol_check = 1e-11;
    if isa(A, 'single')
        tol_check = 1e-4;
    end
    if isequal(mode, 'full')
        [Q, R] = qr(A);
    else
        [Q, R] = qr(A, mode);
    end
    Ad = double(A); Qd = double(Q); Rd = double(R);
    res = norm(Qd * Rd - Ad, 'fro') / max(1.0, norm(Ad, 'fro'));
    orth_err = norm(Qd' * Qd - eye(size(Qd, 2)), 'fro');
    tri_err = norm(tril(Rd, -1), 'fro');
    sz_and_diag = [double(size(Q)), double(size(R)), abs(diag(Rd))'];
    ok = logical([res < tol_check, orth_err < tol_check, tri_err < tol_check]);
end

function [sz, ok] = h_sp_qr2(S)
    [Q, R] = qr(S);
    sz = [size(Q), size(R)];
    res = norm(full(Q * R - S), 'fro') / norm(full(S), 'fro');
    orth_err = norm(full(Q' * Q) - eye(size(S, 1)), 'fro');
    tri_err = norm(full(tril(R, -1)), 'fro');
    ok = logical([res < 1e-12, orth_err < 1e-12, tri_err < 1e-12]);
end

function [sz, perm_vec, ok] = h_qr3(A, mode)
    switch mode
        case 'full_mat'
            [Q, R, P] = qr(A);
            [perm_vec, ~] = find(P);
            perm_vec = perm_vec(:)';
            res = norm(A * P - Q * R, 'fro') / norm(A, 'fro');
        case 'matrix'
            [Q, R, P] = qr(A, 'matrix');
            [perm_vec, ~] = find(P);
            perm_vec = perm_vec(:)';
            res = norm(A * P - Q * R, 'fro') / norm(A, 'fro');
        case 'vector'
            [Q, R, p] = qr(A, 'vector');
            perm_vec = p(:)';
            res = norm(A(:, p) - Q * R, 'fro') / norm(A, 'fro');
        case 'zero'
            [Q, R, p] = qr(A, 0);
            perm_vec = p(:)';
            res = norm(A(:, p) - Q * R, 'fro') / norm(A, 'fro');
        case 'econ_vec'
            [Q, R, p] = qr(A, 'econ', 'vector');
            perm_vec = p(:)';
            res = norm(A(:, p) - Q * R, 'fro') / norm(A, 'fro');
        case 'econ_mat'
            [Q, R, P] = qr(A, 'econ', 'matrix');
            [perm_vec, ~] = find(P);
            perm_vec = perm_vec(:)';
            res = norm(A * P - Q * R, 'fro') / norm(A, 'fro');
    end
    sz = [size(Q), size(R)];
    abs_d = abs(diag(R));
    orth_err = norm(Q' * Q - eye(size(Q, 2)), 'fro');
    ok = logical([res < 1e-12, orth_err < 1e-12, all(diff(abs_d) <= 1e-11)]);
end

function [sz, svals_and_ok] = h_svd2(A)
    [U, S] = svd(A);
    sz = [size(U), size(S)];
    orth_ok = double(norm(U' * U - eye(size(U, 2)), 'fro') < 1e-11);
    svals_and_ok = [diag(S)', orth_ok];
end

function [sz, svals, ok] = h_svd3(A, econ_mode, out_form)
    tol_check = 1e-11;
    if isa(A, 'single')
        tol_check = 1e-4;
    end
    if isequal(econ_mode, 'full')
        if strcmp(char(out_form), 'matrix')
            [U, S, V] = svd(A);
        else
            [U, S, V] = svd(A, out_form);
        end
    else
        if strcmp(char(out_form), 'matrix') && ~ischar(econ_mode) && ~isstring(econ_mode)
            [U, S, V] = svd(A, econ_mode);
        elseif strcmp(char(out_form), 'matrix')
            [U, S, V] = svd(A, econ_mode);
        else
            [U, S, V] = svd(A, econ_mode, out_form);
        end
    end
    sz = [size(U), size(S), size(V)];
    Ad = double(A); Ud = double(U); Sd = double(S); Vd = double(V);
    if isvector(Sd) && size(Sd, 2) == 1 && size(Ad, 2) > 1
        svals = Sd(:)';
        Smat = diag(Sd);
        res = norm(Ud(:, 1:numel(Sd)) * Smat * Vd(:, 1:numel(Sd))' - Ad, 'fro') / norm(Ad, 'fro');
    else
        svals = diag(Sd)';
        res = norm(Ud * Sd * Vd' - Ad, 'fro') / norm(Ad, 'fro');
    end
    u_ok = norm(Ud' * Ud - eye(size(Ud, 2)), 'fro') < tol_check;
    v_ok = norm(Vd' * Vd - eye(size(Vd, 2)), 'fro') < tol_check;
    ok = logical([res < tol_check, u_ok, v_ok]);
end

function [sz, sigma_sorted, ok] = h_gsvd5(A, B, mode)
    if isequal(mode, 'full')
        [U, V, X, C, S] = gsvd(A, B);
    else
        [U, V, X, C, S] = gsvd(A, B, mode);
    end
    sz = [size(U), size(V), size(X), size(C), size(S)];
    resA = norm(U * C * X' - A, 'fro') / norm(A, 'fro');
    resB = norm(V * S * X' - B, 'fro') / norm(B, 'fro');
    u_ok = norm(U' * U - eye(size(U, 2)), 'fro') < 1e-11;
    v_ok = norm(V' * V - eye(size(V, 2)), 'fro') < 1e-11;
    cs_ok = norm(C' * C + S' * S - eye(size(A, 2)), 'fro') < 1e-11;
    sigma_sorted = sort(sqrt(real(diag(C' * C)) ./ real(diag(S' * S))))';
    ok = logical([resA < 1e-11, resB < 1e-11, u_ok, v_ok, cs_ok]);
end

function out = h_eig_sort(d)
    d = d(:);
    [~, idx] = sort(real(d) + 1e-3 * imag(d));
    out = d(idx);
end

function [sz_and_eigs, ok] = h_eig2(A, form)
    if strcmp(form, 'vector')
        [V, d] = eig(A, 'vector');
        D = diag(d);
        sz = [size(V), size(d)];
        eigs_s = h_eig_sort(d).';
    else
        [V, D] = eig(A, 'matrix');
        sz = [size(V), size(D)];
        eigs_s = h_eig_sort(diag(D)).';
    end
    res = norm(A * V - V * D, 'fro') / (norm(A, 'fro') * max(1.0, norm(V, 'fro')));
    sz_and_eigs = [double(sz), eigs_s];
    ok = logical([res < 1e-11, rank(V) == size(A, 1)]);
end

function [sz, eigs_s, ok] = h_eig3(A, form)
    if strcmp(form, 'vector')
        [V, d, W] = eig(A, 'vector');
        D = diag(d);
        sz = [size(V), size(d), size(W)];
        eigs_s = h_eig_sort(d).';
    else
        [V, D, W] = eig(A);
        sz = [size(V), size(D), size(W)];
        eigs_s = h_eig_sort(diag(D)).';
    end
    resR = norm(A * V - V * D, 'fro') / (norm(A, 'fro') * norm(V, 'fro'));
    resL = norm(W' * A - D * W', 'fro') / (norm(A, 'fro') * norm(W, 'fro'));
    ok = logical([resR < 1e-10, resL < 1e-10]);
end

function [sz_and_eigs, ok] = h_geig2(A, B, mode)
    switch mode
        case 'chol_vec'
            [V, d] = eig(A, B, 'chol', 'vector');
            D = diag(d);
            sz = [size(V), size(d)];
            eigs_s = h_eig_sort(d).';
        case 'qz_mat'
            [V, D] = eig(A, B, 'qz');
            sz = [size(V), size(D)];
            eigs_s = h_eig_sort(diag(D)).';
        otherwise
            [V, D] = eig(A, B);
            sz = [size(V), size(D)];
            eigs_s = h_eig_sort(diag(D)).';
    end
    res = norm(A * V - B * V * D, 'fro') / (norm(A, 'fro') * norm(V, 'fro'));
    sz_and_eigs = [double(sz), eigs_s];
    ok = logical([res < 1e-10, rank(V) == size(A, 1)]);
end

function [sz, eigs_s, ok] = h_geig3(A, B)
    [V, D, W] = eig(A, B);
    sz = [size(V), size(D), size(W)];
    eigs_s = h_eig_sort(diag(D)).';
    resR = norm(A * V - B * V * D, 'fro') / (norm(A, 'fro') * norm(V, 'fro'));
    resL = norm(W' * A - D * W' * B, 'fro') / (norm(A, 'fro') * norm(W, 'fro'));
    ok = logical([resR < 1e-10, resL < 1e-10]);
end

function [invs, ok] = h_schur1(A, mode)
    if strcmp(mode, 'default')
        T = schur(A);
    else
        T = schur(A, mode);
    end
    invs = [double(size(T)), trace(double(T)), norm(double(T), 'fro')];
    if strcmp(mode, 'complex')
        tri_ok = norm(tril(double(T), -1), 'fro') < 1e-11;
    else
        tri_ok = norm(tril(double(T), -2), 'fro') < 1e-11;
    end
    ok = logical([tri_ok, abs(trace(double(T)) - trace(double(A))) < 1e-11]);
end

function [invs, ok] = h_schur2(A, mode)
    tol_check = 1e-11;
    if isa(A, 'single')
        tol_check = 1e-4;
    end
    if strcmp(char(mode), 'default')
        [U, T] = schur(A);
    else
        [U, T] = schur(A, mode);
    end
    Ad = double(A); Ud = double(U); Td = double(T);
    invs = [double(size(U)), double(size(T)), trace(Td), norm(Td, 'fro')];
    res = norm(Ud * Td * Ud' - Ad, 'fro') / norm(Ad, 'fro');
    orth_err = norm(Ud' * Ud - eye(size(Ad, 1)), 'fro');
    if strcmp(char(mode), 'complex') || ~isreal(A)
        tri_ok = norm(tril(Td, -1), 'fro') < tol_check;
    else
        tri_ok = norm(tril(Td, -2), 'fro') < tol_check;
    end
    ok = logical([res < tol_check, orth_err < tol_check, tri_ok]);
end

function [invs, ok] = h_rsf2csf(A)
    tol_check = 1e-11;
    if isa(A, 'single')
        tol_check = 1e-4;
    end
    [U, T] = schur(A, 'real');
    [Uc, Tc] = rsf2csf(U, T);
    Ad = double(A); Ucd = double(Uc); Tcd = double(Tc);
    invs = [double(size(Uc)), double(size(Tc)), h_eig_sort(diag(Tcd)).'];
    res = norm(Ucd * Tcd * Ucd' - Ad, 'fro') / norm(Ad, 'fro');
    orth_err = norm(Ucd' * Ucd - eye(size(Ad, 1)), 'fro');
    tri_err = norm(tril(Tcd, -1), 'fro');
    ok = logical([res < tol_check, orth_err < tol_check, tri_err < tol_check]);
end

function [abs_H, ok] = h_hess1(A)
    H = hess(A);
    abs_H = abs(double(H));
    ok = logical([norm(tril(double(H), -2), 'fro') < 1e-11, ...
                  abs(trace(double(H)) - trace(double(A))) < 1e-11]);
end

function [abs_H, ok] = h_hess2(A)
    tol_check = 1e-11;
    if isa(A, 'single')
        tol_check = 1e-4;
    end
    [P, H] = hess(A);
    Ad = double(A); Pd = double(P); Hd = double(H);
    abs_H = abs(Hd);
    res = norm(Pd * Hd * Pd' - Ad, 'fro') / norm(Ad, 'fro');
    orth_err = norm(Pd' * Pd - eye(size(Ad, 1)), 'fro');
    hess_err = norm(tril(Hd, -2), 'fro');
    ok = logical([res < tol_check, orth_err < tol_check, hess_err < tol_check]);
end

function [invs, ok] = h_qz2(A, B, mode)
    if strcmp(mode, 'default')
        [AA, BB] = qz(A, B);
    else
        [AA, BB] = qz(A, B, mode);
    end
    invs = [double(size(AA)), double(size(BB)), abs(det(AA)), abs(det(BB))];
    ok = logical([abs(abs(det(AA)) - abs(det(A))) < 1e-9, ...
                  abs(abs(det(BB)) - abs(det(B))) < 1e-9]);
end

function [sz, det_pair, ok] = h_qz4(A, B, mode)
    if strcmp(char(mode), 'default')
        [AA, BB, Q, Z] = qz(A, B);
    else
        [AA, BB, Q, Z] = qz(A, B, mode);
    end
    sz = [size(AA), size(BB), size(Q), size(Z)];
    det_pair = [abs(det(AA)), abs(det(BB))];
    resA = norm(Q * A * Z - AA, 'fro') / norm(A, 'fro');
    resB = norm(Q * B * Z - BB, 'fro') / norm(B, 'fro');
    q_ok = norm(Q' * Q - eye(size(A, 1)), 'fro') < 1e-11;
    z_ok = norm(Z' * Z - eye(size(A, 1)), 'fro') < 1e-11;
    if strcmp(char(mode), 'real') && isreal(A) && isreal(B)
        tri_ok = norm(tril(AA, -2), 'fro') < 1e-11 && norm(tril(BB, -1), 'fro') < 1e-11;
    else
        tri_ok = norm(tril(AA, -1), 'fro') < 1e-11 && norm(tril(BB, -1), 'fro') < 1e-11;
    end
    ok = logical([resA < 1e-11, resB < 1e-11, q_ok, z_ok, tri_ok]);
end

function [sz, geigs_s, ok] = h_qz6(A, B, mode)
    if strcmp(mode, 'default')
        [AA, BB, Q, Z, V, W] = qz(A, B);
    else
        [AA, BB, Q, Z, V, W] = qz(A, B, mode);
    end
    sz = [size(AA), size(BB), size(V), size(W)];
    alpha = diag(AA);
    beta = diag(BB);
    geigs_s = h_eig_sort(alpha ./ beta).';
    resA = norm(Q * A * Z - AA, 'fro') / norm(A, 'fro');
    resB = norm(Q * B * Z - BB, 'fro') / norm(B, 'fro');
    resV = norm(A * V * diag(beta) - B * V * diag(alpha), 'fro') / (norm(A, 'fro') * max(1.0, norm(V, 'fro')));
    ok = logical([resA < 1e-10, resB < 1e-10, resV < 1e-9, rank(V) == size(A, 1), rank(W) == size(A, 1)]);
end

function [eigs_s, ok] = h_bal1(A, mode)
    if strcmp(mode, 'default')
        B = balance(A);
    else
        B = balance(A, mode);
    end
    eigs_s = h_eig_sort(eig(B)).';
    ref_s = h_eig_sort(eig(A)).';
    ok = logical([isequal(size(B), size(A)), norm(eigs_s - ref_s) < 1e-10]);
end

function [sz, ok] = h_bal2(A)
    [T, B] = balance(A);
    sz = [size(T), size(B)];
    res = norm((T \ A) * T - B, 'fro') / norm(A, 'fro');
    ok = logical([res < 1e-11, rank(T) == size(A, 1)]);
end

function [sz, perm_sorted, ok] = h_bal3(A)
    [s, p, B] = balance(A);
    sz = [numel(s), numel(p), size(B)];
    perm_sorted = sort(p(:))';
    eigs_b = h_eig_sort(eig(B));
    eigs_a = h_eig_sort(eig(A));
    ok = logical([all(s > 0), norm(eigs_b - eigs_a) < 1e-10]);
end

function [sz, proj] = h_orth_proj(A, varargin)
    Q = orth(A, varargin{:});
    sz = size(Q);
    proj = Q * Q';
end

function [sz, proj] = h_null_proj(A, varargin)
    Z = null(A, varargin{:});
    sz = size(Z);
    proj = Z * Z';
end
