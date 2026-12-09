% @tol: 1e-10
% @tags: linalg, generalized-eig, qz, spd
% Generalized eigenvalue problem eig(A, B) with symmetric A and SPD B,
% plus generalized Schur decomposition [AA, BB, Q, Z] = qz(A2, B2) invariants.

% 1) Symmetric-definite pencil (A, B): real, uniquely sortable generalized eigenvalues
M = [ 2.0, -0.5,  0.3,  0.1, -0.2;
     -0.4,  1.8,  0.2, -0.3,  0.4;
      0.5, -0.1,  2.2,  0.4, -0.1;
      0.2,  0.6, -0.3,  1.5,  0.3;
     -0.3,  0.2,  0.5, -0.2,  1.9];
A = M + M';
B = M' * M + 0.75 * eye(5);

ge_vec = sort(real(eig(A, B)));
[V, D] = eig(A, B);
ge_diag = sort(real(diag(D)));
ge_invB = sort(real(eig(B \ A)));

res_geig = norm(A * V - B * V * D, 'fro') / (norm(A, 'fro') * norm(V, 'fro'));

% 2) General non-symmetric pencil (A2, B2) via QZ factorization:
A2 = [ 1.5, -0.8,  0.4,  0.2, -0.5;
       0.9,  2.1, -0.3,  0.6,  0.1;
      -0.4,  0.5,  1.2, -0.7,  0.3;
       0.3, -0.2,  0.8,  1.7, -0.4;
      -0.6,  0.4, -0.1,  0.5,  2.3];
B2 = [ 2.4,  0.3, -0.2,  0.1,  0.4;
      -0.1,  1.9,  0.5, -0.3,  0.2;
       0.2, -0.4,  2.2,  0.3, -0.1;
       0.5,  0.2, -0.1,  1.8,  0.3;
      -0.2,  0.1,  0.4, -0.2,  2.0];

[AA, BB, Q, Z] = qz(A2, B2);

res_qz_A = norm(Q * A2 * Z - AA, 'fro') / norm(A2, 'fro');
res_qz_B = norm(Q * B2 * Z - BB, 'fro') / norm(B2, 'fro');
res_qz_Q = norm(Q' * Q - eye(5), 'fro');
res_qz_Z = norm(Z' * Z - eye(5), 'fro');

out_sym_geneigs = ge_vec';
out_abs_det_ratio = abs(det(A2) / det(B2));
out_inv_ok = [ ...
    norm(ge_vec - ge_diag) < 1e-12, ...
    norm(ge_vec - ge_invB) < 1e-11, ...
    res_geig < 1e-12, ...
    res_qz_A < 1e-13, ...
    res_qz_B < 1e-13, ...
    res_qz_Q < 1e-13, ...
    res_qz_Z < 1e-13, ...
    abs(abs(det(AA)) - abs(det(A2))) < 1e-11, ...
    abs(abs(det(BB)) - abs(det(B2))) < 1e-11 ...
];
