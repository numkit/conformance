% @tol: 1e-11
% @tags: linalg, complex, chol, backslash, transpose
% Complex Hermitian Cholesky, overdetermined complex least-squares backslash,
% and conjugate `'` vs non-conjugate `.'` multiplication parity.

B = [2 + 1i, -1 + 0.5i, 0.2i;
     0.5,     1.5 - 1i, 1 + 0.3i;
    -0.4i,    0.7,      2 - 0.5i;
     1 - 1i,  0.2 + 1i, -0.5];

% Hermitian positive-definite Gram matrix:
G = B' * B + 0.5 * eye(3);
R = chol(G);
out_chol_err_ok = (norm(R' * R - G, 'fro') / norm(G, 'fro')) < 1e-14;
out_chol_diag   = diag(R);

% Overdetermined complex least squares `x = B \ rhs` satisfies B'*(B*x - rhs) == 0:
rhs = [1 + 2i; -0.5 + 1i; 2 - 1i; 0.3 + 0.7i];
x = B \ rhs;
out_ls_solution   = x;
out_normal_eq_ok  = (norm(B' * (B * x - rhs)) / norm(rhs)) < 1e-13;

% Paired transpose boundary (`'` conjugate vs `.'` non-conjugate):
out_conj_prod   = (B * (B(1:2, :))')';
out_noconj_prod = (B * (B(1:2, :)).').';
