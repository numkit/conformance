% @tol: 1e-11
% @tags: linalg, backslash, mrdivide, triangular, tridiagonal, sparse, underdetermined
% Left division (A \ b) and right division (b' / A') across special matrix structures:
% diagonal, upper/lower triangular, permutation, sparse tridiagonal, symmetric indefinite,
% and wide underdetermined (3x6) linear systems.

b5 = [1.5; -2.0; 0.75; 3.25; -1.25];

% 1) Diagonal:
D = diag([2.5, -1.25, 4.0, 0.8, -2.0]);
xd = D \ b5;
yd = b5' / D';

% 2) Upper triangular:
U = [ 2.0, -0.5,  0.3,  1.1, -0.4;
      0.0,  1.8, -0.7,  0.2,  0.5;
      0.0,  0.0, -2.4,  0.9, -0.3;
      0.0,  0.0,  0.0,  1.5,  0.8;
      0.0,  0.0,  0.0,  0.0, -1.6];
xu = U \ b5;
yu = b5' / U';

% 3) Lower triangular:
L = [ 1.6,  0.0,  0.0,  0.0,  0.0;
     -0.6,  2.2,  0.0,  0.0,  0.0;
      0.4, -0.5, -1.8,  0.0,  0.0;
      0.9,  0.3,  0.7,  2.5,  0.0;
     -0.2,  0.8, -0.4,  0.6,  1.4];
xl = L \ b5;
yl = b5' / L';

% 4) Permutation matrix:
I5 = eye(5);
perm = [3, 5, 1, 2, 4];
P = I5(perm, :);
xp = P \ b5;
yp = b5' / P';

% 5) Tridiagonal sparse (10x10):
n_tri = 10;
e = ones(n_tri, 1);
Ts = spdiags([-0.8 * e, 3.0 * e, -0.6 * e], -1:1, n_tri, n_tri);
bt = sin(1:n_tri)';
xt = Ts \ bt;
yt = bt' / Ts';

% 6) Symmetric indefinite (both positive and negative eigenvalues):
M = [ 1.0,  0.5, -0.2,  0.3, -0.4;
      0.5, -2.4,  0.4, -0.1,  0.2;
     -0.2,  0.4,  2.1,  0.6, -0.3;
      0.3, -0.1,  0.6, -1.7,  0.5;
     -0.4,  0.2, -0.3,  0.5,  2.6];
xs = M \ b5;
ys = b5' / M';

% 7) Underdetermined wide 3x6 system:
W = [ 2.4, -0.5,  0.8, -1.1,  0.3,  0.7;
      0.3,  1.9, -0.6,  0.4, -1.3,  0.5;
     -0.7,  0.2,  2.2,  0.5,  0.4, -1.6];
bw = [1.8; -0.9; 2.5];
xw = W \ bw;
yw = bw' / W';
xw_minnorm = pinv(W) * bw;

out_x_diag = xd';
out_x_utri = xu';
out_x_ltri = xl';
out_x_perm = xp';
out_x_tridiag_probes = xt([1, 4, 7, 10])';
out_x_symindef = xs';
out_x_wide_minnorm = xw_minnorm';
out_inv_ok = [ ...
    norm(D * xd - b5) < 1e-14, ...
    norm(yd - xd') < 1e-14, ...
    norm(U * xu - b5) < 1e-14, ...
    norm(yu - xu') < 1e-14, ...
    norm(L * xl - b5) < 1e-14, ...
    norm(yl - xl') < 1e-14, ...
    norm(P * xp - b5) < 1e-15, ...
    norm(yp - xp') < 1e-15, ...
    norm(Ts * xt - bt) < 1e-14, ...
    norm(yt - xt') < 1e-14, ...
    any(eig(M) > 0) && any(eig(M) < 0), ...
    norm(M * xs - b5) < 1e-13, ...
    norm(ys - xs') < 1e-13, ...
    norm(W * xw - bw) < 1e-13, ...
    norm(yw * W' - bw') < 1e-13, ...
    norm(W * xw_minnorm - bw) < 1e-13 ...
];
