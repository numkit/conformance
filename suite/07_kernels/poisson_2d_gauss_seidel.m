% @bench: true
% @tol: 1e-10
% @tags: kernel, pde, poisson, gauss-seidel, red-black, loops
% 2D Poisson equation on a 45x45 grid solved via 120 iterations of Red-Black
% Gauss-Seidel against a manufactured discrete Dirichlet eigenmode source.

N = 45;
iters = 120;

xg = (0:N-1)' / (N - 1);
yg = (0:N-1) / (N - 1);

% Exact smooth manufactured field vanishing on all 4 Dirichlet boundaries:
u_exact = sin(pi * xg) * sin(pi * yg) + 0.4 * (sin(2 * pi * xg) * sin(3 * pi * yg));

% Discrete 5-point Laplacian source rhs = -Delta_h u_exact:
rhs = zeros(N, N);
rhs(2:N-1, 2:N-1) = 4.0 * u_exact(2:N-1, 2:N-1) ...
    - u_exact(1:N-2, 2:N-1) - u_exact(3:N, 2:N-1) ...
    - u_exact(2:N-1, 1:N-2) - u_exact(2:N-1, 3:N);

u = zeros(N, N);
res_init = norm(rhs(2:N-1, 2:N-1), 'fro');
res_mid = res_init;

for it = 1:iters
    % Red sweep: (i + j) even
    for j = 2:N-1
        i_start = 2 + mod(j, 2);
        for i = i_start:2:N-1
            u(i, j) = 0.25 * (u(i - 1, j) + u(i + 1, j) + u(i, j - 1) + u(i, j + 1) + rhs(i, j));
        end
    end
    % Black sweep: (i + j) odd
    for j = 2:N-1
        i_start = 2 + mod(j + 1, 2);
        for i = i_start:2:N-1
            u(i, j) = 0.25 * (u(i - 1, j) + u(i + 1, j) + u(i, j - 1) + u(i, j + 1) + rhs(i, j));
        end
    end
    if it == iters / 2
        r_mid = rhs(2:N-1, 2:N-1) - (4.0 * u(2:N-1, 2:N-1) ...
            - u(1:N-2, 2:N-1) - u(3:N, 2:N-1) ...
            - u(2:N-1, 1:N-2) - u(2:N-1, 3:N));
        res_mid = norm(r_mid, 'fro');
    end
end

r_final = rhs(2:N-1, 2:N-1) - (4.0 * u(2:N-1, 2:N-1) ...
    - u(1:N-2, 2:N-1) - u(3:N, 2:N-1) ...
    - u(2:N-1, 1:N-2) - u(2:N-1, 3:N));
res_final = norm(r_final, 'fro');

out_center_probes = [u(23, 23), u(12, 12), u(12, 34), u(34, 12), u(34, 34)];
out_res_norm = res_final;
out_err_norm = norm(u - u_exact, 'fro');
out_inv_ok = [ ...
    res_mid < res_init, ...
    res_final < res_mid, ...
    res_final < 0.35 * res_init, ...
    norm([u(1, :), u(N, :), u(:, 1)', u(:, N)']) == 0 ...
];
