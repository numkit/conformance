% @tol: 1e-10
% @tags: linalg, forsythe, jordan, schur, hess, eig
% Perturbed 8x8 Jordan block (Forsythe matrix, eps = 1e-8 at (n,1)):
% eigenvalues split onto a circle of radius eps^(1/n) = 0.1, while complex Schur
% and Hessenberg decompositions maintain near-machine-precision unitary similarity.

n = 8;
lam0 = 2.0;
eps_p = 1e-8;

A = lam0 * eye(n) + diag(ones(n - 1, 1), 1);
A(n, 1) = eps_p;
nA = norm(A, 'fro');

ev = eig(A);
radii = abs(ev - lam0);
expected_radius = eps_p^(1 / n); % 0.1

[U, T] = schur(A, 'complex');
[Uh, H] = hess(A);

res_schur_unit = norm(U' * U - eye(n), 'fro');
res_schur_sim  = norm(U * T * U' - A, 'fro') / nA;
res_schur_tri  = norm(tril(T, -1), 'fro');

res_hess_unit  = norm(Uh' * Uh - eye(n), 'fro');
res_hess_sim   = norm(Uh * H * Uh' - A, 'fro') / nA;
res_hess_band  = norm(tril(H, -2), 'fro');

out_trace_A = trace(A);
out_det_A = det(A);
out_eig_mean_radius = mean(radii);
out_inv_ok = [ ...
    max(abs(radii - expected_radius)) < 1e-10, ...
    res_schur_unit < 1e-13, ...
    res_schur_sim < 1e-13, ...
    res_schur_tri < 1e-14, ...
    abs(trace(T) - trace(A)) < 1e-12, ...
    res_hess_unit < 1e-13, ...
    res_hess_sim < 1e-14, ...
    res_hess_band < 1e-14, ...
    abs(trace(H) - trace(A)) < 1e-12 ...
];
