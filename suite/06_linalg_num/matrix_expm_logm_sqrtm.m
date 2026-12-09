% @tol: 1e-10
% @tags: linalg, expm, logm, sqrtm, lie-group
% Matrix function identities:
% 1) expm(A) * expm(-A) == I and Jacobi's formula det(expm(A)) == exp(trace(A)),
% 2) Skew-symmetric S = K - K' maps under expm(S) into SO(n) (Q'*Q == I, det(Q) == 1),
% 3) Principal square root & logarithm on SPD matrix: sqrtm(P)^2 == P, expm(logm(P)) == P.

% 1) General 4x4 matrix exponential identities:
A = [ 0.4, -0.9,  0.2,  0.1;
      0.7,  0.1, -0.5,  0.3;
     -0.2,  0.6,  0.3, -0.4;
      0.1, -0.3,  0.5, -0.2];

EA = expm(A);
EnegA = expm(-A);
res_exp_inv = norm(EA * EnegA - eye(4), 'fro');
res_jacobi  = abs(det(EA) - exp(trace(A))) / exp(trace(A));

% 2) Skew-symmetric exponential -> special orthogonal matrix in SO(5):
K = [ 0.0,  0.6, -0.3,  0.2, -0.5;
     -0.1,  0.0,  0.4, -0.7,  0.1;
      0.2, -0.2,  0.0,  0.5,  0.3;
     -0.4,  0.1, -0.1,  0.0, -0.6;
      0.3, -0.3,  0.2,  0.2,  0.0];
S = K - K';
Q = expm(S);
res_so_orth = norm(Q' * Q - eye(5), 'fro');
res_so_det  = abs(det(Q) - 1);

% 3) SPD principal square root and matrix logarithm:
M = [ 1.5, -0.4,  0.2,  0.3;
      0.3,  1.2, -0.5,  0.1;
     -0.2,  0.6,  1.4, -0.3;
      0.1, -0.2,  0.4,  1.1];
P = M' * M + 0.8 * eye(4);

S2 = sqrtm(P);
LP = logm(P);

res_sqrtm = norm(S2 * S2 - P, 'fro') / norm(P, 'fro');
res_sqrtm_sym = norm(S2 - S2', 'fro');
res_logm = norm(expm(LP) - P, 'fro') / norm(P, 'fro');
res_log_det = abs(trace(LP) - log(det(P)));

out_expm_diag = diag(EA)';
out_det_expm = det(EA);
out_rot_row1 = Q(1, :);
out_sqrtm_trace = trace(S2);
out_logm_trace = trace(LP);
out_inv_ok = [ ...
    res_exp_inv < 1e-13, ...
    res_jacobi < 1e-13, ...
    res_so_orth < 1e-13, ...
    res_so_det < 1e-13, ...
    res_sqrtm < 1e-13, ...
    res_sqrtm_sym < 1e-13, ...
    all(real(eig(S2)) > 0), ...
    res_logm < 1e-12, ...
    res_log_det < 1e-12 ...
];
