% @tol: 1e-10
% @tags: linalg, ill-conditioned, residuals, hilbert, kahan, pinv
% Scale-normalized reconstruction and residual invariants on ill-conditioned
% and rank-deficient matrices (robust against eigenvector sign/phase freedom).

% 1) 8x8 Hilbert matrix (cond ~ 1.5e10): LU, QR, SVD reconstruction invariants
n = 8;
idx = 1:n;
H = 1 ./ (idx' + idx - 1);
nH = norm(H, 'fro');

[L, U, P] = lu(H);
[Q, R] = qr(H);
[Us, Ss, Vs] = svd(H);

res_lu  = norm(P * H - L * U, 'fro') / nH;
res_qr  = norm(Q * R - H, 'fro') / nH;
res_ort = norm(Q' * Q - eye(n), 'fro');
res_svd = norm(Us * Ss * Vs' - H, 'fro') / nH;

% 2) Kahan upper-triangular matrix & eigendecomposition residual:
theta = 1.2;
c = cos(theta);
s = sin(theta);
K = zeros(6);
for i = 1:6
    K(i, i) = s^(i - 1);
    for j = i+1:6
        K(i, j) = -c * s^(i - 1);
    end
end
[V, D] = eig(K);
res_eig = norm(K * V - V * D, 'fro') / (norm(K, 'fro') * norm(V, 'fro'));

% 3) Rank-deficient matrix (rank 2 in 5x4): Moore-Penrose pseudoinverse identities
u1 = [1; -2; 3; 0; 1];
u2 = [0; 1; 1; -1; 2];
v1 = [2, -1, 0, 3];
v2 = [1, 2, -2, 1];
A = u1 * v1 + u2 * v2;
X = pinv(A);

res_mp1 = norm(A * X * A - A, 'fro') / norm(A, 'fro');
res_mp2 = norm(X * A * X - X, 'fro') / norm(X, 'fro');
res_mp3 = norm((A * X)' - A * X, 'fro');
res_mp4 = norm((X * A)' - X * A, 'fro');

out_rank_def = rank(A);
out_hilb_s1  = Ss(1, 1);
out_invariants_ok = [ ...
    res_lu  < 1e-14, ...
    res_qr  < 1e-14, ...
    res_ort < 1e-13, ...
    res_svd < 1e-13, ...
    res_eig < 1e-12, ...
    res_mp1 < 1e-13, ...
    res_mp2 < 1e-13, ...
    res_mp3 < 1e-13, ...
    res_mp4 < 1e-13  ...
];
