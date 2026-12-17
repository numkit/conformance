% @bench: true
% @tol: 1e-8
% @tags: core-workflow, sparse, spdiags, kron, backslash, cg
% Pure Core MATLAB workflow: 2D Crank-Nicolson parabolic heat evolution + steady-state
% sparse Poisson direct solve vs Conjugate Gradient iterative cross-check.

n = 24;
h = 1.0 / (n + 1);
N = n * n;

e = ones(n, 1);
T1 = spdiags([e, -2.0 * e, e], [-1, 0, 1], n, n) / (h * h);
I_n = speye(n);
L = kron(I_n, T1) + kron(T1, I_n);

gx = (1:n) * h;
[X, Y] = meshgrid(gx, gx);
src = sin(pi * X) .* sin(2.0 * pi * Y) + 0.5 * exp(-20.0 * ((X - 0.35).^2 + (Y - 0.65).^2));
src = src(:);

alpha = 0.08;
dt = 0.02;
I_N = speye(N);
A_lhs = I_N - 0.5 * dt * alpha * L;
B_rhs = I_N + 0.5 * dt * alpha * L;

u = zeros(N, 1);
trace_max = zeros(1, 4);
rec_idx = 0;
for step = 1:20
    u = A_lhs \ (B_rhs * u + dt * src);
    if mod(step, 5) == 0
        rec_idx = rec_idx + 1;
        trace_max(rec_idx) = max(u);
    end
end

A_ss = -alpha * L;
u_direct = A_ss \ src;

% Pure MATLAB Conjugate Gradient solver on SPD sparse A_ss
u_cg = zeros(N, 1);
r_cg = src;
p_cg = r_cg;
rr_old = r_cg' * r_cg;
cg_iters = 0;
tol_sq = (1e-12)^2 * rr_old;
for it = 1:500
    Ap = A_ss * p_cg;
    alpha_cg = rr_old / (p_cg' * Ap);
    u_cg = u_cg + alpha_cg * p_cg;
    r_cg = r_cg - alpha_cg * Ap;
    rr_new = r_cg' * r_cg;
    cg_iters = it;
    if rr_new <= tol_sq
        break;
    end
    p_cg = r_cg + (rr_new / rr_old) * p_cg;
    rr_old = rr_new;
end

out_nnz_lap = nnz(L);
out_trace_max = trace_max;
out_ss_rel_res = norm(A_ss * u_direct - src) / norm(src);
out_cg_converged = rr_new <= tol_sq && cg_iters < 500;
out_cg_max_diff = max(abs(u_cg - u_direct));
