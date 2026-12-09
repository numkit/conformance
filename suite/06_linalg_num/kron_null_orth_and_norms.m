% @tol: 1e-11
% @tags: kron, null, orth, norm, vecnorm, cond, rcond
% Kronecker mixed-product and vec identities, orthonormal null/range bases and unique
% projectors, matrix/vector norms (1, 2, Inf, 'fro'), vecnorm along dims 1 & 2, cond & rcond.

% 1) Kronecker mixed-product identity: kron(A, B) * kron(C, D) == kron(A*C, B*D)
A = [2, -1, 3; 0, 4, -2];
B = [1, 2; -3, 1; 0, 5];
C = [1, -2; 3, 0; -1, 4];
D = [2, 0, -1; 1, 3, 2];

K_lhs = kron(A, B) * kron(C, D);
K_rhs = kron(A * C, B * D);

% Vec-Kronecker identity: vec(A2 * X * B2) == kron(B2.', A2) * vec(X)
A2 = [1.5, -0.5; 2.0, 3.0; -1.0, 0.5];
X  = [1, -2, 3, 0; -1, 4, -2, 5];
B2 = [2, -1, 0; 0, 3, 1; -2, 1, 2; 1, 0, -1];
AXB = A2 * X * B2;
vec_lhs = AXB(:);
vec_rhs = kron(B2.', A2) * X(:);

% 2) Orthonormal null space Z = null(M) and column-space basis Q = orth(M) for 4x5 rank-3 M:
B_rows = [
    1,  0,  2, -1,  3;
    0,  1, -1,  2,  1;
    2, -1,  1,  0, -2
];
Comb = [
     1,  2,  0;
    -1,  1,  1;
     2,  0, -1;
     1,  3,  1
]; % rows 1 + 2 == [0, 3, 1], row 4 == [1, 3, 1] -> full column rank 3 -> rank(M) == 3
M = Comb * B_rows;

Z = null(M);
Q = orth(M);

% Basis-invariant orthogonal projectors onto null(M) and col(M):
P_null = Z * Z';
P_range = Q * Q';

% 3) Matrix and vector norms (1, 2, Inf, 'fro') and vecnorm along dims 1 & 2:
G = [
     3.0, -4.0,  1.0,  2.0;
     0.0,  2.0, -2.0,  5.0;
    -4.0,  1.0,  2.0, -1.0
];
v = [3.0, -4.0, 12.0, -5.0, 0.0];

mat_norms = [norm(G, 1), norm(G, 2), norm(G, Inf), norm(G, 'fro')];
vec_norms = [norm(v, 1), norm(v, 2), norm(v, Inf), norm(v, 'fro')];
vn_dim1 = vecnorm(G, 2, 1);
vn_dim2 = vecnorm(G, 2, 2);

% 4) Condition numbers and reciprocal 1-norm condition on 4x4 tridiagonal M-matrix (S^{-1} > 0):
S = [
     4.0, -1.0,  0.0,  0.0;
    -1.0,  4.0, -1.0,  0.0;
     0.0, -1.0,  4.0, -1.0;
     0.0,  0.0, -1.0,  4.0
];
cond_all = [cond(S, 1), cond(S, 2), cond(S, Inf), cond(S, 'fro')];
rc_s = rcond(S);

out_kron_prod = K_lhs;
out_vec_axb = vec_lhs';
out_null_shape = size(Z);
out_orth_shape = size(Q);
out_proj_null = P_null;
out_proj_range = P_range;
out_mat_norms = mat_norms;
out_vec_norms = vec_norms;
out_vecnorm_col2 = vn_dim1;
out_vecnorm_row2 = vn_dim2';
out_conds = cond_all;
out_rcond = rc_s;

out_inv_ok = [ ...
    norm(K_lhs - K_rhs, 'fro') < 1e-12, ...
    norm(vec_lhs - vec_rhs) < 1e-12, ...
    rank(M) == 3, ...
    rank(Q) == rank(M), ...
    norm(M * Z, 'fro') < 1e-13, ...
    norm(Z' * Z - eye(size(Z, 2)), 'fro') < 1e-13, ...
    norm(Q' * Q - eye(size(Q, 2)), 'fro') < 1e-13, ...
    norm((eye(size(M, 1)) - P_range) * M, 'fro') < 1e-13, ...
    abs(rc_s - 1.0 / cond(S, 1)) < 1e-14 ...
];
