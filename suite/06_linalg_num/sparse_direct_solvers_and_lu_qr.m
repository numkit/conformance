% @tol: 1e-11
% @tags: linalg, sparse, laplacian, chol, lu, qr, backslash
% 2D 5-point discrete Laplacian sparse matrix (15^2 = 225 x 225):
% direct solve L \ rhs, sparse Cholesky residual, nnz count, sparse-dense product L * X,
% plus sparse LU and QR reconstruction invariants on a nonsymmetric sparse matrix.

g = 15;
N = g * g;

% Assemble 225x225 5-point 2D Laplacian via triplets:
max_nz = 5 * N;
ii = zeros(max_nz, 1);
jj = zeros(max_nz, 1);
vv = zeros(max_nz, 1);
ptr = 0;

for c = 1:g
    for r = 1:g
        u = (c - 1) * g + r;
        ptr = ptr + 1;
        ii(ptr) = u; jj(ptr) = u; vv(ptr) = 4.0;
        if r > 1
            ptr = ptr + 1;
            ii(ptr) = u; jj(ptr) = u - 1; vv(ptr) = -1.0;
        end
        if r < g
            ptr = ptr + 1;
            ii(ptr) = u; jj(ptr) = u + 1; vv(ptr) = -1.0;
        end
        if c > 1
            ptr = ptr + 1;
            ii(ptr) = u; jj(ptr) = u - g; vv(ptr) = -1.0;
        end
        if c < g
            ptr = ptr + 1;
            ii(ptr) = u; jj(ptr) = u + g; vv(ptr) = -1.0;
        end
    end
end

L = sparse(ii(1:ptr), jj(1:ptr), vv(1:ptr), N, N);
rhs = sin((1:N)' * 0.37) + 0.5 * cos((1:N)' * 0.83);

sol = L \ rhs;
res_solve = norm(L * sol - rhs) / norm(rhs);

R = chol(L);
res_chol = norm(full(R' * R - L), 'fro') / norm(full(L), 'fro');
sol_chol = R \ (R' \ rhs);

% Sparse-matrix times dense-matrix product L * X:
k_Idx = (1:N)';
X = [sin(0.1 * k_Idx), cos(0.2 * k_Idx), 0.5 * sin(0.3 * k_Idx + 0.4)];
Y = L * X;
Y_ref = full(L) * X;

% Nonsymmetric 16x16 sparse matrix LU and QR invariants:
m = 16;
em = ones(m, 1);
S16 = spdiags([-0.7 * em, 3.2 * em, 0.4 * em, -0.5 * em], [-2, 0, 1, 3], m, m);
[Ls, Us, Ps] = lu(S16);
[Qs, Rs] = qr(S16);

nS16 = norm(full(S16), 'fro');
res_sp_lu = norm(full(Ps * S16 - Ls * Us), 'fro') / nS16;
res_sp_qr = norm(full(Qs * Rs - S16), 'fro') / nS16;
res_sp_qort = norm(full(Qs' * Qs) - eye(m), 'fro');

out_nnz = nnz(L);
out_chol_nnz_valid = nnz(R) >= N;
out_sol_probes = sol([1, 8, 113, 218, 225])';
out_spmm_probes = Y([1, 113, 225], :);
out_inv_ok = [ ...
    issparse(L), ...
    issparse(R), ...
    nnz(L) == 1065, ...
    res_solve < 1e-13, ...
    res_chol < 1e-13, ...
    norm(sol - sol_chol) / norm(sol) < 1e-13, ...
    norm(Y - Y_ref, 'fro') / norm(Y_ref, 'fro') < 1e-14, ...
    res_sp_lu < 1e-14, ...
    res_sp_qr < 1e-13, ...
    res_sp_qort < 1e-13 ...
];
