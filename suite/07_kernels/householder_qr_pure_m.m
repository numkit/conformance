% @bench: true
% @tol: 1e-11
% @tags: kernel, qr, householder, least-squares, slices
% Pure .m Householder QR factorization and back-substitution on a 40x25 dense
% matrix, stressing submatrix slice reads/writes and checking against A \ b.

m = 40;
n = 25;

A = zeros(m, n);
for i = 1:m
    for j = 1:n
        A(i, j) = sin(0.37 * i + 0.61 * j) + 0.4 * cos(0.23 * i * j);
    end
end
for j = 1:n
    A(j, j) = A(j, j) + 2.5;
end

idx_m = (1:m)';
b = cos(0.41 * idx_m) + 0.3 * sin(0.89 * idx_m);

R = A;
Q = eye(m);

for k = 1:n
    x = R(k:m, k);
    nx = norm(x);
    s = 1.0;
    if x(1) < 0.0
        s = -1.0;
    end
    v = x;
    v(1) = v(1) + s * nx;
    v = v / norm(v);

    R(k:m, k:n) = R(k:m, k:n) - 2.0 * v * (v' * R(k:m, k:n));
    Q(:, k:m) = Q(:, k:m) - 2.0 * (Q(:, k:m) * v) * v';
end

% Solve least-squares system via Q'*b and pure .m upper-triangular back-substitution:
qt_b = Q' * b;
x_qr = zeros(n, 1);
for i = n:-1:1
    acc = qt_b(i);
    if i < n
        acc = acc - R(i, i+1:n) * x_qr(i+1:n);
    end
    x_qr(i) = acc / R(i, i);
end

x_ref = A \ b;

res_orth = norm(Q' * Q - eye(m), 'fro');
res_fact = norm(Q * R - A, 'fro') / norm(A, 'fro');
res_tri  = norm(tril(R, -1), 'fro') / norm(A, 'fro');
res_ls   = norm(x_qr - x_ref) / norm(x_ref);
res_norm_eq = norm(A' * (A * x_qr - b)) / norm(b);

out_sol_probes = x_qr([1, 7, 13, 19, 25])';
out_r_abs_diag = abs(diag(R(1:5, 1:5)))';
out_inv_ok = [ ...
    res_orth < 1e-13, ...
    res_fact < 1e-13, ...
    res_tri < 1e-14, ...
    res_ls < 1e-13, ...
    res_norm_eq < 1e-13 ...
];
