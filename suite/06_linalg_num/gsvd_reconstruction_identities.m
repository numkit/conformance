% @tol: 1e-10
% @tags: linalg, gsvd, factorization
% Generalized singular value decomposition [U, V, X, C, S] = gsvd(A, B)
% verifying A = U*C*X', B = V*S*X', U'*U = I, V'*V = I, and C'*C + S'*S = I.

A = [ 1.8, -0.5,  0.3,  0.2;
     -0.4,  2.1,  0.6, -0.3;
      0.7,  0.2, -1.5,  0.4;
      0.1, -0.8,  0.4,  1.9;
     -0.6,  0.3,  0.9, -0.5;
      0.5,  0.4, -0.2,  0.7];

B = [ 2.0,  0.3, -0.4,  0.1;
     -0.2,  1.6,  0.5, -0.3;
      0.4, -0.5,  1.8,  0.2;
      0.1,  0.2, -0.3,  1.5;
     -0.3,  0.6,  0.2,  0.8];

sigma = gsvd(A, B);
[U, V, X, C, S] = gsvd(A, B);

res_A = norm(U * C * X' - A, 'fro') / norm(A, 'fro');
res_B = norm(V * S * X' - B, 'fro') / norm(B, 'fro');
res_U = norm(U' * U - eye(size(A, 1)), 'fro');
res_V = norm(V' * V - eye(size(B, 1)), 'fro');
res_CS = norm(C' * C + S' * S - eye(size(A, 2)), 'fro');

c_sq = sort(real(diag(C' * C)));
s_sq = sort(real(diag(S' * S)), 'descend');
ratios = sort(sqrt(real(diag(C' * C)) ./ real(diag(S' * S))));
gram_ratios = sort(sqrt(real(eig(A' * A, B' * B))));

out_gsvd_sigma = sort(sigma)';
out_c_squared = c_sq';
out_s_squared = s_sq';
out_inv_ok = [ ...
    res_A < 1e-13, ...
    res_B < 1e-13, ...
    res_U < 1e-13, ...
    res_V < 1e-13, ...
    res_CS < 1e-13, ...
    norm(ratios - sort(sigma)) < 1e-12, ...
    norm(ratios - gram_ratios) < 1e-12 ...
];
