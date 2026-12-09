% @tol: 1e-11
% @tags: qr, column-pivoting, svd, economy, chol, positive-definite
% Column-pivoted qr(A, 'vector'), economy qr(A, 0) & svd(A, 'econ') shapes (tall & wide),
% and two-output [R, flag] = chol(...) on SPD vs indefinite symmetric matrices.

% 6x4 matrix with well-separated orthogonal column magnitudes (unique pivot order [3, 1, 4, 2]):
c2 = [ 0.10;  0.20; -0.10;  0.15; -0.05;  0.10];
c4 = [ 1.00;  1.00;  1.00; -1.00;  1.00;  1.00];
c1 = [ 4.00;  3.00; -2.00;  5.00;  1.00; -3.00];
c3 = [20.00; -15.00; 25.00; 10.00; -30.00; 12.00];
A = [c1, c2, c3, c4];

% 1) Column-pivoted QR with permutation vector and matrix forms:
[Q, R, p] = qr(A, 'vector');
[Qm, Rm, Pm] = qr(A);
abs_diag_R = abs(diag(R));

% Rank-deficient 6x4 matrix (rank 2) under column-pivoted QR:
A_def = [c1, 0.5 * c3, c3, -0.25 * c1 + 0.1 * c3];
[Qd, Rd, pd] = qr(A_def, 'vector');
abs_diag_Rd = abs(diag(Rd));

% 2) Economy QR and SVD shapes on tall (6x4) and wide (4x6) matrices:
[Qe, Re] = qr(A, 0);
[Ue, Se, Ve] = svd(A, 'econ');

Aw = A';
[Qew, Rew] = qr(Aw, 0);
[Uew, Sew, Vew] = svd(Aw, 'econ');

% 3) Two-output Cholesky on SPD (flag == 0) vs indefinite symmetric matrix (fails at pivot 3):
SPD = A' * A + 2.0 * eye(4);
[R_ok, flag_ok] = chol(SPD);

IndefMat = [
    4.0,  2.0,  2.0,  0.0;
    2.0, 10.0,  5.0,  1.0;
    2.0,  5.0, -1.0,  2.0;
    0.0,  1.0,  2.0,  7.0
];
[R_bad, flag_bad] = chol(IndefMat);

caught_single_out_chol = false;
try
    R_throw = chol(IndefMat); %#ok<NASGU>
catch
    caught_single_out_chol = true;
end

out_pivot_perm = p;
out_abs_diag_r = abs_diag_R(:)';
out_econ_tall_shapes = [size(Qe), size(Re), size(Ue), size(Se), size(Ve)];
out_econ_wide_shapes = [size(Qew), size(Rew), size(Uew), size(Sew), size(Vew)];
out_svd_econ_svals = diag(Se)';

out_chol_flag_ok = flag_ok;
out_chol_r_ok = R_ok;
out_chol_flag_bad = flag_bad;
out_chol_r_bad = R_bad;
out_chol_single_threw = caught_single_out_chol;

out_inv_ok = [ ...
    norm(A(:, p) - Q * R, 'fro') / norm(A, 'fro') < 1e-14, ...
    norm(Q' * Q - eye(6), 'fro') < 1e-14, ...
    all(diff(abs_diag_R) <= 1e-12), ...
    isequal(A * Pm, A(:, p)), ...
    norm(A * Pm - Qm * Rm, 'fro') / norm(A, 'fro') < 1e-14, ...
    norm(A_def(:, pd) - Qd * Rd, 'fro') / norm(A_def, 'fro') < 1e-14, ...
    all(diff(abs_diag_Rd) <= 1e-12), ...
    abs_diag_Rd(3) < 1e-13 && abs_diag_Rd(4) < 1e-13, ...
    norm(A - Qe * Re, 'fro') / norm(A, 'fro') < 1e-14, ...
    norm(Qe' * Qe - eye(4), 'fro') < 1e-14, ...
    norm(A - Ue * Se * Ve', 'fro') / norm(A, 'fro') < 1e-14, ...
    norm(Aw - Qew * Rew, 'fro') / norm(Aw, 'fro') < 1e-14, ...
    norm(Aw - Uew * Sew * Vew', 'fro') / norm(Aw, 'fro') < 1e-14, ...
    flag_ok == 0, ...
    norm(R_ok' * R_ok - SPD, 'fro') / norm(SPD, 'fro') < 1e-14, ...
    flag_bad == 3, ...
    isequal(size(R_bad), [flag_bad - 1, flag_bad - 1]), ...
    norm(R_bad' * R_bad - IndefMat(1:flag_bad-1, 1:flag_bad-1), 'fro') < 1e-14 ...
];
