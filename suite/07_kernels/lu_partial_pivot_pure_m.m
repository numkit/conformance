% @bench: true
% @tol: 1e-11
% @tags: kernel, lu, partial-pivoting, linear-solve, slices
% Pure .m in-place LU factorization with partial row pivoting plus forward
% and backward substitution on a 50x50 dense matrix requiring active row swaps.

n = 50;

% Build a well-conditioned diagonally dominant matrix, then permute its rows
% so partial pivoting performs unambiguous, large-margin row swaps:
B = zeros(n, n);
for i = 1:n
    for j = 1:n
        B(i, j) = 0.08 * (sin(1.7 * i + 0.9 * j) + 0.5 * cos(1.3 * i - 2.1 * j));
    end
    B(i, i) = 3.6 + 0.4 * sin(0.5 * i);
end

perm0 = mod((0:n-1) * 17 + 9, n) + 1;
A = B(perm0, :);

idx = (1:n)';
b = sin(0.63 * idx) - 0.45 * cos(1.17 * idx);

% In-place LU factorization with partial row pivoting:
LU = A;
piv = 1:n;
swap_count = 0;

for k = 1:n-1
    [~, rel_p] = max(abs(LU(k:n, k)));
    p = k + rel_p - 1;
    if p ~= k
        tmp_row = LU(k, :);
        LU(k, :) = LU(p, :);
        LU(p, :) = tmp_row;
        tmp_idx = piv(k);
        piv(k) = piv(p);
        piv(p) = tmp_idx;
        swap_count = swap_count + 1;
    end
    LU(k+1:n, k) = LU(k+1:n, k) / LU(k, k);
    LU(k+1:n, k+1:n) = LU(k+1:n, k+1:n) - LU(k+1:n, k) * LU(k, k+1:n);
end

% Forward substitution L * y = b(piv):
bp = b(piv);
y = zeros(n, 1);
for i = 1:n
    acc = bp(i);
    if i > 1
        acc = acc - LU(i, 1:i-1) * y(1:i-1);
    end
    y(i) = acc;
end

% Backward substitution U * x = y:
x = zeros(n, 1);
for i = n:-1:1
    acc = y(i);
    if i < n
        acc = acc - LU(i, i+1:n) * x(i+1:n);
    end
    x(i) = acc / LU(i, i);
end

L_mat = tril(LU, -1) + eye(n);
U_mat = triu(LU);
x_ref = A \ b;

res_lu_fact = norm(A(piv, :) - L_mat * U_mat, 'fro') / norm(A, 'fro');
res_backward = norm(A * x - b) / (norm(A, 'fro') * norm(x));
res_vs_ref = norm(x - x_ref) / norm(x_ref);

out_swap_count = swap_count;
out_sol_probes = x([1, 13, 25, 38, 50])';
out_inv_ok = [ ...
    swap_count > 30, ...
    res_lu_fact < 1e-14, ...
    res_backward < 1e-14, ...
    res_vs_ref < 1e-13 ...
];
