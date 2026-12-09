% @tol: 1e-10
% @tags: linalg, vandermonde, companion, roots, polyfit, polyval, poly
% Vandermonde polynomial interpolation vs polyfit/polyval, and companion matrix
% eigenvalues vs roots(p) and characteristic polynomial reconstruction poly().

% 1) Vandermonde linear system vs polyfit / polyval:
x = [-1.5; -0.5; 0.25; 1.0; 2.0];
y = [ 2.1; -0.4; 1.30; 0.8; -1.7];
n = numel(x);

V = vander(x);
V_manual = zeros(n, n);
for j = 1:n
    V_manual(:, j) = x.^(n - j);
end

c_vander = V \ y;
c_fit = polyfit(x', y', n - 1)';

xq = [-1.0, 0.0, 0.6, 1.5];
yq_vander = polyval(c_vander, xq);
yq_fit = polyval(c_fit, xq);

% 2) Companion matrix eigenvalues vs roots(p):
p = [2, -3, 5, -4, 6, -2];
p_monic = p / p(1);
C = compan(p);
r_roots = roots(p);
r_eig = eig(C);

% Canonical root ordering key (rounded to 1e-6 to avoid conjugate-pair real-part jitter):
key_roots = round(real(r_roots) * 1e6) * 1e8 + round(imag(r_roots) * 1e6);
[~, idx_r] = sort(key_roots);
r_roots_sorted = r_roots(idx_r);

key_eig = round(real(r_eig) * 1e6) * 1e8 + round(imag(r_eig) * 1e6);
[~, idx_e] = sort(key_eig);
r_eig_sorted = r_eig(idx_e);

p_rec_roots = real(poly(r_roots));
p_rec_eig = real(poly(r_eig));

out_interp_coeffs = c_vander';
out_interp_eval = yq_vander;
out_sorted_roots = r_roots_sorted';
out_poly_rec = p_rec_eig;
out_inv_ok = [ ...
    isequal(V, V_manual), ...
    norm(c_vander - c_fit) < 1e-12, ...
    norm(polyval(c_vander, x) - y) < 1e-12, ...
    norm(yq_vander - yq_fit) < 1e-12, ...
    norm(r_roots_sorted - r_eig_sorted) < 1e-11, ...
    norm(p_rec_roots - p_monic) < 1e-11, ...
    norm(p_rec_eig - p_monic) < 1e-11 ...
];
