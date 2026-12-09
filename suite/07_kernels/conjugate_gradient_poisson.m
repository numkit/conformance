% @bench: true
% @tol: 1e-10
% @tags: kernel, conjugate-gradient, sparse, laplacian, iterative
% Pure .m Conjugate Gradient solver on a 400x400 sparse 2D discrete Laplacian
% (20x20 interior grid) converged to relative residual < 1e-12 vs direct A \ b.

g = 20;
N = g * g;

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

A = sparse(ii(1:ptr), jj(1:ptr), vv(1:ptr), N, N);

k_vec = (1:N)';
b = sin(0.29 * k_vec) + 0.6 * cos(0.53 * k_vec);
nb = norm(b);

x = zeros(N, 1);
r = b;
p = r;
rs_old = r' * r;
iters = 0;

for it = 1:N
    Ap = A * p;
    alpha = rs_old / (p' * Ap);
    x = x + alpha * p;
    r = r - alpha * Ap;
    rs_new = r' * r;
    iters = it;
    if sqrt(rs_new) / nb < 1e-12
        break;
    end
    p = r + (rs_new / rs_old) * p;
    rs_old = rs_new;
end

x_ref = A \ b;
true_rel_res = norm(b - A * x) / nb;
rel_err_ref = norm(x - x_ref) / norm(x_ref);

out_iters = iters;
out_sol_probes = x([1, 95, 200, 305, 400])';
out_inv_ok = [ ...
    true_rel_res < 1e-12, ...
    rel_err_ref < 1e-11, ...
    iters < 100 ...
];
