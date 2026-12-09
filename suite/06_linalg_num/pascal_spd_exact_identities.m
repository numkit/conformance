% @tol: 1e-10
% @tags: linalg, pascal, spd, chol, inv, det
% Exact algebraic identities of the 7x7 symmetric positive-definite Pascal matrix:
% det(P) == 1, chol(P) is the upper-triangular integer Pascal triangle,
% and round(inv(P)) is an exact integer inverse satisfying P * P^{-1} == I.

n = 7;
P = ones(n, n);
for i = 2:n
    for j = 2:n
        P(i, j) = P(i - 1, j) + P(i, j - 1);
    end
end

% Exact upper-triangular Pascal matrix R_exact(i,j) = C(j-1, i-1):
R_exact = zeros(n, n);
R_exact(1, :) = 1;
for j = 2:n
    for i = 2:j
        R_exact(i, j) = R_exact(i - 1, j - 1) + R_exact(i, j - 1);
    end
end

dP = det(P);
R = chol(P);
Pinv_int = round(inv(P));

x_true = (1:n)';
b = P * x_true;
x_sol = P \ b;

out_det = dP;
out_chol_col7 = round(R(:, n))';
out_pinv_diag = diag(Pinv_int)';
out_backslash_sol = x_sol';
out_inv_ok = [ ...
    abs(dP - 1) < 1e-10, ...
    norm(R - R_exact, 'fro') < 1e-11, ...
    isequal(R_exact' * R_exact, P), ...
    isequal(P * Pinv_int, eye(n)), ...
    isequal(Pinv_int * P, eye(n)), ...
    norm(x_sol - x_true) < 1e-9 ...
];
